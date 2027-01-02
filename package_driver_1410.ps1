# Packaging script for STORM DRIVER 14.1.0 Universal Multi-Platform & Multi-Edition Release
$ErrorActionPreference = 'Stop'
[System.Diagnostics.Process]::GetCurrentProcess().PriorityClass = [System.Diagnostics.ProcessPriorityClass]::BelowNormal

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$version = '14.1.0'
$buildRoot = $PSScriptRoot
$driverRoot = Split-Path $buildRoot -Parent
$switchRoot = Split-Path (Split-Path $driverRoot -Parent) -Parent
$configDir = Join-Path $buildRoot 'config'
$upstreamDir = 'C:\Users\ReiKa\.gemini\antigravity\brain\5e233401-3479-4e9d-84bc-76826d5aa506\scratch\upstream_1410'

$jarsigner = 'C:\Users\ReiKa\.jdks\jdk-21.0.12.1+1\bin\jarsigner.exe'
$keystore = 'F:\STORM ALL PROJECTS\.storm-secrets\STORM_SERTIFICATE.jks'
$signingProps = 'F:\STORM ALL PROJECTS\.storm-secrets\storm_signing.properties'
$storePass = $env:STORM_KEYSTORE_PASS
$keyPass = $env:STORM_KEYSTORE_PASS
$alias = 'SIGNATURE'

if ([string]::IsNullOrWhiteSpace($storePass) -and (Test-Path $signingProps)) {
    foreach ($line in (Get-Content $signingProps)) {
        if ($line -match '^\s*STORM_CERT_PASSWORD\s*=\s*(.+)$') { $storePass = $Matches[1].Trim() }
        elseif ($line -match '^\s*STORM_KEY_PASSWORD\s*=\s*(.+)$') { $keyPass = $Matches[1].Trim() }
        elseif ($line -match '^\s*STORM_KEY_ALIAS\s*=\s*(.+)$') { $alias = $Matches[1].Trim() }
    }
    if ([string]::IsNullOrWhiteSpace($keyPass)) { $keyPass = $storePass }
}

if (-not (Test-Path $jarsigner)) { throw "Missing jarsigner at $jarsigner" }
if (-not (Test-Path $keystore)) { throw "Missing keystore at $keystore" }
if ([string]::IsNullOrWhiteSpace($storePass)) { throw "Set STORM_KEYSTORE_PASS or provide STORM_CERT_PASSWORD in storm_signing.properties." }

# 1. Synchronize 00-storm.conf across all Mesa driconf filenames
$srcConf = Join-Path $configDir '00-storm.conf'
foreach ($aliasConf in @('drirc', 'drirc.conf', 'drirc.xml')) {
    Copy-Item $srcConf (Join-Path $configDir $aliasConf) -Force
}

$stageRoot = Join-Path $buildRoot 'stage_driver_1410'
if (Test-Path $stageRoot) { Remove-Item $stageRoot -Recurse -Force }
New-Item -ItemType Directory -Path $stageRoot -Force | Out-Null

function Extract-SoFromZip([string]$zipPath, [string]$entryName, [string]$destPath) {
    if (-not (Test-Path $zipPath)) { throw "Missing upstream archive: $zipPath" }
    $zf = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        $entry = $zf.GetEntry($entryName)
        if (-not $entry) {
            $entry = $zf.Entries | Where-Object { $_.Name -ieq $entryName } | Select-Object -First 1
        }
        if (-not $entry) { throw "Entry '$entryName' not found in $zipPath" }
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $destPath, $true)
    } finally {
        $zf.Dispose()
    }
}

function Build-SignedDriverZip([string]$stagingDir, [string]$outZipPath) {
    $parent = Split-Path $outZipPath -Parent
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    if (Test-Path $outZipPath) { Remove-Item $outZipPath -Force }

    # Always write meta.json FIRST so any streaming reader immediately finds the real meta.json
    $files = Get-ChildItem $stagingDir -File | Sort-Object @{ Expression = { if ($_.Name -ieq 'meta.json') { 0 } else { 1 } } }, Name
    $zipArchive = [System.IO.Compression.ZipFile]::Open($outZipPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $files) {
            $entry = [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zipArchive,
                $file.FullName,
                $file.Name,
                [System.IO.Compression.CompressionLevel]::Optimal
            )
            if ($file.Extension -eq '.so') {
                $entry.ExternalAttributes = [int](0x81ED -shl 16)
            } else {
                $entry.ExternalAttributes = [int](0x81A4 -shl 16)
            }
        }
    } finally {
        $zipArchive.Dispose()
    }

    & $jarsigner -keystore $keystore -storepass $storePass -keypass $keyPass $outZipPath $alias | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "jarsigner failed for $outZipPath (exit $LASTEXITCODE)" }

    # Rewrite central directory with strict UNIX create_system=3 and POSIX 0755/0644 preserving jarsigner META-INF
    $pyCmd = @"
import zipfile, os
zpath = r'$outZipPath'
entries = []
with zipfile.ZipFile(zpath, 'r') as zin:
    for info in zin.infolist():
        entries.append((info, zin.read(info.filename)))
def sort_key(item):
    fn = item[0].filename
    if fn.startswith('META-INF/'): return (0, fn)
    if fn.lower() == 'meta.json': return (1, fn)
    return (2, fn)
entries.sort(key=sort_key)
tmp = zpath + '.perm.tmp'
with zipfile.ZipFile(tmp, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zout:
    for info, data in entries:
        ni = zipfile.ZipInfo(info.filename, date_time=info.date_time)
        ni.compress_type = info.compress_type
        ni.comment = info.comment
        ni.extra = info.extra
        ni.create_system = 3
        ni.external_attr = (0o100755 if info.filename.endswith('.so') else 0o100644) << 16
        zout.writestr(ni, data)
os.replace(tmp, zpath)
"@
    $env:PYTHONUTF8 = '1'
    python -c $pyCmd
    if ($LASTEXITCODE -ne 0) { throw "POSIX rewrite failed for $outZipPath" }

    & $jarsigner -verify $outZipPath | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "jarsigner -verify failed for $outZipPath (exit $LASTEXITCODE)" }
}

try {
    # Extract verified upstream ARM64 binaries once into cache inside stageRoot
    $binCache = Join-Path $stageRoot '_bins'
    New-Item -ItemType Directory -Path $binCache -Force | Out-Null

    $soTurnipGen8   = Join-Path $binCache 'banners_turnip_a8xx.so'
    $soTurnipA7xx   = Join-Path $binCache 'turnip_r4_patch_a7xx.so'
    $soTurnipAio    = Join-Path $binCache 'banners_turnip_aio.so'
    $soMalisx2      = Join-Path $binCache 'libvulkan_malisx2.so'
    $soPanvk        = Join-Path $binCache 'libvulkan_panfrost.so'
    $soRadvXclipse  = Join-Path $binCache 'vulkan.radeon.so'

    Extract-SoFromZip (Join-Path $upstreamDir 'Turnip-v27.0.0-20270101-r4-A8xx.zip')        'libvulkan_freedreno.so' $soTurnipGen8
    Extract-SoFromZip (Join-Path $upstreamDir 'Turnip_v27.0.0-R4-patch.zip')                'libvulkan_freedreno.so' $soTurnipA7xx
    Extract-SoFromZip (Join-Path $upstreamDir 'Turnip-v27.0.0-20270101-r4-Banners-AIO.zip') 'libvulkan_freedreno.so' $soTurnipAio
    Extract-SoFromZip (Join-Path $upstreamDir 'malisx2-0.8.1.zip')                          'libvulkan_malisx2.so'   $soMalisx2
    Extract-SoFromZip (Join-Path $upstreamDir 'zenithblue-panvk-27.0.0.zip')                'libvulkan_panfrost.so'  $soPanvk
    Extract-SoFromZip (Join-Path $upstreamDir 'radv-xclipse-27.0.0-devel-27c7d7c.zip')      'vulkan.radeon.so'       $soRadvXclipse

    $driverFilesDir = Join-Path $driverRoot 'Files'
    $switchFilesDir = Join-Path $switchRoot 'Files'
    New-Item -ItemType Directory -Path $driverFilesDir -Force | Out-Null
    New-Item -ItemType Directory -Path $switchFilesDir -Force | Out-Null

    function Copy-SharedConfigs([string]$dest) {
        foreach ($fn in @('00-storm.conf', 'drirc', 'drirc.conf', 'drirc.xml', 'storm_driver.metadata.json')) {
            Copy-Item (Join-Path $configDir $fn) (Join-Path $dest $fn) -Force
        }
    }

    # --- EDITION 1: STORM_DRIVER_14.1.0.zip (Universal Multi-Platform All-in-One) ---
    $stUniversal = Join-Path $stageRoot 'universal'
    New-Item -ItemType Directory -Path $stUniversal -Force | Out-Null
    Copy-Item $soTurnipGen8  (Join-Path $stUniversal 'vulkan.adreno_gen8.so')  -Force
    Copy-Item $soTurnipA7xx  (Join-Path $stUniversal 'vulkan.adreno_a7xx.so')  -Force
    Copy-Item $soTurnipA7xx  (Join-Path $stUniversal 'vulkan.freedreno.so')    -Force
    Copy-Item $soTurnipA7xx  (Join-Path $stUniversal 'libvulkan_freedreno.so') -Force
    Copy-Item $soMalisx2     (Join-Path $stUniversal 'libvulkan_malisx2.so')   -Force
    Copy-Item $soPanvk       (Join-Path $stUniversal 'libvulkan_panfrost.so')  -Force
    Copy-Item $soRadvXclipse (Join-Path $stUniversal 'vulkan.radeon.so')       -Force
    Copy-SharedConfigs $stUniversal
    Copy-Item (Join-Path $configDir 'meta.json') (Join-Path $stUniversal 'meta.json') -Force

    $zipUniversal = Join-Path $driverFilesDir "STORM_DRIVER_${version}.zip"
    Build-SignedDriverZip $stUniversal $zipUniversal
    Copy-Item $zipUniversal (Join-Path $switchFilesDir "STORM_DRIVER_${version}.zip") -Force
    foreach ($stale in @('STORM_DRIVER_13.0.0.zip', 'STORM_DRIVER_14.0.0.zip')) {
        $stalePath = Join-Path $switchFilesDir $stale
        if (Test-Path $stalePath) { Remove-Item $stalePath -Force }
    }

    # --- EDITION 2: STORM_DRIVER_14.1.0_Mali_SX2.zip (Dedicated Arm Mali v7-v13 via malisx2 0.8.1) ---
    $stMaliSx2 = Join-Path $stageRoot 'mali_sx2'
    New-Item -ItemType Directory -Path $stMaliSx2 -Force | Out-Null
    Copy-Item $soMalisx2 (Join-Path $stMaliSx2 'libvulkan_malisx2.so') -Force
    Copy-SharedConfigs $stMaliSx2
    $metaMaliSx2 = @{
        schemaVersion  = 1
        name           = 'STORM MaliSX2'
        description    = 'Dedicated Arm Mali kbase v7-v13 Vulkan Driver (malisx2 0.8.1 PGO, 62af14b8d4): Mali-G31/G51/G52/G76, G57/G68/G77/G78, G310-G710, G615/G715, G620/G720, G625/G725/G925. Legacy kbase 1.5-1.17, Huawei G610, Pixel 8/9/10a, Allwinner A523/A527, G31 3.5GB headroom, VK_KHR_map_memory2, VK_EXT_map_memory_placed, GPL, 8-bit ASTC, AFBC, 4x MSAA.'
        version        = $version
        author         = 'STORM TEAM and malisx2 Community'
        packageVersion = $version
        vendor         = 'malisx2 / STORM TEAM'
        driverVersion  = "$version (malisx2 0.8.1)"
        minApi         = 29
        libraryName    = 'libvulkan_malisx2.so'
    } | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText((Join-Path $stMaliSx2 'meta.json'), "$metaMaliSx2`n", [System.Text.UTF8Encoding]::new($false))
    $zipMaliSx2 = Join-Path $driverFilesDir "STORM_DRIVER_${version}_Mali_SX2.zip"
    Build-SignedDriverZip $stMaliSx2 $zipMaliSx2

    # --- EDITION 3: STORM_DRIVER_14.1.0_Mali_PanVK.zip (Dedicated Arm Mali v6-v14 via Mesa PanVK 27.0.0) ---
    $stMaliPanvk = Join-Path $stageRoot 'mali_panvk'
    New-Item -ItemType Directory -Path $stMaliPanvk -Force | Out-Null
    Copy-Item $soPanvk (Join-Path $stMaliPanvk 'libvulkan_panfrost.so') -Force
    Copy-SharedConfigs $stMaliPanvk
    $metaMaliPanvk = @{
        schemaVersion  = 1
        name           = 'STORM PanVK Mali'
        description    = 'Dedicated Arm Mali kbase v6-v14 Vulkan 1.4 Driver (Mesa PanVK 27.0.0-devel git-521d5e60aa, zero libc++ dependency): Mali-G71/G72 (v6), Bifrost v7, Valhall v9-v13, Mali-G1-Ultra (v14). GPU BCn-to-ETC2/EAC/AFRC (-50% VRAM), Tiler Incremental Rendering anti-OOM, pass-through GS skip (-98%), -160MB RAM.'
        version        = $version
        author         = 'STORM TEAM and Mesa PanVK Community'
        packageVersion = $version
        vendor         = 'Mesa PanVK / STORM TEAM'
        driverVersion  = "$version (PanVK 27.0.0)"
        minApi         = 29
        libraryName    = 'libvulkan_panfrost.so'
    } | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText((Join-Path $stMaliPanvk 'meta.json'), "$metaMaliPanvk`n", [System.Text.UTF8Encoding]::new($false))
    $zipMaliPanvk = Join-Path $driverFilesDir "STORM_DRIVER_${version}_Mali_PanVK.zip"
    Build-SignedDriverZip $stMaliPanvk $zipMaliPanvk

    # --- EDITION 4: STORM_DRIVER_14.1.0_Xclipse.zip (Dedicated Samsung Exynos Xclipse RDNA via Mesa RADV 2.0.0) ---
    $stXclipse = Join-Path $stageRoot 'xclipse'
    New-Item -ItemType Directory -Path $stXclipse -Force | Out-Null
    Copy-Item $soRadvXclipse (Join-Path $stXclipse 'vulkan.radeon.so') -Force
    Copy-SharedConfigs $stXclipse
    $metaXclipse = @{
        schemaVersion  = 1
        name           = 'STORM RADV Xclipse'
        description    = 'Dedicated Samsung Xclipse RDNA Vulkan 1.4.370 Driver (Mesa RADV Xclipse 2.0.0, 27.0.0-devel-lto git-27c7d7c, PGO): Exynos Xclipse 530/540/550/920/940/950/960 with ray tracing (1.7x faster on 920/940), faster task/mesh shaders, shader hang fixes (#38/#48/#50/#34), lower per-pipeline RAM, and optional Anti-Lag (51ms -> 34ms).'
        version        = $version
        author         = 'STORM TEAM and Mesa RADV Community'
        packageVersion = $version
        vendor         = 'Mesa RADV / STORM TEAM'
        driverVersion  = "$version (RADV Xclipse 2.0.0)"
        minApi         = 34
        libraryName    = 'vulkan.radeon.so'
    } | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText((Join-Path $stXclipse 'meta.json'), "$metaXclipse`n", [System.Text.UTF8Encoding]::new($false))
    $zipXclipse = Join-Path $driverFilesDir "STORM_DRIVER_${version}_Xclipse.zip"
    Build-SignedDriverZip $stXclipse $zipXclipse

    # --- EDITION 5: STORM_DRIVER_14.1.0_Lite.zip (Compact Low-End / All-SoC Adreno AIO Edition) ---
    $stLite = Join-Path $stageRoot 'lite'
    New-Item -ItemType Directory -Path $stLite -Force | Out-Null
    Copy-Item $soTurnipAio (Join-Path $stLite 'vulkan.freedreno.so') -Force
    Copy-SharedConfigs $stLite
    $metaLite = @{
        schemaVersion  = 1
        name           = 'STORM DRIVER Lite'
        description    = 'Compact All-SoC Adreno 6xx / 7xx / 710 / 720 / 722 / 8xx Vulkan 1.4.370 Driver (Banners-Turnip AIO 27.0.0-20270101-r4, Mesa git-156afc3): Single-binary footprint (~2.7 MB) with per-GPU register isolation for 3-4 GB RAM, legacy, and low-storage devices plus zero-hallucination thermal-eco driconf for all 18 STORM emulators.'
        version        = $version
        author         = 'STORM TEAM and Mesa Community'
        packageVersion = $version
        vendor         = 'Mesa / STORM TEAM'
        driverVersion  = $version
        minApi         = 24
        libraryName    = 'vulkan.freedreno.so'
    } | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText((Join-Path $stLite 'meta.json'), "$metaLite`n", [System.Text.UTF8Encoding]::new($false))
    $zipLite = Join-Path $driverFilesDir "STORM_DRIVER_${version}_Lite.zip"
    Build-SignedDriverZip $stLite $zipLite

    # Generate SHA256SUMS.txt
    $allZips = @($zipUniversal, $zipMaliSx2, $zipMaliPanvk, $zipXclipse, $zipLite)
    $shaLines = foreach ($zp in $allZips) {
        $h = (Get-FileHash $zp -Algorithm SHA256).Hash.ToLower()
        "$h  $(Split-Path $zp -Leaf)"
    }
    $shaPath = Join-Path $driverFilesDir "STORM_DRIVER_${version}_SHA256SUMS.txt"
    [System.IO.File]::WriteAllText($shaPath, ($shaLines -join "`n") + "`n", [System.Text.UTF8Encoding]::new($false))

    Write-Host "`n=== Built & Signed STORM DRIVER $version (5 Editions) ==="
    Get-Item $allZips | Select-Object Name, @{Name='SizeMB';Expression={[math]::Round($_.Length/1MB,2)}}, LastWriteTime | Format-Table -AutoSize
    Get-Content $shaPath
} finally {
    if (Test-Path $stageRoot) {
        Remove-Item $stageRoot -Recurse -Force
    }
}
