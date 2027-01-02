import json
import os
import re
import struct
import subprocess
import unittest
import xml.etree.ElementTree as ET
import zipfile


BUILD_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DRIVER_ROOT = os.path.dirname(BUILD_ROOT)
CONFIG_DIR = os.path.join(BUILD_ROOT, "config")
FILES_DIR = os.path.join(DRIVER_ROOT, "Files")
VERSION = "14.1.0"

EXPECTED_ARCHIVES = {
    f"STORM_DRIVER_{VERSION}.zip": {
        "libraryName": "vulkan.freedreno.so",
        "minApi": 24,
        "required_so": [
            "vulkan.adreno_gen8.so",
            "vulkan.adreno_a7xx.so",
            "vulkan.freedreno.so",
            "libvulkan_freedreno.so",
            "libvulkan_malisx2.so",
            "libvulkan_panfrost.so",
            "vulkan.radeon.so",
        ],
        "max_size_mb": 40.0,
    },
    f"STORM_DRIVER_{VERSION}_Mali_SX2.zip": {
        "libraryName": "libvulkan_malisx2.so",
        "minApi": 29,
        "required_so": ["libvulkan_malisx2.so"],
        "max_size_mb": 10.0,
    },
    f"STORM_DRIVER_{VERSION}_Mali_PanVK.zip": {
        "libraryName": "libvulkan_panfrost.so",
        "minApi": 29,
        "required_so": ["libvulkan_panfrost.so"],
        "max_size_mb": 15.0,
    },
    f"STORM_DRIVER_{VERSION}_Xclipse.zip": {
        "libraryName": "vulkan.radeon.so",
        "minApi": 34,
        "required_so": ["vulkan.radeon.so"],
        "max_size_mb": 10.0,
    },
    f"STORM_DRIVER_{VERSION}_Lite.zip": {
        "libraryName": "vulkan.freedreno.so",
        "minApi": 24,
        "required_so": ["vulkan.freedreno.so"],
        "max_size_mb": 3.5,
    },
}

FORBIDDEN_DESTRUCTIVE_OPTIONS = {
    "tu_dont_care_as_load",
    "disable_conservative_lrz",
    "tu_ignore_frag_depth_direction",
    "tu_override_uncached_as_cache_coherent",
    # Purged hallucinated 13.0.0 options:
    "pan_allow_concurrent_queues",
    "pan_bcn_passthrough",
    "pan_astc_passthrough",
    "pan_descriptor_indexing",
    "pan_dynamic_rendering",
    "pan_csf_sync_queue",
    "pan_hsr_prepass",
    "pan_afbc_enable",
}

FORBIDDEN_UNICODE_DASHES = ("\u2012", "\u2013", "\u2014", "\u2015", "\u2026", "\u00b7")


def parse_elf64_arm64(data: bytes) -> dict:
    if len(data) < 64 or data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
        return {"valid": False}
    e_machine = struct.unpack_from("<H", data, 18)[0]
    e_shoff = struct.unpack_from("<Q", data, 40)[0]
    e_shentsize = struct.unpack_from("<H", data, 58)[0]
    e_shnum = struct.unpack_from("<H", data, 60)[0]
    e_shstrndx = struct.unpack_from("<H", data, 62)[0]
    shstr_off = struct.unpack_from("<Q", data, e_shoff + e_shstrndx * e_shentsize + 24)[0]
    shstr_sz = struct.unpack_from("<Q", data, e_shoff + e_shstrndx * e_shentsize + 32)[0]
    shstr = data[shstr_off : shstr_off + shstr_sz]

    sections = {}
    for i in range(e_shnum):
        off = e_shoff + i * e_shentsize
        sh_name, sh_type, _, _, sh_offset, sh_size, sh_link = struct.unpack_from("<IIQQQQI", data, off)
        end = shstr.find(b"\x00", sh_name)
        sections[shstr[sh_name:end].decode("ascii", "ignore")] = (sh_type, sh_offset, sh_size, sh_link)

    exported = set()
    needed = []
    if ".dynsym" in sections and ".dynstr" in sections:
        _, sym_off, sym_sz, _ = sections[".dynsym"]
        _, str_off, str_sz, _ = sections[".dynstr"]
        dynstr = data[str_off : str_off + str_sz]
        for pos in range(sym_off, sym_off + sym_sz, 24):
            st_name, _, _, st_shndx = struct.unpack_from("<IBBH", data, pos)
            if st_shndx != 0 and st_name < len(dynstr):
                end = dynstr.find(b"\x00", st_name)
                sname = dynstr[st_name:end].decode("ascii", "ignore")
                if sname in (
                    "HMI",
                    "vk_icdGetInstanceProcAddr",
                    "vkGetInstanceProcAddr",
                    "vk_icdNegotiateLoaderICDInterfaceVersion",
                ):
                    exported.add(sname)

    if ".dynamic" in sections and ".dynstr" in sections:
        _, dyn_off, dyn_sz, _ = sections[".dynamic"]
        _, str_off, str_sz, _ = sections[".dynstr"]
        dynstr = data[str_off : str_off + str_sz]
        for pos in range(dyn_off, dyn_off + dyn_sz, 16):
            d_tag, d_val = struct.unpack_from("<qQ", data, pos)
            if d_tag == 1 and d_val < len(dynstr):
                end = dynstr.find(b"\x00", d_val)
                needed.append(dynstr[d_val:end].decode("ascii", "ignore"))
            elif d_tag == 0:
                break

    return {"valid": True, "machine": e_machine, "exported": exported, "needed": needed}


class StormDriverConfigTests(unittest.TestCase):
    def test_driconf_xml_valid_and_synced(self):
        ref_path = os.path.join(CONFIG_DIR, "00-storm.conf")
        with open(ref_path, "rb") as f:
            ref_bytes = f.read()
        root = ET.fromstring(ref_bytes.decode("utf-8"))
        self.assertEqual(root.tag, "driconf")

        for alias in ("drirc", "drirc.conf", "drirc.xml"):
            with open(os.path.join(CONFIG_DIR, alias), "rb") as f:
                alias_bytes = f.read()
            self.assertEqual(ref_bytes, alias_bytes, f"{alias} is out of sync with 00-storm.conf")

    def test_no_destructive_or_hallucinated_options(self):
        root = ET.parse(os.path.join(CONFIG_DIR, "00-storm.conf")).getroot()
        for opt in root.findall(".//option"):
            name = opt.attrib["name"]
            self.assertNotIn(name, FORBIDDEN_DESTRUCTIVE_OPTIONS, f"Forbidden option found: {name}")

    def test_all_18_storm_emulators_and_switch2_covered(self):
        with open(os.path.join(CONFIG_DIR, "00-storm.conf"), encoding="utf-8") as f:
            xml_text = f.read()
        required_tokens = [
            "dev.storm_switch",
            "com.storm3ds.emulator",
            "com.stormds.emulator",
            "com.stormwiiu.emulator",
            "com.stormgcw.emulator",
            "com.stormsaturn.emulator",
            "com.stormn64.emulator",
            "com.stormdream.emulator",
            "com.storm3do.emulator",
            "com.stormjaguar.emulator",
            "com.stormnes.emulator",
            "com.stormsnes.emulator",
            "com.stormgbca.emulator",
            "com.stormmega.emulator",
            "com.stormneogeo.emulator",
            "com.stormgrafx.emulator",
            "com.stormatari.emulator",
            "com.stormspectrum.emulator",
            "com.storm.retroarch",
            # Verified Switch 2 Title IDs from STORM SWITCH 20.15.0:
            "0400C3F00006E000",  # Mario Kart World
            "040074A01BF12000",  # Donkey Kong Bananza
            "040041E0212AE000",  # Fast Fusion
            "0400E88025B1A000",  # StarFox
            "04007EF01F8AE000",  # Fire Emblem
            "0400D4201C6EA000",  # Mario Tennis Fever
            "0400486024DEC000",  # Ocarina of Time S2
            "04003F40232DE000",  # Hyrule Warriors Age of Imprisonment
            "0400DB100C300000",  # The Duskbloods
            "0400453019AA8000",  # Xenoblade X DE S2
            "0400[0-9A-Fa-f]{12}",  # Generic NX2 catch-all
        ]
        for tok in required_tokens:
            self.assertIn(tok, xml_text, f"Missing required profile token in 00-storm.conf: {tok}")

    def test_primary_meta_json_is_safe_for_legacy_adreno_loaders(self):
        with open(os.path.join(CONFIG_DIR, "meta.json"), encoding="utf-8") as f:
            raw = f.read()
        meta = json.loads(raw)
        self.assertEqual(meta["schemaVersion"], 1)
        self.assertEqual(meta["version"], VERSION)
        self.assertEqual(meta["driverVersion"], VERSION)
        self.assertEqual(meta["libraryName"], "vulkan.freedreno.so")
        self.assertFalse(meta["version"].lower().startswith("v"))
        low = raw.lower()
        # Critical: prevent legacy STORM SWITCH native.cpp L336 and Group A VulkanDriverRepository L632 false rejection
        for trap in ("malisx2", "mali", "panvk", "panfrost", "xclipse", "powervr"):
            self.assertNotIn(trap, low, f"Legacy Adreno filter trap token '{trap}' leaked into primary meta.json")

    def test_metadata_manifest_valid_schema(self):
        with open(os.path.join(CONFIG_DIR, "storm_driver.metadata.json"), encoding="utf-8") as f:
            m = json.load(f)
        self.assertEqual(m["schema"], "storm.driver_manifest/2")
        self.assertEqual(m["version"], VERSION)
        for key in ("adreno_gen8", "adreno_a7xx_a6xx", "adreno_aio_lite", "arm_mali_sx2", "arm_mali_panvk", "samsung_xclipse"):
            self.assertIn(key, m["backends"])
        self.assertIn("oemQuirks", m)

    def test_zero_unicode_dashes_in_new_files(self):
        check_files = [
            os.path.join(CONFIG_DIR, "00-storm.conf"),
            os.path.join(CONFIG_DIR, "meta.json"),
            os.path.join(CONFIG_DIR, "storm_driver.metadata.json"),
            os.path.join(BUILD_ROOT, "README.md"),
            os.path.join(BUILD_ROOT, "docs", "ARCHITECTURE.md"),
            os.path.join(BUILD_ROOT, "docs", "INSTALLATION.md"),
            os.path.join(BUILD_ROOT, "docs", "EMULATOR_INTEGRATION_GUIDE.md"),
            os.path.join(BUILD_ROOT, "package_driver_1410.ps1"),
        ]
        for fp in check_files:
            with open(fp, encoding="utf-8") as f:
                txt = f.read()
            for ch in FORBIDDEN_UNICODE_DASHES:
                self.assertNotIn(ch, txt, f"Forbidden Unicode dash/ellipsis {repr(ch)} in {fp}")

    def test_brand_and_root_hygiene_compliance(self):
        active_files = [
            os.path.join(CONFIG_DIR, "meta.json"),
            os.path.join(CONFIG_DIR, "storm_driver.metadata.json"),
            os.path.join(BUILD_ROOT, "package_driver_1410.ps1"),
            os.path.join(BUILD_ROOT, "README.md"),
            os.path.join(BUILD_ROOT, "THIRD_PARTY_NOTICES.md"),
            os.path.join(BUILD_ROOT, "docs", "ARCHITECTURE.md"),
            os.path.join(BUILD_ROOT, "docs", "INSTALLATION.md"),
            os.path.join(BUILD_ROOT, "docs", "EMULATOR_INTEGRATION_GUIDE.md"),
        ]
        for fp in active_files:
            with open(fp, encoding="utf-8") as f:
                txt = f.read()
            self.assertNotIn("STORM SOFT", txt, f"Legacy brand 'STORM SOFT' found in {fp}")
            self.assertIsNone(re.search(r"STORM TEAM\s+(?:v?13|v?14|v?9|v?10|v?11|v?12)", txt), f"Versioned team brand found in {fp}")
        with open(os.path.join(CONFIG_DIR, "meta.json"), encoding="utf-8") as f:
            meta = json.load(f)
        for k in ("version", "packageVersion", "driverVersion"):
            self.assertFalse(str(meta[k]).lower().startswith("v"), f"Forbidden v prefix in meta.json:{k}={meta[k]}")
        self.assertFalse(os.path.exists(os.path.join(BUILD_ROOT, "storm_release_gate_receipt.json")), "Stray receipt must not exist at repo root")
        ui_files = []
        for dirpath, dirnames, filenames in os.walk(BUILD_ROOT):
            dirnames[:] = [d for d in dirnames if d not in (".git", ".agents", "WORK", "__pycache__")]
            for fn in filenames:
                if fn.lower().endswith((".html", ".htm", ".css", ".js", ".mjs", ".tsx", ".jsx")):
                    ui_files.append(os.path.join(dirpath, fn))
        self.assertEqual(ui_files, [], f"Driver repo must not contain UI/web files: {ui_files}")


class StormDriverArchiveAndEmulatorActivationTests(unittest.TestCase):
    def _skip_if_no_archives(self):
        uni = os.path.join(FILES_DIR, f"STORM_DRIVER_{VERSION}.zip")
        if not os.path.isfile(uni):
            self.skipTest("Built binary archives not present (CI config-only run)")

    def test_all_5_archives_structure_posix_elf_and_signatures(self):
        self._skip_if_no_archives()
        jarsigner = r"C:\Users\ReiKa\.jdks\jdk-21.0.12.1+1\bin\jarsigner.exe"
        for zname, spec in EXPECTED_ARCHIVES.items():
            zpath = os.path.join(FILES_DIR, zname)
            self.assertTrue(os.path.isfile(zpath), f"Missing built archive: {zpath}")
            size_mb = os.path.getsize(zpath) / (1024 * 1024)
            self.assertLessEqual(size_mb, spec["max_size_mb"], f"{zname} exceeded size cap ({size_mb:.2f} MB)")

            # ZIP magic header
            with open(zpath, "rb") as f:
                self.assertEqual(f.read(4), b"PK\x03\x04", f"Bad ZIP magic in {zname}")

            with zipfile.ZipFile(zpath, "r") as zf:
                infos = zf.infolist()
                names = [i.filename for i in infos]
                non_meta_inf = [n for n in names if not n.startswith("META-INF/")]
                self.assertEqual(non_meta_inf[0], "meta.json", f"meta.json must be first payload entry in {zname}")

                total_uncompressed = 0
                for info in infos:
                    norm = info.filename.replace("\\", "/")
                    self.assertFalse(norm.startswith("/") or ".." in norm, f"Zip-Slip risk: {norm}")
                    total_uncompressed += info.file_size
                    self.assertEqual(info.create_system, 3, f"Expected UNIX create_system in {zname}:{norm}")
                    mode = info.external_attr >> 16
                    if norm.endswith(".so"):
                        self.assertEqual(mode, 0o100755, f"Expected 0755 on {zname}:{norm}, got {oct(mode)}")
                    else:
                        self.assertEqual(mode, 0o100644, f"Expected 0644 on {zname}:{norm}, got {oct(mode)}")

                self.assertLess(total_uncompressed, 512 * 1024 * 1024)
                self.assertIn("META-INF/MANIFEST.MF", names)
                self.assertIn("META-INF/SIGNATUR.SF", names)
                self.assertIn("META-INF/SIGNATUR.RSA", names)

                meta = json.loads(zf.read("meta.json").decode("utf-8"))
                self.assertEqual(meta["libraryName"], spec["libraryName"])
                self.assertEqual(meta["minApi"], spec["minApi"])
                self.assertIn(meta["libraryName"], names)

                for so_name in spec["required_so"]:
                    self.assertIn(so_name, names, f"Missing {so_name} in {zname}")
                    elf = parse_elf64_arm64(zf.read(so_name))
                    self.assertTrue(elf["valid"], f"Invalid ELF in {zname}:{so_name}")
                    self.assertEqual(elf["machine"], 183, f"Non-AArch64 ELF in {zname}:{so_name}")
                    self.assertIn("HMI", elf["exported"], f"Missing HMI symbol in {zname}:{so_name}")
                    if so_name in ("libvulkan_malisx2.so", "libvulkan_panfrost.so", "vulkan.radeon.so"):
                        self.assertIn("vk_icdGetInstanceProcAddr", elf["exported"])
                        self.assertIn("vk_icdNegotiateLoaderICDInterfaceVersion", elf["exported"])
                        self.assertNotIn("libc++.so", elf["needed"], f"Unexpected libc++.so dep in {so_name}")

            if os.path.isfile(jarsigner):
                proc = subprocess.run([jarsigner, "-verify", zpath], capture_output=True, text=True)
                self.assertEqual(proc.returncode, 0, f"jarsigner -verify failed for {zname}: {proc.stdout} {proc.stderr}")

    def test_zero_hallucination_every_driconf_option_exists_in_real_so_rodata(self):
        self._skip_if_no_archives()
        zpath = os.path.join(FILES_DIR, f"STORM_DRIVER_{VERSION}.zip")
        root = ET.parse(os.path.join(CONFIG_DIR, "00-storm.conf")).getroot()
        with zipfile.ZipFile(zpath, "r") as zf:
            driver_to_so = {
                "turnip": zf.read("vulkan.adreno_a7xx.so"),
                "freedreno": zf.read("vulkan.adreno_a7xx.so"),
                "panvk": zf.read("libvulkan_panfrost.so"),
                "radv": zf.read("vulkan.radeon.so"),
            }
            for dev in root.findall("device"):
                drv = dev.attrib.get("driver", "")
                self.assertIn(drv, driver_to_so, f"Unexpected driver block: {drv}")
                blob = driver_to_so[drv]
                opts = sorted({o.attrib["name"] for o in dev.findall(".//option")})
                for opt in opts:
                    self.assertIn(
                        opt.encode("ascii"),
                        blob,
                        f"HALLUCINATED DRICONF OPTION '{opt}' in <device driver='{drv}'> not found in binary .rodata!",
                    )

    def test_metadata_env_knobs_verified_in_binary_rodata(self):
        self._skip_if_no_archives()
        zpath = os.path.join(FILES_DIR, f"STORM_DRIVER_{VERSION}.zip")
        with open(os.path.join(CONFIG_DIR, "storm_driver.metadata.json"), encoding="utf-8") as f:
            manifest = json.load(f)
        with zipfile.ZipFile(zpath, "r") as zf:
            gen8_blob = zf.read("vulkan.adreno_gen8.so")
            elf_gen8 = parse_elf64_arm64(gen8_blob)
            self.assertTrue(elf_gen8["valid"])
            self.assertEqual(elf_gen8["machine"], 183)
            self.assertIn("HMI", elf_gen8["exported"])
            self.assertNotIn("libc++.so", elf_gen8["needed"])

            a7xx_blob = zf.read("vulkan.adreno_a7xx.so")
            panvk_blob = zf.read("libvulkan_panfrost.so")
            radv_blob = zf.read("vulkan.radeon.so")

        # Verify every PanVK env var in recommendedEnv and panvkLowRamEnv
        panvk_envs = set(manifest["backends"]["arm_mali_panvk"]["recommendedEnv"].keys())
        panvk_envs |= set(manifest["deviceTiers"]["low_end_3gb_4gb_thermal_eco"]["panvkLowRamEnv"].keys())
        for env_key in sorted(panvk_envs):
            self.assertIn(env_key.encode("ascii"), panvk_blob, f"Missing PanVK env knob in .rodata: {env_key}")

        # Verify every RADV env var
        radv_envs = set(manifest["backends"]["samsung_xclipse"]["recommendedEnv"].keys())
        radv_envs |= set(manifest["backends"]["samsung_xclipse"]["optionalLowLatencyEnv"].keys())
        radv_envs |= set(manifest["oemQuirks"]["xclipse_antilag"]["env"].keys())
        for env_key in sorted(radv_envs):
            self.assertIn(env_key.encode("ascii"), radv_blob, f"Missing RADV env knob in .rodata: {env_key}")

        # Verify Turnip OEM quirk env vars and values
        self.assertIn(b"FD_DEV_FEATURES", a7xx_blob)
        self.assertIn(b"enable_tp_ubwc_flag_hint", a7xx_blob)
        self.assertIn(b"TU_DEBUG", gen8_blob)
        self.assertIn(b"sysmem", gen8_blob)
        self.assertIn(b"deck_emu", gen8_blob)

        # Verify updated upstream commits exist in packaged .so binaries
        self.assertIn(b"156afc3340", gen8_blob)
        self.assertIn(b"27c7d7cb80", radv_blob)
        with zipfile.ZipFile(os.path.join(FILES_DIR, f"STORM_DRIVER_{VERSION}_Lite.zip"), "r") as zf_lite:
            self.assertIn(b"156afc3340", zf_lite.read("vulkan.freedreno.so"))

    def test_18_emulator_selection_and_compatibility_simulation(self):
        """Simulates exact driver filter + .so selection logic of STORM SWITCH, 13 Group A, and 3 Group B emulators."""
        self._skip_if_no_archives()

        def load_zip_info(zname):
            with zipfile.ZipFile(os.path.join(FILES_DIR, zname), "r") as zf:
                meta = json.loads(zf.read("meta.json").decode("utf-8"))
                raw_meta = zf.read("meta.json").decode("utf-8")
                so_files = [n for n in zf.namelist() if n.endswith(".so")]
                return meta, raw_meta, so_files

        def simulate_group_ab_select(so_files, library_name, prefer_adreno, is_adreno8xx, prefer_mali):
            if prefer_adreno:
                if "vulkan.adreno_gen8.so" in so_files and "vulkan.adreno_a7xx.so" in so_files:
                    return "vulkan.adreno_gen8.so" if is_adreno8xx else "vulkan.adreno_a7xx.so"
            if library_name and library_name in so_files:
                return library_name
            if prefer_mali:
                for cand in ("libvulkan_malisx2.so", "libvulkan_panfrost.so"):
                    if cand in so_files:
                        return cand
            return so_files[0]

        def simulate_group_a_compat(meta, is_adreno_turnip, is_mali_sx2_supported):
            combined = " ".join(
                str(x) for x in (meta.get("name", ""), meta.get("description", ""), meta.get("version", ""))
            ).lower()
            is_panvk = any(k in combined for k in ("malisx2", "panvk", "panfrost", "panthor", "libvulkan_panfrost"))
            is_adreno_pkg = any(
                k in combined
                for k in ("turnip", "freedreno", "adreno", "storm_driver", "storm driver", "gen8", "a7xx", "a6xx")
            )
            if is_adreno_turnip:
                if is_panvk or any(k in combined for k in ("mali", "xclipse", "powervr")):
                    return False
                return True
            if is_adreno_pkg:
                return False
            if is_panvk:
                return is_mali_sx2_supported
            return "mali" in combined

        # 1. Universal zip on Adreno 840 (Gen8) and Adreno 750 / 710 / 660 (A7xx/A6xx)
        meta_u, raw_u, sos_u = load_zip_info(f"STORM_DRIVER_{VERSION}.zip")
        self.assertNotIn("malisx2", raw_u.lower())  # STORM SWITCH native.cpp L336 safe
        self.assertTrue(simulate_group_a_compat(meta_u, is_adreno_turnip=True, is_mali_sx2_supported=False))
        self.assertEqual(simulate_group_ab_select(sos_u, meta_u["libraryName"], True, True, False), "vulkan.adreno_gen8.so")
        self.assertEqual(simulate_group_ab_select(sos_u, meta_u["libraryName"], True, False, False), "vulkan.adreno_a7xx.so")

        # 2. Dedicated Mali SX2 zip on Arm Mali v7-v13 (G31..G925) across ALL 18 emulators
        meta_m, _, sos_m = load_zip_info(f"STORM_DRIVER_{VERSION}_Mali_SX2.zip")
        self.assertTrue(simulate_group_a_compat(meta_m, is_adreno_turnip=False, is_mali_sx2_supported=True))
        self.assertEqual(simulate_group_ab_select(sos_m, meta_m["libraryName"], False, False, True), "libvulkan_malisx2.so")
        self.assertIn("malisx2", meta_m["libraryName"].lower())  # STORM SWITCH isMalisx2Metadata == true

        # 3. Dedicated Mali PanVK zip on Arm Mali v6-v14 across ALL 18 emulators
        meta_p, _, sos_p = load_zip_info(f"STORM_DRIVER_{VERSION}_Mali_PanVK.zip")
        self.assertTrue(simulate_group_a_compat(meta_p, is_adreno_turnip=False, is_mali_sx2_supported=True))
        self.assertEqual(simulate_group_ab_select(sos_p, meta_p["libraryName"], False, False, True), "libvulkan_panfrost.so")
        self.assertIn("panfrost", meta_p["libraryName"].lower())  # STORM SWITCH isPanVkMetadata == true

        # 4. Dedicated Xclipse zip on Samsung Xclipse
        meta_x, _, sos_x = load_zip_info(f"STORM_DRIVER_{VERSION}_Xclipse.zip")
        self.assertEqual(simulate_group_ab_select(sos_x, meta_x["libraryName"], False, False, False), "vulkan.radeon.so")

        # 5. Lite zip on Low-End Adreno 6xx/710/720
        meta_l, raw_l, sos_l = load_zip_info(f"STORM_DRIVER_{VERSION}_Lite.zip")
        self.assertNotIn("malisx2", raw_l.lower())
        self.assertTrue(simulate_group_a_compat(meta_l, is_adreno_turnip=True, is_mali_sx2_supported=False))
        self.assertEqual(simulate_group_ab_select(sos_l, meta_l["libraryName"], True, False, False), "vulkan.freedreno.so")


if __name__ == "__main__":
    unittest.main()
