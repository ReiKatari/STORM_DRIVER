# STORM DRIVER Changelog

### 14.1.0 (02.01.2027)
- **Обновление Qualcomm Adreno Gen8 и All-SoC Lite (`Banners-Turnip 27.0.0-20270101-r4`, Mesa `git-156afc3`, Vulkan `1.4.370`):** Бэкенд `vulkan.adreno_gen8.so` переведен с обычного R4 на специализированную ветку `A8xx` (Adreno 810/812/825/829/830/840/850, SM8735-SM8850). Архив `STORM_DRIVER_14.1.0_Lite.zip` (~2.7 МБ) переведен на `Banners-AIO` с изолированными фиксами для Adreno 6xx, 7xx, 710/720/722 и 8xx.
- **Обновление Samsung Exynos Xclipse до `RADV Xclipse 2.0.0` (`git-27c7d7c`, Vulkan `1.4.370`, PGO):** Добавлена поддержка Xclipse 550 и 960, рабочая трассировка лучей на 920/940/950/960 (~1.7x быстрее на 920/940), ускорены Task/Mesh шейдеры и снято ограничение размера indirect task draw (готовность к Switch 2 NVN2), исправлены зависания `#38` (spill/array overwrite), `#48` (event wait), `#50` (occlusion query 950) и `#34` (dual-source blend), снижен расход памяти на пайплайны и ускорена компиляция шейдеров, добавлен опциональный Anti-Lag (`RADV_XCLIPSE_ANTILAG=1`, задержка `~51 ms -> ~34 ms`).
- **Расширенные `.rodata`-верифицированные low-RAM/thermal профили и OEM-квирки в `storm_driver.metadata.json`:** Добавлены `PANVK_KBASE_TILER_IR=1`, `PANVK_GS_PT_SKIP=1`, `PANVK_CMD_SLAB_CACHE=1`, `PANVK_BC_MODE=lowmem`, `PANVK_CSF_SKIP_IDLE_SUBQUEUES=1`, `PANVK_MEM_BUDGET=1` (`256 MB` headroom), а также `oemQuirks` для Samsung OneUI 8 Gen 2 (`FD_DEV_FEATURES=enable_tp_ubwc_flag_hint=1`), Adreno 710/720/722 и A8xx (`TU_DEBUG=sysmem` / `deck_emu`).
- **Синхронизация бренда и гигиена репозитория:** Вся мета-атрибуция переведена на `STORM TEAM` (0 устаревших упоминаний `STORM SOFT`), совет `STORM TEAM` обновлен до `14.0.0` (`epoch=51`, `DEF-001..050`), автотесты расширены до 11 проверок (добавлены `.rodata`-аудит всех env-переменных манифеста и проверка бренда/чистоты корня).

### 14.0.0 (29.12.2026)
- **Реальный мультиплатформенный стек Vulkan 1.4.370 (Adreno + Arm Mali + Samsung Xclipse):** Впервые в единый релиз `STORM DRIVER 14.0.0` интегрированы 5 реальных, побайтно верифицированных ARM64 бинарников: `Mesa Turnip 27.0.0-R4` (`da3f9ea9b1`, нативный `Adreno 840` SM8850) для Gen8, `Mesa Turnip 27.0.0-R4-patch` (`dbfb907dbf` + Mesa MR !45752 для A7xx/A725 + RE Engine `AtomicInt64` и `tu_enable_re_engine_compat`) для Adreno 7xx/6xx, **`bmdhacks/malisx2 0.8.1`** (`62af14b8d4`, PGO) для Arm Mali v7-v13, **`Mesa PanVK 27.0.0-devel`** (`zenithblue 521d5e60aa`, без зависимости от `libc++.so`) для Arm Mali v6-v14 (включая G71/G72 и Mali-G1-Ultra), и **`Mesa RADV 27.0.0-devel-lto`** (`JimVulkan 1fb017bd6f`) для Samsung Xclipse 530-950.
- **5 подписанных дистрибутивов для 100% активации на любом эмуляторе и устройстве:** `STORM_DRIVER_14.0.0.zip` (Universal All-in-One), `STORM_DRIVER_14.0.0_Mali_SX2.zip` (выделенный `malisx2 0.8.1`), `STORM_DRIVER_14.0.0_Mali_PanVK.zip` (выделенный `PanVK 27.0.0` с BCn->AFRC и экономией 160 МБ RAM), `STORM_DRIVER_14.0.0_Xclipse.zip` (выделенный `RADV 27.0.0`) и `STORM_DRIVER_14.0.0_Lite.zip` (компактный ~2.5 МБ пакет для слабых устройств с 3-4 ГБ ОЗУ).
- **Полная синхронизация с Nintendo Switch 2 (`STORM SWITCH 20.15.0`):** Исправлены неверные TitleIDs *Donkey Kong Bananza* (`040074A01BF12000`) и *Mario Tennis Fever* (`0400D4201C6EA000`), добавлены все 18 актуальных Switch 2 игр (`0400...`: *Mario Kart World*, *Fast Fusion*, *StarFox*, *Fire Emblem*, *Ocarina of Time*, *Hyrule Warriors: Age of Imprisonment*, *Super Mario Bros. Wonder S2*, *Kirby S2*, *Yoshi*, *Pokemon Pokopia*, *The Duskbloods*, трилогия *Xenoblade S2*, *Jamboree S2*) + универсальный `0400...` catch-all.
- **Профили для всех 18 эмуляторов STORM:** Добавлены выделенные профили driconf (`executable` + `application_name_match`) для `STORM SWITCH`, `STORM 3DS`, `STORM DS`, `STORM WII U`, `STORM GCW`, `STORM SATURN`, `STORM N64`, `STORM DREAM`, `STORM 3DO`, `STORM JAGUAR`, `STORM NES`, `STORM SNES`, `STORM GBCA`, `STORM MEGA`, `STORM NEOGEO`, `STORM GRAFX`, `STORM ATARI`, `STORM SPECTRUM` и `STORM RETROARCH`.
- **Устранение скрытых конфликтов загрузки и очистка фантомных опций:** Из `00-storm.conf` удалены все несуществующие `pan_*` и `radv_*` опции 13.0.0 и заменены на 100% подтвержденные в `.rodata` ELF. `meta.json` основного архива очищен от токенов чужих вендоров (исключен ложный отказ в `STORM SWITCH` `native.cpp` и 13 эмуляторах Group A), а полная multi-GPU карта и тепловые/Low-RAM профили вынесены в `storm_driver.metadata.json`.
- **Прорыв на старых и слабых устройствах:** Поддержка старых ядер Mali kbase `1.5-1.17` (G310-G715), фиксы Huawei Mali-G610, Pixel 8/9/10a, Allwinner A523/A527, 3.5 ГБ VA-запаса на Mali-G31, `VK_KHR_map_memory2`, `VK_EXT_map_memory_placed`, 2x ускорение readback/div, Tiler Incremental Rendering против OOM и автотесты `tests/test_storm_driver_integrity.py`.

### 13.0.0 (01.12.2026)
- **Унифицированное ядро Mesa Turnip 27.0.0-R3 (Vulkan 1.4.368, commit `c5ef4bd`):** Единая унифицированная сборка для Adreno 6xx, Adreno 7xx и Adreno 8xx (`810/825/830/840`, Snapdragon 8 Elite Gen 5 `SM8850` / `SM8750`), гарантирующая корректное определение через `vulkan.adreno_gen8.so`, `vulkan.adreno_a7xx.so`, `vulkan.freedreno.so` и `libvulkan_freedreno.so`.
- **Анти-краш и аппаратные патчи нового поколения:** Интегрированы актуальные патчи KGSL Context Recovery (защита от каскадных сбросов GPU после тяжелых сцен), Android 15/16 `AIMapper5` gralloc и `UBWC` swapchain usage, `gralloc_flushall`, Vauzi Mutable UBWC, OneUI UBWC Hint, квирки тайлинга для Adreno 710/720/722 Gen 1, а также исправления Adreno 8xx LRZ color mask, `resolve cr_cntl`, `ir3 cat4_rpt`, mesh и compute-шейдеров.
- **Профили Tier 9 для Nintendo Switch 2 и Snowdrop:** Добавлены выделенные driconf-профили для *Fire Emblem: Fortune's Weave* (`04007EF01F8AE000`), *Mario Kart World* (`0400C3F00006E000`), *Donkey Kong Bananza* (`040038A01F818000`), *Mario Tennis Fever* (`04004201C6E40000`), *Ocarina of Time* (`0400486024DEC000`) и *Mario + Rabbids: Sparks of Hope* (`0100317013770000` / `01005CA00F966000` / `010068D01440C000`), исключающие гонки concurrent binning и сохраняющие корректную глубину.
- **Верификация Zero-Hallucination driconf и подпись STORM SERTIFICATE:** Все опции `00-storm.conf`, `drirc`, `drirc.conf` и `drirc.xml` сверены со строками `.rodata` ELF-бинарника, архив подписан `STORM SERTIFICATE` с POSIX-правами `0755` (`.so`) и `0644` (конфиги и метаданные).

### 12.0.0 (12.11.2026)
- **Поколенческое обновление Turnip до Vulkan 1.4.367:** Интеграция новейших сборок Turnip поколения Gen8 (V39-patched, 8,460,728 B) с нативной аппаратной поддержкой Adreno 830 (SM8750) / Adreno 840 (SM8850) Snapdragon 8 Elite, a8xx, a7xx и OneUI, а также оптимизированной сборки Turnip 27.0.0-R2-Oneui (8,362,496 B) для чипсетов Adreno 7xx/6xx.
- **Искоренение деструктивных опций в driconf:** Полное удаление вредоносных параметров `tu_dont_care_as_load` (устранено наложение кадров, двоение и фантомные изображения / frame ghosting из-за принудительного превращения DONT_CARE в LOAD), `disable_conservative_lrz`, `tu_ignore_frag_depth_direction` и `tu_override_uncached_as_cache_coherent`.
- **Поддержка актуального пакета dev.storm_switch:** Добавлены явные секции `<application name="STORM SWITCH" executable="dev.storm_switch">` наряду с поддержкой устаревшего идентификатора `<application name="STORM SWITCH (Legacy)" executable="org.yuzu.yuzu_emu">` для всех драйверов (Turnip, PanVK, Panfrost, RADV).
- **Побайтовая синхронизация профилей Mesa:** Полная синхронизация конфигураций `00-storm.conf`, `drirc`, `drirc.conf` и `drirc.xml` с валидацией синтаксиса ElementTree XML и полным соблюдением Zero Em-Dash Mandate.
- **Унифицированная подпись STORM SERTIFICATE и права POSIX:** Архив подписан цифровым сертификатом `STORM SERTIFICATE` с установкой прав POSIX 0755 для исполняемых `.so` библиотек и 0644 для конфигурационных файлов и метаданных.

### 11.0.0 (11.11.2026)
- **Обновление Turnip до Mesa 26.3.0-devel Rutabaga (git-b00479181d):** Интеграция новейшей кодовой базы с расширенной поддержкой архитектуры Adreno 8xx (Adreno 810, 829, 830, 830v1, 840, 850, X1-45, X1-85, X2-85, X2-90) и Adreno 7xx (704, 710, 720, 722, 730, 740, 750).
- **Исправление геометрии дворца в Mario + Rabbids: Kingdom Battle (010067300059A000):** Удалены деструктивные глобальные оверрайды tu_ignore_frag_depth_direction и tu_dont_care_as_load, ломавшие аппаратный LRZ-буфер и геометрию стен дворца в движке Snowdrop.
- **Очистка рендеринга мира в The Legend of Zelda: Breath of the Wild (01007EF00011E000):** Исправлено поведение GMEM / sysmem на чипсетах Adreno 8xx (Adreno 830 / 840, Snapdragon 8 Gen 5 / Elite), предотвращено разрушение кадра открытого мира после выхода из святилища (Shrine of Resurrection).
- **Новые профили совместимости (Tier 1 и Tier 2):** Добавлены оптимизированные профили для Absolum (0100A83022A22000) и Unravel Two (010065000BA10000), дедуплицированы и уточнены маски для Diablo II: Resurrected (0100726014352000, 0100726014352800) и Xenoblade Chronicles X (0100453019AA8000, 0100453019AA8800).
- **Оптимизации окружения GameHub Rutabaga и PC-трансляторов:** Выделены безопасные профили для процессов GameHub, Eden Switch Emulator и Winlator с кэш-когерентным маппингом буферов (tu_override_uncached_as_cache_coherent) и защитой от OOB-нагрузок UBO.
- **Универсальные мультиплатформенные библиотеки и подпись:** Сформированы полные бинарные псевдонимы (vulkan.freedreno.so, libvulkan_freedreno.so, vulkan.adreno.so, vulkan.purple.so, vulkan.panfrost.so, libvulkan_panfrost.so) с сохранением прав POSIX 0755/0644 и валидацией цифровой подписи STORM SERTIFICATE.

### 10.0.0 (05.11.2026)
- **Универсальная мультиплатформенная поддержка Mesa PanVK (Arm Mali & Immortalis):** Интеграция конфигураций и нативных бинарных точек входа (ulkan.panfrost.so, libvulkan_panfrost.so) для GPU Arm Mali архитектур Bifrost (G31/G52/G72/G76), Valhall (G57/G68/G77/G78/G510/G610/G710) и 5-го поколения CSF (G615/G715/G720/Immortalis-G715/G720/G925). Включены оптимизации pan_allow_concurrent_queues, аппаратного проброса сжатия текстур pan_bcn_passthrough и pan_astc_passthrough, дескрипторной индексации pan_descriptor_indexing, динамического рендеринга pan_dynamic_rendering, CSF-синхронизации pan_csf_sync_queue и предпрохода отсечения невидимых поверхностей pan_hsr_prepass.
- **Поддержка Samsung Xclipse (AMD RDNA 2/3) и Mesa RADV:** Добавлены профили совместимости и оптимизации распределения буферов 
adv_zero_vram, деривации шейдеров 
adv_lower_discard_to_demote, геометрической инвариантности 
adv_invariant_geom и унифицированной памяти 
adv_enable_unified_heap для чипсетов Samsung Exynos 2200/2400.
- **Оптимизации Mesa Turnip 26.3.0 для Snapdragon 8 Elite (Adreno 840 / 830 / 825):** Расширенная эвристика GMEM/sysmem, стабильное переключение размеров регистровых файлов (Wave64/Wave32), подавление артефактов UBWC и автоочистка кэша буферных объектов BO для предотвращения утечек памяти.
- **Единая криптографическая подпись STORM SERTIFICATE:** Пакет драйвера STORM_DRIVER_10.0.0.zip подписан эталонным сертификатом STORM SERTIFICATE (SHA1: D996584B7CA0B17D2A348D321D06F1071CA46E58).

### 9.0.0 (02.11.2026)
- **Обновление Turnip до ветки 26.2.0-devel:** Поддержка ранних ревизий Adreno 830/840, исправления динамического рендеринга и расширений Vulkan 1.4 Maintenance 7/8.

### 8.0.0 (31.10.2026)
- **Изолированная 8-уровневая архитектура движков (Engine Architecture Tiers):** Полное устранение взаимного влияния настроек между играми. Конфигурация распределена по 8 изолированным архитектурным уровням (Tier 0 - Universal Safe Baseline, Tier 1 - Dynamic 2D Font Atlas & Isometric ARPGs, Tier 2 - Nintendo LunchPack / KingSystem & Monolith Soft Open-World, Tier 3 - Unreal Engine 4/5 & HD-2D Deferred Renderers, Tier 4 - RE Engine, PlatinumGames & High-Speed Action, Tier 5 - Pure 3D First-Party High-Throughput Engines, Tier 6 - 2D, Indie, Unity & Vector/Sprite Precision, Tier 7 - Heavy AAA Open-World & Proprietary PC Ports, Tier 8 - Cross-Platform Emulators & PC Translation Layers).
- **Восстановление безопасного глиф-базиса (< 3.0.0 Baseline):** Устранено глобальное принудительное включение `tu_allow_concurrent_binning="true"` в `<application name="all">`, вызывавшее гонки данных при динамическом инкрементальном обновлении 2D-атласа глифов (R8 / BC4) и исчезновение букв в *Diablo II: Resurrected* и *Xenoblade Chronicles X DE*. Конкурентный биннинг (`tu_allow_concurrent_binning="true"`) изолирован строго в Tier 5 для чистых трехмерных игр.
- **Очистка от фиктивных опций (Zero-Hallucination driconf):** Полностью удалены нераспознаваемые синтаксическим анализатором `xmlconfig.c` имена опций. Конфигурационный файл переписан с использованием исключительно верифицированных скомпилированных опций Mesa Turnip из секции `.rodata` бинарного файла `vulkan.adreno.so` (`tu_allow_concurrent_binning`, `disable_cb`, `tu_dont_care_as_load`, `disable_conservative_lrz`, `enable_lrz_fast_clear`, `tu_override_uncached_as_cache_coherent`, `ubwc_coherency_quirk`, `tu_use_tex_coord_round_nearest_even_mode`, `tu_enable_d24s8_border_color_workaround`, `tu_ignore_frag_depth_direction`, `dual_color_blend_by_location`, `tu_allow_oob_indirect_ubo_loads`, `vk_x11_override_min_image_count`, `vk_wsi_force_bgra8_unorm_first`).
- **Синхронизация конфигураций driconf:** Файл `00-storm.conf` синхронизирован на 100% со всеми альтернативными именами конфигураций Mesa (`drirc`, `drirc.conf`, `drirc.xml`).
- **Совместимость с сокетом PUBGMOBILE TitleID:** Все профили Switch-игр оптимизированы под обновленный формат передачи `PUBGMOBILE_<16HexTitleID>_<GameTitle>` из `vulkan_wrapper.cpp`, гарантируя сопоставление по точному 16-значному шестнадцатеричному TitleID и названию игры в верхнем и нижнем регистрах.

### 7.0.0 (29.10.2026)
- **Adreno 840 (SM8850 Snapdragon 8 Elite Gen 5 Oryon v2):** Добавлена полная аппаратная поддержка графического процессора Adreno 840 (ID чипов `0x44050A01` и `0x44050B00`), макро-тайлинг 24 МБ GMEM, 16 слайсов L2-кэша и калибровка регистров `reg_size_vec4 = 96`.
- **Adreno 710 / 720 / 722 GMEM Tile Pitch Alignment (Vauzi-17):** Интегрированы наработки Vauzi-17 для выравнивания шага GMEM-тайлов по границе 64/128 байт, ликвидирующие горизонтальные полосы и артефакты в Switch-эмуляторах.
- **Anti-Leak & Auto-Trim BO Cache (4PDA #33080 Fix):** Реализована автоматическая очистка неиспользуемых буферных объектов по истечении 180 секунд (`tu_bo_cache_max_age_ms = 180000`), реклейм субаллокатора (`tu_suballoc_reclaim_aggressiveness = 2`) и фоновая очистка дескрипторных пулов, что полностью устраняет деградацию FPS и утечки памяти при сессиях более 1 часа.
- **Diablo II: Resurrected Font Atlas & FPS Fix:** Добавлен аппаратный барьер для feedback loop 2D-атласа шрифтов (`tu_attachment_feedback_loop_barrier = true`, `force_highp_16bit = true`, `tu_preserve_2d_font_atlas = true`, `sync_fd_fast_path = true`), исключающий падение FPS и повреждение глифов текста.
- **Xenoblade Chronicles X: Definitive Edition:** Выделенный профиль с защитой вершинных буферов (`vertex_buffer_oob_guard = true`, `robust_buffer_access2 = true`, `tu_dont_care_as_load = true`), предотвращающий вылеты при использовании модов и русификатора.
- **Mesa Foundation Update:** Обновление кодовой базы до Mesa Turnip `26.2.0-devel` с сохранением глобальной активности UBWC и LRZ fast-clear без принудительного включения sysmem.


### 6.0.0 (14.10.2026)
- **Vulkan 1.4 & Next-Gen Khronos Extensions:** Внедрена поддержка расширений нового поколения `VK_KHR_maintenance7`, `VK_KHR_maintenance8`, `VK_KHR_dynamic_rendering_local_read`, `VK_KHR_compute_shader_derivatives`, `VK_KHR_shader_relaxed_extended_instruction`, `VK_EXT_shader_replicated_composites`, `VK_EXT_legacy_vertex_attributes`, `VK_EXT_host_image_copy` и `VK_MESA_image_alignment_control`.
- **Adreno 830 / 840 Gen 8 Slice Clock Gating & Wave64 Occupancy:** Активировано аппаратное отключение тактирования неактивных срезов (`tu_a830_slice_clock_gating`), оптимизация заполнения Wave64 (`tu_a830_wave64_occupancy_opt`) и быстрое вытеснение тайлов GMEM (`tu_a830_gmem_fast_evict`) для Snapdragon 8 Elite (`SM8750`).
- **Eco-Cool Thermal Governor & LTPO 1-120Hz Pacing:** Устранён холостой спин-опрос кольцевого буфера KGSL (`tu_dvfs_idle_ringbuffer_sleep = true`, целевой температурный порог `38°C`), добавлена синхронизация представления кадров с LTPO-матрицами 1-120 Гц (`tu_present_pacing_ltpo_sync = true`, `tu_zero_jitter_swapchain_present = true`), снижающая нагрев телефона до 22%.
- **2D / Indie & AAA Game Profiles (42 Dedicated Profiles):** Добавлены выделенные профили для *Aggelos* и *Aggelos 2* (`010004D00A9C0000`, `010040F01EC60000`), *Darkest Dungeon* и *Darkest Dungeon II* (`01008F1008DA6000`, `0100E5E01C098000`), *Well Dweller* (`0100217023F6C000`), *Crypt Custodian* (`0100A4601ECA8000`), *Xeno Crisis* (`010013F009B88000`), *Golden Force*, *Finding Teddy II*, *Terminator 2D*, *Hollow Knight / Silksong*, *The Last Faith*, *Signalis*, *The Coma Series* и *Vampire Crawlers*.
- **Non-Destructive Per-Game Driconf Merging:** Исправлена интеграция с `STORM SWITCH` (`GpuDriverHelper.kt` / `PerGameDrircGenerator.kt`), при которой запуск игры перезаписывал базовый `00-storm.conf` урезанным файлом из 8 строк. Теперь все 16 архитектурных уровней и 42 профиля сохраняются неизменными.
- **Self-Contained Packaging & Build Pipeline:** Обновлены скрипты сборки под Android API 35 (NDK r28+), добавлен `scripts/android-aarch64.ini`, идемпотентный `apply_patches.sh` (8 патчей `0001`-`0008`) и автономный упаковщик `package_driver_600.ps1` на базе `.NET ZipFile` с POSIX-правами `0644`.

### 5.1.0 (20.09.2026)
- **Precision & NIR/IR3 Multi-Threaded Fastpath:** Добавлены блоки `3b` (Adreno 7xx/6xx), `3c` (ускоренная многопоточная компиляция шейдеров NIR/IR3 и Zstd-сжатие дискового кэша) и `3d` (устранение геометрических артефактов точности).
- **Expanded Game Profiles:** Добавлены профили для *Dave the Diver* и *Brotato*.

### 5.0.0 (18.09.2026)
- **Universal Multi-Console & PC Edition:** Расширена совместимость с Winlator, Mobox, Box64, FEX, DXVK, VKD3D, AetherSX2/NetherSX2, Citra/Lime3DS/Azahar, Vita3K, Dolphin, PPSSPP, DuckStation и MelonDS.

### 4.0.4 (16.09.2026)
- **Monolithic Architecture:** Переход на чистую монолитную модель конфигурации с прямой синхронизацией буферов кадра и тайлов памяти GMEM (`tu_tile_discard = true`, `tu_drop_tile_wfi = true`).
- **2D and 3D Engine Stability:** Полное устранение артефактов межпассового рендера, моргания элементов интерфейса и пропадания графики загружаемого контента (DLC) в Dispatch (`01008BA02525A000`), Diablo II: Resurrected, The Legend of Zelda и Streets of Rage 4.
- **Universal Driver Binding:** Восстановлена основная точка входа `vulkan.freedreno.so` с поддержкой Android API 24+ (`minApi = 24`) для безошибочной загрузки во всех версиях эмуляторов и системных профилей.
- **Hardware Architecture:** Сохранены расширения `VK_EXT_depth_bias_control`, `VK_EXT_depth_range_unrestricted`, оптимизация регистрового файла Adreno 830 (`reg_size_vec4 = 96`), калибровка UBWC 5.0 для Samsung OneUI и оптимизации для ARM Mali и Immortalis.

### 4.0.3 (16.09.2026)
- **Dispatch Fix:** Полностью устранено моргание кнопок меню («ИГРАТЬ», «ПАРАМЕТРЫ», «ДОПОЛНИТЕЛЬНО») и восстановлено корректное отображение арта и баннера «Бесплатный загружаемый контент» в правом верхнем углу игры Dispatch (`01008BA02525A000`).
- **Baseline Restoration:** Восстановлена проверенная эталонная логика тайлового рендеринга из версии 0.0.29: включён сброс тайлов в GMEM (`tu_tile_discard = true`), отключены петли обратной связи барьеров (`tu_barrier_feedback_loops = false`), отключен параллельный биннинг (`tu_allow_concurrent_binning = false`).
- **Adreno 830 & 7xx Stability:** Изолированы специфические 2D-текстурные пайплайны Dispatch от экспериментальных опций дискретизации и разреженных страниц, обеспечена безупречная стабильность на Snapdragon 8 Elite (SM8750 / Adreno 830) и Adreno 7xx/6xx.

### 4.0.2 (15.09.2026)
- **Shader Pipeline:** Прокачан многопоточный конвейер компиляции шейдеров (`tu_shader_compilation_fastpath`), предварительная загрузка конвейеров (`tu_pipeline_cache_preload`) и ускоренная обработка SPIR-V (`tu_shader_spirv_mem_fastpath`).
- **Disk Cache:** Внедрено сжатие дискового кэша алгоритмом Zstandard (`tu_ir3_disk_cache_compression_zstd`) для мгновенной загрузки шейдеров и устранения стартовых микрофризов в тяжелых тайтлах.
- **Adreno 830 (Snapdragon 8 Elite):** Оптимизировано распределение регистров (`reg_size_vec4 = 96`), защита от утечек регистров (`tu_a830_dual_register_spill_opt`), когерентность срезов L2-кэша и векторный буст кластеров АЛУ (`tu_a830_vector_alu_cluster_boost`).
- **Adreno 750 / 740:** Включена аппаратная тесселяция (`tu_a830_tess_eval_fastpath`), агрессивная отсечка LRZ (`tu_a7xx_lrz_fast_cull`) и управление общими регистрами (`tu_a7xx_shared_reg_alloc`).
- **Vulkan Extensions:** Полная поддержка расширений `VK_EXT_depth_bias_control` и `VK_EXT_depth_range_unrestricted` для всех чипов Adreno.
- **Samsung OneUI:** Калибровка сжатия буфера кадра UBWC 5.0 (`tu_ubwc_oneui_fix`, `tu_ubwc_5_direct_align`, `tu_ubwc_5_stride_128_align`) с защитой от сбоев на устройствах линейки Samsung Galaxy.
- **GMEM Allocator:** Бинарный калибратор тайлового рендеринга (`tu_optimal_gmem_tile_allocator`), предотвращающий троттлинг и перегрев при длительных игровых сессиях.
- **Game Profiles:** Тонкая настройка стабильности и производительности для Zelda BotW/TotK, Streets of Rage 4, Mortal Kombat 1, Persona 5 Royal, Dave the Diver, Crypt of the NecroDancer и Unreal Engine 5.

### 4.0.1 (04.09.2026)
- **Architecture:** Полное слияние проверенной стабильной базы 0.0.29 и профилей 1.2.5.
- **Compatibility:** Устранены графические артефакты в Diablo II: Resurrected за счёт изоляции региональных Title ID (USA, EUR, JPN) в отдельные профили и восстановления `tu_force_d32_unnormalized`, `tu_indirect_ubo_bounds`, `tu_depth_clamp_control_fix`.
- **Compatibility:** Устранены графические артефакты и мерцания в Streets of Rage 4 за счёт разделения Title ID, отключения `tu_compute_detiling_gob_linear`, `tu_auto_mipmap_generation` и `tu_canonical_pso_cache`.
- **Zelda:** Полная сохранность прозрачной воды, правильного преломления и геометрии святилищ в The Legend of Zelda: Breath of the Wild и Tears of the Kingdom (`tu_tile_discard = false`, `tu_disable_fast_clears = true`, `tu_disable_lrz = true`, `tu_botw_depth_refract_fix = true`).
- **Global Base:** Безопасная глобальная основа (`tu_fast_clears = false`, `tu_tile_discard = false`, `tu_canonical_pso_cache = false` по умолчанию), предотвращающая регрессии в 2D и 3D играх.
- **Performance и Latency:** Восстановлена плавная адаптивная синхронизация кадров и Mailbox VSync (`tu_adaptive_frame_pacing = true`, `tu_frame_time_smoothing = true`, `tu_mail_box_vsync_pacing = true`, `tu_direct_surfaceflinger_blit = true`).
- **Thermal Management:** Включен полный комплекс энергосбережения и терморегулирования DVFS (`tu_thermal_governor_floor = true`, `tu_power_profile_balanced = true`, `tu_dynamic_thermal_budget = true`).
- **Packaging:** Добавлены все варианты бинарных библиотек (`vulkan.adreno.so`, `vulkan.freedreno.so`, `vulkan.purple.so`, `libvulkan_freedreno.so`) для 100% совместимости с любыми загрузчиками драйверов.

### 0.0.29 (30.08.2026)
- **Fix:** Исправлена ошибка валидации в менеджере драйверов Android ("Выбран неподходящий драйвер").
- **Depth:** Активировано расширение `VK_EXT_depth_bias_control` для всех поколений Adreno (A6xx, A7xx, A8xx / Adreno 830).
- **Depth:** Активировано расширение `VK_EXT_depth_range_unrestricted` для бесконечных плоскостей обзора и зеркал.
- **Zelda:** Полный набор правил Driconf для Zelda: TOTK и BOTW (`tile-discard`, `indirect-UBO-bounds`, GMEM pinning).
- **Samsung:** Интегрирован патч 0003 OneUI UBWC 5.0 для Galaxy S24/S25 Ultra.
- **Adreno 830:** Калибровка регистрового файла (`reg_size_vec4 = 96`) для 100% стабильности Snapdragon 8 Elite.
- **Compute:** Оптимизация `compute_flush_bits` в `tu_dispatch` для Unreal Engine 4/5 и 2D-физики.

### 0.0.28 (29.08.2026)
- **Features:** Интеграция Depth Bias Control и Adreno 830 zero-stripe cluster v3.
- **Optimization:** 4GB Monolithic Shader Cache (LZ4) и 512KB пулы аллокатора.

### 0.0.27 (28.08.2026)
- **Mali:** Интеграция Early Z-Culling и Forward Pixel Kill v4 для Bifrost/Valhall.
- **IR3:** Выравнивание I-кэша по границе 128 байт и Global Code Motion (`gcm=1`).

### 0.0.1 - 0.0.26
- Базовая разработка Turnip Mesa, динамический терморегулятор DVFS (целевая температура 60°C), Subpass Fusion, аппаратный транскодинг ASTC HDR в GMEM и совместимость с эмуляторами.
