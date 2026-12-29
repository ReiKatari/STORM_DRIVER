# Архитектура STORM DRIVER 14.0.0

## 1. Настоящий мультиплатформенный бандл (Adreno + Arm Mali + Samsung Xclipse)
Вплоть до версии `13.0.0` архив драйвера содержал 4 копии одного бинарника Turnip, без реальных библиотек для Arm Mali и Samsung Xclipse.
В **STORM DRIVER 14.0.0** реализована настоящая мультиплатформенная архитектура из **5 независимых проверенных ARM64 Vulkan бинарников** (и 5 официальных подписанных дистрибутивов):

| Бэкенд | Файл `.so` | Апстрим-база | Vulkan API | Целевые GPU | Точки входа ELF |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Adreno Gen8** | `vulkan.adreno_gen8.so` | Mesa Turnip `27.0.0-R4` (`da3f9ea9b1`) | `1.4.370` | Adreno 825, 829, 830, 831, 840 (SM8850 / SM8750) | `HMI` |
| **Adreno 7xx / 6xx** | `vulkan.adreno_a7xx.so`, `vulkan.freedreno.so`, `libvulkan_freedreno.so` | Mesa Turnip `27.0.0-R4-patch` (`dbfb907dbf` + MR !45752 + RE Engine) | `1.4.370` | Adreno 610-660, 704-753, 810 (SM7635 A7xx ISA) | `HMI` |
| **Arm Mali v7-v13** | `libvulkan_malisx2.so` | `bmdhacks/malisx2 0.8.1` (`62af14b8d4`, PGO) | `1.3` | Mali G31/G51/G52/G76, G57/G68/G77/G78, G310-G710, G615/G715, G620/G720, G625/G725/G925 | `HMI` + `vk_icdGetInstanceProcAddr` |
| **Arm Mali v6-v14** | `libvulkan_panfrost.so` | `Mesa PanVK 27.0.0-devel` (`zenithblue 521d5e60aa`, без `libc++.so`) | `1.4` | Mali G71/G72 (v6), v7-v13, Mali-G1-Ultra (v14) | `HMI` + `vk_icdGetInstanceProcAddr` |
| **Samsung Xclipse** | `vulkan.radeon.so` | `Mesa RADV 27.0.0-devel-lto` (`JimVulkan 1fb017bd6f`) | `1.4.368` | Exynos Xclipse 530/540/920/940/950 | `HMI` + `vk_icdGetInstanceProcAddr` |

## 2. Изоляция `meta.json` и `storm_driver.metadata.json` (100% совместимость со всеми 18 эмуляторами STORM)
Аудит всех 18 эмуляторов STORM выявил две критические особенности существующих APK-загрузчиков:
1. В `STORM SWITCH` (`native.cpp`) проверка `is_driver_malisx2()` сканирует текст `meta.json` на подстроку `malisx2` и при ее наличии отключает драйвер на Adreno.
2. В 13 эмуляторах Group A (`VulkanDriverRepository.kt`) проверка `isDriverCompatibleWithCurrentGpu()` на Adreno отклоняет драйверы, у которых в `description` встречаются слова `mali`, `panvk`, `xclipse`.
3. В 17 эмуляторах `selectDriverFile()` проверяет `libraryName` из `meta.json` раньше ветки `preferMaliPanvk`.

Поэтому в **STORM DRIVER 14.0.0**:
- `meta.json` основного универсального архива `STORM_DRIVER_14.0.0.zip` намеренно не содержит токенов-триггеров чужих вендоров и записывается **первым** файлом в ZIP.
- Полная multi-GPU карта и профили вынесены в `storm_driver.metadata.json` (суффикс `.metadata.` гарантированно игнорируется старыми парсерами `*.json`).
- Для гарантированной работы на **Arm Mali**, **Samsung Xclipse** и **слабых 3-4 ГБ устройствах** прямо сейчас (даже в необновленных APK и сторонних эмуляторах ARMSX2, Dolphin, PPSSPP, Vita3K, Eden, Winlator) в релиз включены выделенные подписанные дистрибутивы:
  - `STORM_DRIVER_14.0.0_Mali_SX2.zip` (`libraryName: "libvulkan_malisx2.so"`, `minApi: 29`)
  - `STORM_DRIVER_14.0.0_Mali_PanVK.zip` (`libraryName: "libvulkan_panfrost.so"`, `minApi: 29`)
  - `STORM_DRIVER_14.0.0_Xclipse.zip` (`libraryName: "vulkan.radeon.so"`, `minApi: 34`)
  - `STORM_DRIVER_14.0.0_Lite.zip` (`libraryName: "vulkan.freedreno.so"`, ~2.5 МБ, `minApi: 24`)

## 3. Zero-Hallucination driconf v14.0.0 (проверено по `.rodata` ELF)
Все 4 синхронизированных файла (`00-storm.conf`, `drirc`, `drirc.conf`, `drirc.xml`) очищены от фантомных `pan_*` и `radv_*` опций из версии 13.0.0 и проверены автотестом против реального `.rodata` каждого `.so`:
- **Turnip (`109` профилей):** `tu_allow_concurrent_binning`, `tu_allow_oob_indirect_ubo_loads`, `tu_use_tex_coord_round_nearest_even_mode`, `tu_enable_fast_border_color_for_undefined_formats`, `tu_enable_d24s8_border_color_workaround`, `tu_enable_re_engine_compat`, `dual_color_blend_by_location`, `vk_x11_override_min_image_count`, `vk_wsi_force_bgra8_unorm_first`.
- **PanVK (`10` профилей):** `pan_enable_vertex_pipeline_stores_atomics`, `pan_force_enable_shader_atomics`, `dual_color_blend_by_location`, `vk_wsi_force_bgra8_unorm_first`, `vk_x11_override_min_image_count`.
- **RADV Xclipse (`9` профилей):** `radv_enable_unified_heap_on_apu`, `radv_xclipse_placed_maps`, `radv_xclipse_dcc_small`, `radv_xclipse_alloc_2gb`, `radv_enable_mrt_output_nan_fixup`, `radv_force_nan_preserve_min_max`, `radv_disable_trunc_coord`, `dual_color_blend_by_location`, `vk_wsi_force_bgra8_unorm_first`, `vk_x11_override_min_image_count`.

## 4. Полное покрытие Nintendo Switch 2 (Tier 9) и всех 18 эмуляторов STORM
- Синхронизированы все **18 реальных TitleID Nintendo Switch 2 (`0400...`)** из `STORM SWITCH 20.15.0` (исправлены неверные ID *Donkey Kong Bananza* `040074A01BF12000` и *Mario Tennis Fever* `0400D4201C6EA000`, добавлены *Fast Fusion*, *StarFox*, *Hyrule Warriors: Age of Imprisonment*, *Super Mario Bros. Wonder S2*, *Kirby S2*, *Yoshi*, *Pokemon Pokopia*, *The Duskbloods*, трилогия *Xenoblade S2* и универсальный `0400...` catch-all).
- Добавлены персональные профили `executable` и `application_name_match` для всех 18 эмуляторов STORM: `STORM SWITCH`, `STORM 3DS`, `STORM DS`, `STORM WII U`, `STORM GCW`, `STORM SATURN`, `STORM N64`, `STORM DREAM`, `STORM 3DO`, `STORM JAGUAR`, `STORM NES`, `STORM SNES`, `STORM GBCA`, `STORM MEGA`, `STORM NEOGEO`, `STORM GRAFX`, `STORM ATARI`, `STORM SPECTRUM`, `STORM RETROARCH`.

## 5. Производительность и энергоэффективность на слабых и флагманских устройствах
- **Слабые/старые устройства (3-4 ГБ ОЗУ, Mali-G31/G52/G57, Adreno 610/619/710):**
  - `malisx2 0.8.1`: резерв ~3.5 ГБ адресного пространства для игр на Mali-G31, поддержка старых kbase 1.5-1.17, 2x быстрее readback (`3.4 -> 1.7 ms` на G52, `2.1 -> 0.8 ms` на G57), фикс ребутов Pixel и swapchain на Huawei G610 и Allwinner A523/A527.
  - `PanVK 27.0.0`: `-160 МБ` RAM за счет отложенного выделения `gpu_prerast`/`tess` арен, GPU-транскодинг BCn в ETC2/EAC/AFRC (`-50%` видеопамяти и полосы пропускания), `PANVK_CMD_POOL_AUTOTRIM=1`, Tiler Incremental Rendering против OOM.
  - `STORM_DRIVER_14.0.0_Lite.zip`: один компактный бинарник (~2.5 МБ) вместо 7 (~85 МБ экономии внутренней памяти на бюджетных смартфонах).
- **Флагманы (Snapdragon 8 Elite / Gen 5 SM8850 Adreno 840, Dimensity 9400+ Immortalis-G925, Mali-G1-Ultra, Exynos Xclipse 950):**
  - Нативный Turnip `27.0.0-R4` Vulkan `1.4.370` с `Adreno (TM) 840`, `VK_EXT_mesh_shader`, `VK_EXT_vertex_input_dynamic_state`, `VK_EXT_graphics_pipeline_library`, `VK_KHR_map_memory2`, `VK_EXT_map_memory_placed`, `VK_KHR_maintenance7/8/9`, `VK_KHR_unified_image_layouts`.
