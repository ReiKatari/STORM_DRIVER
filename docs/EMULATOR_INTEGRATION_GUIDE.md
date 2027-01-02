# Руководство по интеграции STORM DRIVER 14.1.0 во все 18 эмуляторов STORM

Этот документ фиксирует точные места в коде эмуляторов STORM, обнаруженные в ходе аудита `14.1.0`, для максимального раскрытия потенциала единого архива `STORM_DRIVER_14.1.0.zip` и снижения нагрева/ОЗУ на всех устройствах.

## 1. STORM SWITCH (`F:\STORM SWITCH\Build`)
1. `DriverRepositoryCatalog.kt`:
   - Обновить `CURRENT_STORM_DRIVER_VERSION = "14.1.0"`, `CURRENT_STORM_DRIVER_FILENAME = "STORM_DRIVER_14.1.0.zip"`.
   - Обновить `CURRENT_MALISX2_VERSION = "0.8.1"`, `CURRENT_MALISX2_TAG = "v0.8.1"`, `CURRENT_MALISX2_FILENAME = "malisx2-0.8.1-62af14b8d4.zip"`.
   - Добавить репозиторий `JimVulkan/radv-xclipse` (`v2.0.0`, `radv-xclipse-27.0.0-devel-27c7d7c.zip`, категория Xclipse RDNA).
2. `src/android/app/src/main/jni/native.cpp`:
   - В `is_driver_malisx2()` (L336): проверять только `effective_custom_driver_name` / `safe_custom_driver_dir` (или `libraryName` в `meta.json`), но не произвольный текст `description`, чтобы универсальный бандл никогда не отклонялся на Adreno.
   - В ветке `is_gen8` (L416): убрать `"810"` из `gen8_subs` (Snapdragon 7s Gen 3 использует A7xx ISA) и разрешить fallback на `vulkan.freedreno.so` / `libvulkan_freedreno.so`, если у стороннего драйвера нет отдельного `vulkan.adreno_gen8.so`.
   - В ветке non-KGSL (Mali / Xclipse, L471): при наличии в `safe_custom_driver_dir` файла `libvulkan_malisx2.so` (на Mali v7-v13, API >= 29, `/dev/mali0`) автоматически переключать `effective_custom_driver_name = "libvulkan_malisx2.so"` (с `unsetenv` для `PAN_MESA_DEBUG`/`MESA_NO_ERROR`); на Mali v6/v14 или при отсутствии `malisx2` выбирать `libvulkan_panfrost.so` (с `PANVK_CMD_POOL_AUTOTRIM=1`, `PANVK_COMPILE_HEAP_TRIM=1`, `PANVK_BC_RAW=lazy`); на Xclipse выбирать `vulkan.radeon.so`.
   - В `dlopen` fallback добавить поддержку `vk_icdGetInstanceProcAddr` + `vk_icdNegotiateLoaderICDInterfaceVersion >= 4`.
3. `GpuDriverHelper.kt` и `PerGameDrircGenerator.kt`:
   - В `isTurnipDriverActive()`: возвращать `false` на Mali/Xclipse, даже если выбран `STORM DRIVER`.
   - В `PerGameDrircGenerator.kt`: синхронизировать все 18 TitleID Switch 2 (`0400...`) и объединять (не перезаписывать!) `00-storm.conf` из архива драйвера.
   - Динамический бюджет кэша шейдеров: `MESA_SHADER_CACHE_MAX_SIZE=64M` на устройствах `<= 4 ГБ` RAM, `128M` на `6 ГБ`, `256M` на `8+ ГБ`.

## 2. Group A (13 эмуляторов: STORM WII U, GCW, NES, SNES, N64, DREAM, GBCA, GRAFX, MEGA, NEOGEO, 3DO, ATARI, JAGUAR, SPECTRUM) и Group B (STORM 3DS, STORM DS, STORM SATURN)
1. `VulkanDriverManager.kt` / `AdrenoVulkanDriverManager.kt` (`selectDriverFile`):
   - Перенести проверку `preferMaliPanvk` (выбор `libvulkan_malisx2.so` -> `libvulkan_panfrost.so`) и новую ветку `preferXclipse` (`vulkan.radeon.so`) **ВЫШЕ** блока `libraryName?.let { ... }` (наравне с `if (preferAdreno)`), чтобы единый `STORM_DRIVER_14.1.0.zip` автоматически выбирал Mali/Xclipse `.so` даже при `libraryName: "vulkan.freedreno.so"`.
2. `VulkanDriverRepository.kt` / `OnlineVulkanDriverRepository.kt`:
   - Обновить `LATEST_STORM_DRIVER_VERSION = "14.1.0"` и оффлайн-фолбэк `malisx2` с `v0.7.0` до `v0.8.1`.
   - Разрешить `repoId == "storm_driver"` на Arm Mali (фильтруя по `STORM_DRIVER_*_Mali*.zip` или единому `14.1.0`) и на Samsung Xclipse (`STORM_DRIVER_*_Xclipse.zip`).
   - В `isDriverCompatibleWithCurrentGpu()` не отклонять `STORM_DRIVER` на Adreno по словам из `description` и добавить проверку по `soFileName`.
3. `core/jni/storm_vulkan_renderer.cpp` и `VulkanDispatch.cpp`:
   - Выставлять `DRIRC_CONFIGDIR`, `MESA_DRIRC_DIR`, `MESA_SHADER_CACHE_MAX_SIZE` (64M/128M) из каталога распакованного драйвера перед `vkCreateInstance`, чтобы `00-storm.conf` реально применялся во всех 17 эмуляторах!
   - Разделить `malisx2`, `PanVK` и `RADV Xclipse`: для `malisx2` очищать `PAN_MESA_DEBUG`, `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER` и `MESA_NO_ERROR`; для `PanVK` выставлять `PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1`, `PANVK_CMD_POOL_AUTOTRIM=1`, `PANVK_COMPILE_HEAP_TRIM=1`, `PANVK_CMD_SLAB_CACHE=1`, `PANVK_KBASE_TILER_IR=1`, `PANVK_GS_PT_SKIP=1`, `PANVK_BC_MODE=lowmem`, `PANVK_BC_AFRC=1`, `PANVK_BC_RAW=lazy`, `PANVK_MEM_BUDGET=1`, `PANVK_MEM_BUDGET_HEADROOM_MB=256`; для `RADV Xclipse 2.0.0` отключать эмуляцию BCn на стороне эмулятора и опционально включать `RADV_XCLIPSE_ANTILAG=1`; для Samsung OneUI 8 Gen 2 (Adreno 740) при мерцании выставлять `FD_DEV_FEATURES=enable_tp_ubwc_flag_hint=1`.
   - В `storm_vulkan_renderer.cpp` добавить fallback на Tier-2 `adrenotools_open_libvulkan` для Mali, если Tier-1 Direct ICD вернул `nullptr`.
