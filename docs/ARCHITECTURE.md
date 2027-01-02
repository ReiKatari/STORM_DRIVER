# Архитектура STORM DRIVER 14.1.0

## 1. Настоящий мультиплатформенный бандл (Adreno + Arm Mali + Samsung Xclipse)
В **STORM DRIVER 14.1.0** собраны **6 независимых проверенных ARM64 Vulkan бинарников** (в 5 официальных подписанных дистрибутивах):

| Бэкенд | Файл `.so` | Апстрим-база | Vulkan API | Целевые GPU | Точки входа ELF |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Adreno Gen8 (A8xx)** | `vulkan.adreno_gen8.so` | `Banners-Turnip 27.0.0-20270101-r4-A8xx` (`git-156afc3`) | `1.4.370` | Adreno 810, 812, 825, 829, 830, 831, 840, 850 (SM8735-SM8850) | `HMI` |
| **Adreno 7xx / 6xx** | `vulkan.adreno_a7xx.so`, `vulkan.freedreno.so`, `libvulkan_freedreno.so` | Mesa Turnip `27.0.0-R4-patch` (`dbfb907dbf` + MR !45752 + RE Engine) | `1.4.370` | Adreno 610-660, 704-753, 810 (SM7635 A7xx ISA) | `HMI` |
| **Adreno AIO Lite** | `vulkan.freedreno.so` (`_Lite.zip`) | `Banners-Turnip 27.0.0-20270101-r4-Banners-AIO` (`git-156afc3`) | `1.4.370` | Все Adreno 6xx, 7xx, 710/720/722 (изоляция регистров), 8xx | `HMI` |
| **Arm Mali v7-v13** | `libvulkan_malisx2.so` | `bmdhacks/malisx2 0.8.1` (`62af14b8d4`, PGO) | `1.3` | Mali G31/G51/G52/G76, G57/G68/G77/G78, G310-G710, G615/G715, G620/G720, G625/G725/G925 | `HMI` + `vk_icdGetInstanceProcAddr` |
| **Arm Mali v6-v14** | `libvulkan_panfrost.so` | `Mesa PanVK 27.0.0-devel` (`zenithblue 521d5e60aa`, без `libc++.so`) | `1.4` | Mali G71/G72 (v6), v7-v13, Mali-G1-Ultra (v14) | `HMI` + `vk_icdGetInstanceProcAddr` |
| **Samsung Xclipse** | `vulkan.radeon.so` | `Mesa RADV Xclipse 2.0.0` (`JimVulkan 27c7d7c`, PGO) | `1.4.370` | Exynos Xclipse 530/540/550/920/940/950/960 | `HMI` + `vk_icdGetInstanceProcAddr` |

## 2. Изоляция `meta.json` и `storm_driver.metadata.json` (100% совместимость со всеми 18 эмуляторами STORM)
Аудит всех 18 эмуляторов STORM выявил критические особенности существующих APK-загрузчиков:
1. В `STORM SWITCH` (`native.cpp`) проверка `is_driver_malisx2()` сканирует текст `meta.json` на подстроку `malisx2` и при ее наличии отключает драйвер на Adreno.
2. В 13 эмуляторах Group A (`VulkanDriverRepository.kt`) проверка `isDriverCompatibleWithCurrentGpu()` на Adreno отклоняет драйверы, у которых в `description` встречаются слова `mali`, `panvk`, `xclipse`.
3. В 17 эмуляторах `selectDriverFile()` проверяет `libraryName` из `meta.json` раньше ветки `preferMaliPanvk`.

Поэтому в **STORM DRIVER 14.1.0**:
- `meta.json` основного универсального архива `STORM_DRIVER_14.1.0.zip` не содержит токенов-триггеров чужих вендоров и записывается **первым** файлом в ZIP.
- Вся мета-атрибуция унифицирована под единый бренд `STORM TEAM`.
- Полная multi-GPU карта, OEM-квирки и `.rodata`-верифицированные профили вынесены в `storm_driver.metadata.json` (суффикс `.metadata.` игнорируется старыми парсерами `*.json`).
- Для гарантированной работы на **Arm Mali**, **Samsung Xclipse** и **слабых 3-4 ГБ устройствах** прямо сейчас в релиз включены выделенные подписанные дистрибутивы:
  - `STORM_DRIVER_14.1.0_Mali_SX2.zip` (`libraryName: "libvulkan_malisx2.so"`, `minApi: 29`)
  - `STORM_DRIVER_14.1.0_Mali_PanVK.zip` (`libraryName: "libvulkan_panfrost.so"`, `minApi: 29`)
  - `STORM_DRIVER_14.1.0_Xclipse.zip` (`libraryName: "vulkan.radeon.so"`, `minApi: 34`)
  - `STORM_DRIVER_14.1.0_Lite.zip` (`libraryName: "vulkan.freedreno.so"`, ~2.7 МБ `Banners-AIO`, `minApi: 24`)

## 3. Zero-Hallucination driconf и env-профили (проверено по `.rodata` ELF)
Все 4 синхронизированных файла (`00-storm.conf`, `drirc`, `drirc.conf`, `drirc.xml`) и все переменные окружения в `storm_driver.metadata.json` проверены автотестами против реального `.rodata` каждого `.so`:
- **Turnip (`109` профилей):** `tu_allow_concurrent_binning`, `tu_allow_oob_indirect_ubo_loads`, `tu_use_tex_coord_round_nearest_even_mode`, `tu_enable_fast_border_color_for_undefined_formats`, `tu_enable_d24s8_border_color_workaround`, `tu_enable_re_engine_compat`, `dual_color_blend_by_location`, `vk_x11_override_min_image_count`, `vk_wsi_force_bgra8_unorm_first`.
- **PanVK (`10` профилей + 12 проверенных env-ключей):** `pan_enable_vertex_pipeline_stores_atomics`, `pan_force_enable_shader_atomics`, `dual_color_blend_by_location`, `vk_wsi_force_bgra8_unorm_first`, `vk_x11_override_min_image_count`, а также `PANVK_CMD_POOL_AUTOTRIM`, `PANVK_COMPILE_HEAP_TRIM`, `PANVK_CMD_SLAB_CACHE`, `PANVK_KBASE_TILER_IR`, `PANVK_GS_PT_SKIP`, `PANVK_BC_MODE`, `PANVK_BC_AFRC`, `PANVK_BC_RAW`, `PANVK_CSF_SKIP_IDLE_SUBQUEUES`, `PANVK_CSF_FS_IDLE_CLEAN`, `PANVK_MEM_BUDGET`, `PANVK_MEM_BUDGET_HEADROOM_MB`.
- **RADV Xclipse (`9` профилей + 2 проверенных env-ключа):** `radv_enable_unified_heap_on_apu`, `radv_xclipse_placed_maps`, `radv_xclipse_dcc_small`, `radv_xclipse_alloc_2gb`, `radv_enable_mrt_output_nan_fixup`, `radv_force_nan_preserve_min_max`, `radv_disable_trunc_coord`, `dual_color_blend_by_location`, `vk_wsi_force_bgra8_unorm_first`, `vk_x11_override_min_image_count`, `RADV_XCLIPSE_ANTILAG`, `RADV_XCLIPSE_NO_BC_EMU`.

## 4. Полное покрытие Nintendo Switch 2 (Tier 9) и всех 18 эмуляторов STORM
- Синхронизированы все **18 реальных TitleID Nintendo Switch 2 (`0400...`)** из `STORM SWITCH 20.15.0` и универсальный `0400...` catch-all.
- Добавлены персональные профили `executable` и `application_name_match` для всех 18 эмуляторов STORM и `STORM RETROARCH`.

## 5. Производительность, латентность и стабильность на слабых и флагманских устройствах
- **Qualcomm Adreno:** нативный `Banners-Turnip A8xx` для 810-850, `Turnip R4-patch` (MR !45752 + RE Engine) для 6xx/7xx, компактный `Banners-AIO` (2.7 МБ) с изоляцией регистров 710/720/722 и `FD_DEV_FEATURES=enable_tp_ubwc_flag_hint=1` для Samsung OneUI 8 Gen 2.
- **Arm Mali:** `malisx2 0.8.1` (резерв 3.5 ГБ VA на G31, kbase 1.5-1.17, 2x readback, фиксы Huawei G610 / Pixel / Allwinner) и `PanVK 27.0.0` (Tiler IR против OOM, pass-through GS skip `-98%`, BCn->AFRC `-50%` VRAM, `-160 МБ` RAM, `PANVK_MEM_BUDGET=1`).
- **Samsung Exynos Xclipse:** `RADV Xclipse 2.0.0` (рабочий RT на 920/940/950/960, 1.7x быстрее RT на 920/940, быстрые Task/Mesh шейдеры без лимита indirect task draw, фиксы зависаний `#38/#48/#50/#34`, `RADV_XCLIPSE_ANTILAG=1` снижает задержку с `~51 ms` до `~34 ms`).
