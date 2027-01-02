# Руководство по установке STORM DRIVER 14.1.0

## Выбор правильного дистрибутива

| Устройство / GPU | Рекомендуемый файл | Min Android |
| :--- | :--- | :--- |
| **Qualcomm Adreno 8xx / 7xx / 6xx** (флагманы и универсальный бандл) | `STORM_DRIVER_14.1.0.zip` | Android 7.0+ (API 24) / Gen8 API 28+ |
| **Бюджетные / старые Adreno 6xx / 710 / 720 / 722 (3-4 ГБ ОЗУ, AIO)** | `STORM_DRIVER_14.1.0_Lite.zip` | Android 7.0+ (API 24) |
| **Arm Mali v7-v13 (G31..G925: MediaTek, Pixel, Huawei, Allwinner, RG476H/477V)** | `STORM_DRIVER_14.1.0_Mali_SX2.zip` | Android 10+ (API 29) |
| **Arm Mali v6 (G71/G72), v14 (Mali-G1-Ultra) или режим экономии VRAM (BCn->AFRC)** | `STORM_DRIVER_14.1.0_Mali_PanVK.zip` | Android 10+ (API 29) |
| **Samsung Exynos Xclipse 530 / 540 / 550 / 920 / 940 / 950 / 960** | `STORM_DRIVER_14.1.0_Xclipse.zip` | Android 14+ (API 34) |

## Установка в STORM SWITCH и всех 17 эмуляторах STORM
1. Скачайте нужный `.zip` архив из таблицы выше (распаковывать архив **не нужно**).
2. Откройте эмулятор -> **Настройки** -> **Менеджер драйверов GPU / Vulkan**.
3. Нажмите **Установить из файла** и выберите скачанный `.zip`.
4. Активируйте установленный драйвер и перезапустите игру (при первом запуске кэш шейдеров пересоберется один раз).

## Установка в ARMSX2 / Dolphin / PPSSPP / Vita3K / Eden / Winlator
1. В менеджере пользовательских драйверов GPU выберите соответствующий `.zip` (`STORM_DRIVER_14.1.0.zip` или `Lite` для Adreno, `STORM_DRIVER_14.1.0_Mali_SX2.zip` или `STORM_DRIVER_14.1.0_Mali_PanVK.zip` для Arm Mali, `STORM_DRIVER_14.1.0_Xclipse.zip` для Samsung Xclipse).
2. Для Samsung Xclipse отключите встроенную в эмулятор/Winlator BCn-эмуляцию (`RADV Xclipse 2.0.0` декодирует BC-текстуры на GPU). Для снижения задержки ввода (~51 ms -> ~34 ms) задайте `RADV_XCLIPSE_ANTILAG=1`.
3. Для Samsung OneUI 7/8 (Adreno 740 / Snapdragon 8 Gen 2) при мерцании интерфейса задайте `FD_DEV_FEATURES=enable_tp_ubwc_flag_hint=1` без замены бинарника.
4. Для Winlator / Mobox / Box64 при использовании PanVK на устройствах с 3-6 ГБ ОЗУ рекомендуется указать `PANVK_CMD_POOL_AUTOTRIM=1`, `PANVK_COMPILE_HEAP_TRIM=1`, `PANVK_CMD_SLAB_CACHE=1`, `PANVK_KBASE_TILER_IR=1`, `PANVK_GS_PT_SKIP=1`, `PANVK_BC_MODE=lowmem`, `PANVK_BC_AFRC=1`, `PANVK_BC_RAW=lazy`, `PANVK_MEM_BUDGET=1`, `PANVK_MEM_BUDGET_HEADROOM_MB=256`, `MESA_SHADER_CACHE_MAX_SIZE=64M`.
