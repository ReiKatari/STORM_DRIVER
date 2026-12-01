# Packaging script for STORM DRIVER 13.0.0 Universal Multi-Platform Edition
$ErrorActionPreference = 'Stop'
[System.Diagnostics.Process]::GetCurrentProcess().PriorityClass = [System.Diagnostics.ProcessPriorityClass]::BelowNormal

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$buildRoot = $PSScriptRoot
$driverRoot = Split-Path $buildRoot -Parent
$switchRoot = Split-Path (Split-Path $driverRoot -Parent) -Parent
$configDir = Join-Path $buildRoot 'config'
$scratchDir = 'C:\Users\ReiKa\.gemini\antigravity\brain\8efb182e-6725-4c63-892e-32c3dc6b3ea4\scratch\drivers_1300'

# 1. Synchronize 00-storm.conf across all Mesa driconf filenames
$srcConf = Join-Path $configDir '00-storm.conf'
foreach ($alias in @('drirc', 'drirc.conf', 'drirc.xml')) {
    Copy-Item $srcConf (Join-Path $configDir $alias) -Force
}

$tempDir = Join-Path $buildRoot 'stage_driver_1300'
if (Test-Path $tempDir) { Remove-Item $tempDir -Recurse -Force }
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

try {
    # 2. Extract unified Turnip v27.0.0-R3 binary (A6xx/A7xx/A8xx Vulkan 1.4.368)
    $turnipZip = Join-Path $scratchDir 'Turnip_v27.0.0-R3.zip'
    if (-not (Test-Path $turnipZip)) { throw "Missing $turnipZip" }

    Write-Host "Extracting unified Turnip v27.0.0-R3 (Vulkan 1.4.368) from $turnipZip..."
    $zipSrc = [System.IO.Compression.ZipFile]::OpenRead($turnipZip)
    try {
        $entrySo = $zipSrc.GetEntry('libvulkan_freedreno.so')
        if (-not $entrySo) { throw "libvulkan_freedreno.so not found in $turnipZip" }

        $rawSo = Join-Path $tempDir 'turnip_raw.so'
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entrySo, $rawSo, $true)

        Copy-Item $rawSo (Join-Path $tempDir 'vulkan.adreno_gen8.so') -Force
        Copy-Item $rawSo (Join-Path $tempDir 'vulkan.adreno_a7xx.so') -Force
        Copy-Item $rawSo (Join-Path $tempDir 'vulkan.freedreno.so') -Force
        Copy-Item $rawSo (Join-Path $tempDir 'libvulkan_freedreno.so') -Force
        Remove-Item $rawSo -Force
    } finally {
        $zipSrc.Dispose()
    }

    Write-Host "Copying updated 13.0.0 configuration files and metadata..."
    Copy-Item (Join-Path $configDir '*') $tempDir -Force

    $stageFiles = Get-ChildItem $tempDir -File
    Write-Host "`nStaged $($stageFiles.Count) files in distribution:"
    $stageFiles | Select-Object Name, Length | Format-Table -AutoSize

    # 3. Define output archives
    $destFiles = @(
        (Join-Path $switchRoot 'Files\STORM_DRIVER_13.0.0.zip'),
        (Join-Path $driverRoot 'Files\STORM_DRIVER_13.0.0.zip')
    )

    foreach ($dest in $destFiles) {
        $parent = Split-Path $dest -Parent
        if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
        if (Test-Path $dest) { Remove-Item $dest -Force }
    }

    # Clean stale 12.0.0 in switchRoot\Files (keeping historical archive in driverRoot\Files)
    $staleSwitch12 = Join-Path $switchRoot 'Files\STORM_DRIVER_12.0.0.zip'
    $staleSwitch12Tmp = Join-Path $switchRoot 'Files\STORM_DRIVER_12.0.0.zip.tmp'
    if (Test-Path $staleSwitch12) { Remove-Item $staleSwitch12 -Force }
    if (Test-Path $staleSwitch12Tmp) { Remove-Item $staleSwitch12Tmp -Force }

    $primaryZip = $destFiles[0]
    Write-Host "Creating primary zip archive: $primaryZip..."
    $zipArchive = [System.IO.Compression.ZipFile]::Open($primaryZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $stageFiles) {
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

    # Sign with STORM SERTIFICATE
    $jarsigner = 'C:\Users\ReiKa\.jdks\jdk-21.0.12.1+1\bin\jarsigner.exe'
    $keystore = 'F:\STORM ALL PROJECTS\.storm-secrets\STORM_SERTIFICATE.jks'
    $storePass = 'STORM_SIGNATURE_MASTER_2026!'
    $alias = 'SIGNATURE'

    if ((Test-Path $jarsigner) -and (Test-Path $keystore)) {
        Write-Host "Signing $primaryZip with unified STORM SERTIFICATE..."
        & $jarsigner -keystore $keystore -storepass $storePass -keypass $storePass $primaryZip $alias
        if ($LASTEXITCODE -ne 0) {
            throw "jarsigner signing failed with exit code $LASTEXITCODE"
        } else {
            Write-Host "STORM SERTIFICATE signature applied successfully."
        }
    }

    # Apply POSIX 0755/0644 attributes to the signed archive
    Write-Host "Applying POSIX 0755/0644 permissions to signed archive..."
    $pythonScript = @"
import zipfile, os

zpath = r'$primaryZip'
entries = []
with zipfile.ZipFile(zpath, 'r') as zin:
    for info in zin.infolist():
        entries.append((info, zin.read(info.filename)))

temp_zip = zpath + '.perm.tmp'
with zipfile.ZipFile(temp_zip, 'w', compression=zipfile.ZIP_DEFLATED) as zout:
    for info, data in entries:
        new_info = zipfile.ZipInfo(info.filename, date_time=info.date_time)
        new_info.compress_type = info.compress_type
        new_info.comment = info.comment
        new_info.extra = info.extra
        new_info.create_system = 3  # UNIX
        if info.filename.endswith('.so'):
            new_info.external_attr = 0o100755 << 16  # -rwxr-xr-x
        else:
            new_info.external_attr = 0o100644 << 16  # -rw-r--r--
        zout.writestr(new_info, data)

os.replace(temp_zip, zpath)
"@
    python -c $pythonScript

    # Final verification with jarsigner
    Write-Host "Verifying signature with jarsigner -verify..."
    & $jarsigner -verify $primaryZip
    if ($LASTEXITCODE -ne 0) {
        throw "jarsigner -verify failed with exit code $LASTEXITCODE"
    }
    Write-Host "jarsigner -verify verified OK."

    for ($i = 1; $i -lt $destFiles.Count; $i++) {
        Copy-Item $primaryZip $destFiles[$i] -Force
    }

    Write-Host "`n=== Created STORM_DRIVER_13.0.0.zip successfully ==="
    Get-Item $destFiles | Select-Object FullName, Length, LastWriteTime | Format-Table -AutoSize
    Get-FileHash $primaryZip -Algorithm SHA256 | Format-List
} finally {
    if (Test-Path $tempDir) {
        Remove-Item $tempDir -Recurse -Force
    }
}
