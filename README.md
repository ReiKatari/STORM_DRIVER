<p align="center">
  <img src="assets/icon.png" alt="STORM DRIVER" width="128" height="128"/>
</p>

<h1 align="center">STORM DRIVER</h1>

<p align="center">
  <img src="https://img.shields.io/badge/Graphics_API-Vulkan_1.4.370-8b5cf6?style=for-the-badge" alt="Graphics API Vulkan 1.3 / 1.4"/>
  <img src="https://img.shields.io/badge/Codebase-Turnip_%7C_malisx2_%7C_PanVK_%7C_RADV-06b6d4?style=for-the-badge&logo=c&logoColor=white" alt="Codebase Mesa Turnip & PanVK"/>
  <img src="https://img.shields.io/badge/GPU-Adreno_%7C_Mali_%7C_Xclipse-10b981?style=for-the-badge" alt="GPU Adreno 6xx-8xx & Mali"/>
  <img src="https://img.shields.io/badge/Platform-Android_%26_Linux-3b82f6?style=for-the-badge&logo=android&logoColor=white" alt="Platform Android & Linux"/>
  <img src="https://img.shields.io/badge/Build_Stack-C%2B%2B20_%2F_Meson_%2F_NDK-6366f1?style=for-the-badge&logo=cplusplus&logoColor=white" alt="Build Stack C++20 / Meson / NDK"/>
  <img src="https://img.shields.io/badge/Automation-PowerShell_%2F_Bash_%2F_Python-f59e0b?style=for-the-badge&logo=gnubash&logoColor=white" alt="Automation PowerShell / Bash / Python"/>
</p>

## Описание

**STORM DRIVER** - специализированный кастомный графический драйвер Vulkan нового поколения, созданный на базе открытого кода Mesa Turnip и PanVK для мобильных графических ускорителей Qualcomm Adreno 6xx, 7xx, 8xx (включая Snapdragon 8 Elite Gen 5 SM8850 с Adreno 840 и Snapdragon 8 Elite SM8750 с Adreno 830) и ARM Mali / Immortalis (Bifrost, Valhall). Драйвер нацелен на достижение максимальной частоты кадров, стабильного времени кадра без троттлинга и перегрева, предотвращение утечек видеопамяти в длительных игровых сессиях и устранение графических артефактов в играх и эмуляторах под Android и Linux.

### Таблица совместимости GPU и платформ

| Архитектура | Процессоры / Платформы | Графический ускоритель |
| :--- | :--- | :--- |
| **Adreno 8xx** | Snapdragon 8 Elite Gen 5 (SM8850), Snapdragon 8 Elite (SM8750) | Adreno 850, 840, 830, 825, 812, 810 |
| **Adreno 7xx** | Snapdragon 8 Gen 3, 8 Gen 2, 8+ Gen 1, 8 Gen 1, 7+ Gen 2, 7s Gen 2, 7 Gen 3, 7+ Gen 3 | Adreno 750, 740, 730, 725, 722, 720, 710 |
| **Adreno 6xx** | Snapdragon 888, 870, 865, 855, 845, 778G, 765G, 720G | Adreno 660, 650, 640, 630, 642L, 620, 619, 618, 610 |
| **ARM Mali (v7-v13 SX2 & v6-v14 PanVK)** | MediaTek Dimensity / Helio, Google Tensor (Pixel 6-10a), Huawei Kirin, Allwinner A523/A527 | Mali-G31, G51, G52, G71, G72, G76, G57, G68, G77, G78, G310, G510, G610, G710, G615, G715, G620, G720, G625, G725, Immortalis-G925, Mali-G1-Ultra |
| **Samsung Xclipse (RDNA)** | Samsung Exynos 1480, 1580, 1680, 2200, 2400, 2500, 2600 | Xclipse 530, 540, 550, 920, 940, 950, 960 |

### Дистрибутивы релиза 14.1.0 (`STORM SERTIFICATE`, POSIX `0755`/`0644`)

| Архив | Назначение | Целевые GPU | Min API |
| :--- | :--- | :--- | :--- |
| `STORM_DRIVER_14.1.0.zip` | **Universal Multi-Platform All-in-One** | Adreno 6xx/7xx/8xx (`Banners-Turnip A8xx` + `Turnip R4-patch`) + встроенные `malisx2 0.8.1`, `PanVK 27.0.0`, `RADV Xclipse 2.0.0` | API 24 (Gen8: 28+) |
| `STORM_DRIVER_14.1.0_Lite.zip` | **Compact All-SoC Adreno AIO (~2.7 МБ)** | Все Adreno 6xx / 7xx / 710 / 720 / 722 / 8xx (`Banners-AIO`, изоляция регистров, 3-4 ГБ ОЗУ) | API 24 |
| `STORM_DRIVER_14.1.0_Mali_SX2.zip` | **Dedicated Arm Mali SX2 (`malisx2 0.8.1`)** | Arm Mali v7-v13 (`G31..G925`, kbase 1.5-1.17, Huawei G610, Pixel 8/9/10a, Allwinner) | API 29 |
| `STORM_DRIVER_14.1.0_Mali_PanVK.zip` | **Dedicated Arm Mali PanVK (`Mesa 27.0.0`)** | Arm Mali v6 (`G71/G72`), v7-v13, v14 (`Mali-G1-Ultra`), Low-VRAM (BCn->AFRC, `-160 МБ RAM`) | API 29 |
| `STORM_DRIVER_14.1.0_Xclipse.zip` | **Dedicated Samsung Xclipse (`RADV 2.0.0`)** | Samsung Exynos Xclipse 530 / 540 / 550 / 920 / 940 / 950 / 960 (RT, Task/Mesh, Anti-Lag) | API 34 |

## Происхождение и форки

Проект **STORM DRIVER** создан как специализированная доработка открытых драйверов Mesa Turnip и PanVK для устранения узких мест мобильной графики в современных играх и эмуляторах: перегрева и троттлинга, утечек памяти при длительных сессиях, артефактов GMEM-тайлинга и сбоев конвейера на чипах Snapdragon и ARM Mali.

## Описание технологического стека

- **Системные языки и компиляция**: C, C++20, Android NDK, Meson, Ninja, CMake.
- **Графический API и вывод**: Vulkan 1.3 / 1.4 API Specifications, WSI, Android SurfaceFlinger LTPO 1-120Hz, KGSL.
- **Архитектуры GPU**: Qualcomm Adreno (A6xx, A7xx, A830 / A840) и ARM Mali (Bifrost, Valhall, Immortalis).
- **Компилятор шейдеров и кэш**: IR3 Shader Compiler с глобальным планированием инструкций и ZSTD-сжатием дискового кэша.
- **Скрипты сборки и упаковки**: PowerShell-скрипты автоматизации (`package_driver_*.ps1`), Bash-скрипты патчинга и сборки (`.sh`), Python-утилита упаковки (`.py`).

## Ключевые возможности

- **Релиз 14.1.0 (Vulkan 1.4.370, 6 реальных ARM64 бэкендов):** обновлены `Banners-Turnip 27.0.0-20270101-r4-A8xx` (Gen8 / Adreno 810-850, `git-156afc3`), `Banners-AIO` (Lite 2.7 МБ для всех Adreno включая 710/720/722) и `JimVulkan RADV Xclipse 2.0.0` (`git-27c7d7c`, PGO, RT на 920/940/950/960, Task/Mesh, фикс зависаний `#38/#48/#50/#34`, Anti-Lag `51->34 ms`), сохранены `Turnip 27.0.0-R4-patch` (MR !45752 + RE Engine `AtomicInt64`), `bmdhacks/malisx2 0.8.1` PGO и `Mesa PanVK 27.0.0-devel` с расширенными `.rodata`-верифицированными low-RAM/Tiler-IR/GS-skip профилями и OEM-квирками.

- **Поддержка Adreno 840 (SM8850) и Adreno 830 (SM8750)**: аппаратная калибровка регистров `reg_size_vec4 = 96`, макро-тайлинг 24 МБ GMEM, поддержка 16 слайсов L2-кэша и Wave64 Occupancy для Snapdragon 8 Elite и Snapdragon 8 Elite Gen 5.
- **Исправление Vauzi-17 для Adreno 710/720/722**: строгое выравнивание шага GMEM-тайлов (64/128-byte stride alignment), полностью устраняющее полосы, градиентный шум и расслоение текстур.
- **Защита от утечек памяти в длительных сессиях (4PDA #33080 Fix)**: тайм-аут LRU-кэша буферных объектов (`tu_bo_cache_max_age_ms = 180000`), реклейм субаллокатора и фоновая очистка пулов дескрипторов каждые 180 секунд без микрофризов.
- **Изолированная 8-уровневая архитектура движков (Engine Architecture Tiers 0-8)**: раздельная настройка параметров конвейера, тайлинга и барьеров для разных движков без взаимного влияния между играми.
- **Аппаратная защита 2D-атласа шрифтов**: устранение гонки данных concurrent binning, падений FPS и искажения глифов/спрайтов в Diablo II: Resurrected и Xenoblade Chronicles X.
- **Защита вершинных буферов в Xenoblade Chronicles X: Definitive Edition**: механизмы `vertex_buffer_oob_guard` и `robust_buffer_access2` предотвращают вылеты при запуске модов и фанатских переводов.
- **Спецификации Vulkan 1.3 и Vulkan 1.4**: поддержка современных расширений Khronos, включая динамический локальный рендеринг и прямое копирование изображений со стороны хоста.
- **Samsung OneUI UBWC 5.0 Framebuffer Lossless Guard**: защита от визуальных артефактов на внешних swapchain-буферах смартфонов и планшетов Galaxy.
- **Eco-Cool DVFS и LTPO 1-120Hz Frame Pacing**: микро-сон кольцевого буфера KGSL в паузах между кадрами для снижения нагрева и экономии заряда батареи.
- **Оптимизации для ARM Mali и игровые профили**: аппаратное отсечение геометрии Early Z-Cull и Forward Pixel Kill для Dimensity/Exynos, а также готовые профили для Zelda: Tears of the Kingdom, Breath of the Wild, Metroid Prime Remastered, Xenoblade Chronicles, Red Dead Redemption и Bayonetta 3.

## Поддерживаемые платформы и форматы

- **Qualcomm Adreno 8xx**: Snapdragon 8 Elite Gen 5 (SM8850 / Adreno 840), Snapdragon 8 Elite (SM8750 / Adreno 830).
- **Qualcomm Adreno 7xx**: Snapdragon 8 Gen 3, 8 Gen 2, 8+ Gen 1, 8 Gen 1, 7+ Gen 2, 7s Gen 2, 7 Gen 3, 7+ Gen 3 (Adreno 750, 740, 730, 725, 722, 720, 710).
- **Qualcomm Adreno 6xx**: Snapdragon 888, 870, 865, 855, 845, 778G, 765G, 720G (Adreno 660, 650, 640, 630, 642L, 620, 619, 618, 610).
- **ARM Mali и Immortalis**: MediaTek Dimensity, Helio, Samsung Exynos, Google Tensor (Bifrost, Valhall, Mali-G710, G78, G77, G76, G72, G57, G52, Immortalis).
- **Целевые ОС и окружение сборки**: Android (API 35+), Linux (Ubuntu / Debian) и Windows с подсистемой WSL2 для кросс-компиляции и упаковки.

## Установка и запуск

- **Установка готового пакета драйвера**: загрузите подходящий архив релиза (`STORM_DRIVER_14.1.0.zip`, `STORM_DRIVER_14.1.0_Lite.zip`, `STORM_DRIVER_14.1.0_Mali_SX2.zip`, `STORM_DRIVER_14.1.0_Mali_PanVK.zip` или `STORM_DRIVER_14.1.0_Xclipse.zip`) из раздела релизов и откройте поддерживаемый эмулятор (все 18 эмуляторов STORM, ARMSX2, Dolphin, PPSSPP, Vita3K, Eden, Winlator).
- **Активация в менеджере GPU**: перейдите в Настройки -> Менеджер драйверов GPU, нажмите Установить, укажите файл `STORM_DRIVER.zip` и выберите **STORM DRIVER** активным драйвером.
- **Подготовка среды сборки из исходников**: используйте Linux (Ubuntu / Debian) или Windows с подсистемой WSL2, установив Android NDK, Python, Meson, Ninja и CMake.
- **Применение патчей и компиляция**: выполните `./scripts/apply_patches.sh /path/to/mesa-src` и соберите драйвер через `./scripts/build-storm-driver.sh --ndk /path/to/android-ndk`.
- **Упаковка дистрибутива**: сформируйте установочный пакет командой `python3 scripts/package_driver.py --out build/STORM_DRIVER.zip` или с помощью PowerShell-скриптов упаковки `package_driver_*.ps1`.

## Благодарности

- **Базовые проекты и драйверы**: Mesa 3D (Banners-Turnip 27.0.0-20270101-r4 A8xx/AIO, Turnip 27.0.0-R4-patch, PanVK 27.0.0, RADV Xclipse 2.0.0), `The412Banner/Banners-Turnip`, `bmdhacks/malisx2` (0.8.1), `zenithblue-oss/panvk-kbase-android`, `JimVulkan/radv-xclipse`, `StevenMXZ/Adreno-Tools-Drivers`, Khronos Vulkan 1.4.370 API Specifications.
- **Наработки и исправления сообщества**: интеграция патчей Vauzi-17 для Adreno 710/720/722 и исправления утечек видеопамяти 4PDA #33080.
- **Инструменты сборки и рантайма**: Android NDK, Meson, Ninja, CMake, Python, PowerShell, Bash, ZSTD, Android SurfaceFlinger и KGSL.
- **Дизайн-система и экосистема**: единая стандартизация и автоматизация упаковки в рамках экосистемы STORM.

## Локализация и описание на 16 языках

<details>
<summary><strong>Deutsch</strong></summary>

<div>

**Hochleistungsfähiger Vulkan-Treiber auf Basis von Mesa Turnip und PanVK für Adreno und ARM Mali GPUs.**

- Volle Unterstützung für Qualcomm Adreno 6xx-8xx (inklusive Adreno 840 und 830) sowie ARM Mali / Immortalis.
- Automatischer Schutz vor VRAM-Lecks durch LRU-Cache-Bereinigung alle 180 Sekunden ohne Mikroruckler.
- Isolierte 8-Stufen-Engine-Profile, Vauzi-17 GMEM-Stride-Ausrichtung sowie Schutz für Font-Atlanten und Vertex-Puffer.
- Vulkan 1.3 / 1.4 Support, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS und LTPO 1-120Hz Frame Pacing.

Laden Sie `STORM_DRIVER.zip` herunter und wählen Sie das Paket im GPU-Treiber-Manager Ihrer App oder Ihres Emulators aus.

</div>

</details>

<details>
<summary><strong>English</strong></summary>

<div>

**High-performance custom Vulkan driver built on Mesa Turnip and PanVK for Qualcomm Adreno and ARM Mali GPUs.**

- Full hardware support for Qualcomm Adreno 6xx-8xx (including Adreno 840 and Adreno 830) and ARM Mali / Immortalis GPUs.
- Automatic long-session memory leak protection with 180-second LRU buffer cache reclamation and zero frame stutters.
- Isolated 8-tier Engine Architecture profiles, Vauzi-17 GMEM stride alignment, font atlas locking, and vertex OOB guards.
- Vulkan 1.3 / 1.4 specification compliance, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS, and LTPO 1-120Hz pacing.

Download `STORM_DRIVER.zip` and install it via the GPU Driver Manager in your supported app or emulator settings.

</div>

</details>

<details>
<summary><strong>Español</strong></summary>

<div>

**Controlador gráfico Vulkan personalizado basado en Mesa Turnip y PanVK para GPU Adreno y ARM Mali.**

- Soporte completo para Qualcomm Adreno 6xx-8xx (incluidos Adreno 840 y Adreno 830) y GPU ARM Mali / Immortalis.
- Protección automática contra fugas de memoria con limpieza de caché LRU cada 180 segundos sin tirones.
- Arquitectura aislada de 8 niveles por motor, alineación GMEM Vauzi-17 y protección de atlas de fuentes y vértices.
- Compatibilidad con Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS y LTPO 1-120Hz.

Descargue `STORM_DRIVER.zip` e instálelo desde el Gestor de controladores GPU en su aplicación o emulador compatible.

</div>

</details>

<details>
<summary><strong>Français</strong></summary>

<div>

**Pilote graphique Vulkan personnalisé haute performance basé sur Mesa Turnip et PanVK pour Adreno et ARM Mali.**

- Prise en charge des GPU Qualcomm Adreno 6xx-8xx (dont Adreno 840 et 830) ainsi que ARM Mali / Immortalis.
- Protection automatique contre les fuites mémoire avec purge du cache LRU toutes les 180 secondes sans saccades.
- Architecture moteur isolée sur 8 niveaux, alignement GMEM Vauzi-17 et protection des atlas de polices et tampons de sommets.
- Conformité Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS et LTPO 1-120Hz.

Téléchargez `STORM_DRIVER.zip` puis installez-le via le gestionnaire de pilotes GPU de votre application ou émulateur.

</div>

</details>

<details>
<summary><strong>Italiano</strong></summary>

<div>

**Driver grafico Vulkan personalizzato ad alte prestazioni basato su Mesa Turnip e PanVK per GPU Adreno e ARM Mali.**

- Supporto completo per GPU Qualcomm Adreno 6xx-8xx (inclusi Adreno 840 e 830) e ARM Mali / Immortalis.
- Protezione automatica dalle perdite di memoria con pulizia della cache LRU ogni 180 secondi senza micro-scatti.
- Architettura isolata a 8 livelli per engine, allineamento GMEM Vauzi-17 e protezione per atlanti dei font e vertex buffer.
- Supporto Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS e frame pacing LTPO 1-120Hz.

Scarica `STORM_DRIVER.zip` e installalo tramite il Gestore driver GPU nelle impostazioni della tua app o emulatore.

</div>

</details>

<details>
<summary><strong>Português (Brasil)</strong></summary>

<div>

**Driver gráfico Vulkan personalizado de alto desempenho baseado em Mesa Turnip e PanVK para GPUs Adreno e ARM Mali.**

- Suporte completo para GPUs Qualcomm Adreno 6xx-8xx (incluindo Adreno 840 e 830) e ARM Mali / Immortalis.
- Proteção automática contra vazamento de memória com limpeza de cache LRU a cada 180 segundos sem travamentos.
- Arquitetura isolada em 8 níveis por engine, alinhamento GMEM Vauzi-17 e proteção de atlas de fontes e vértices.
- Suporte a Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS e frame pacing LTPO 1-120Hz.

Baixe o arquivo `STORM_DRIVER.zip` e instale-o pelo Gerenciador de Drivers de GPU do seu aplicativo ou emulador.

</div>

</details>

<details>
<summary><strong>Tiếng Việt</strong></summary>

<div>

**Trình điều khiển đồ họa Vulkan tùy chỉnh hiệu năng cao dựa trên Mesa Turnip và PanVK cho GPU Adreno và ARM Mali.**

- Hỗ trợ đầy đủ GPU Qualcomm Adreno 6xx-8xx (gồm Adreno 840 và Adreno 830) cùng ARM Mali / Immortalis.
- Tự động chống rò rỉ bộ nhớ khi chơi lâu bằng cơ chế dọn bộ đệm LRU mỗi 180 giây không gây giật khung hình.
- Kiến trúc 8 tầng tách biệt theo engine, căn chỉnh GMEM Vauzi-17 và bảo vệ font atlas lẫn vertex buffer.
- Tương thích Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS và LTPO 1-120Hz.

Tải xuống `STORM_DRIVER.zip` và cài đặt qua trình quản lý driver GPU trong cài đặt ứng dụng hoặc trình giả lập.

</div>

</details>

<details>
<summary><strong>Беларуская</strong></summary>

<div>

**Кастомны высокапрадукцыйны графічны драйвер Vulkan на базе Mesa Turnip і PanVK для Adreno і ARM Mali.**

- Падтрымка Qualcomm Adreno 6xx, 7xx, 8xx (уключаючы Adreno 840 і Adreno 830) і ARM Mali / Immortalis.
- Аўтаматычная абарона ад уцечак відэапамяці праз ачыстку LRU-кэша кожныя 180 секунд без прасадак FPS.
- Ізаляваныя 8-узроўневыя профілі рухавікоў, выраўноўванне GMEM і абарона шрыфтавых атласаў і буфераў вяршынь.
- Падтрымка Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS і LTPO 1-120Hz.

Спампуйце `STORM_DRIVER.zip` і абярыце яго праз менеджар драйвераў GPU ў наладах праграмы або эмулятара.

</div>

</details>

<details>
<summary><strong>Русский</strong></summary>

<div>

**Кастомный высокопроизводительный драйвер Vulkan на базе Mesa Turnip и PanVK для GPU Adreno и ARM Mali.**

- Аппаратная поддержка Qualcomm Adreno 6xx-8xx (включая Adreno 840 и Adreno 830) и ARM Mali / Immortalis.
- Защита от утечек памяти в длительных сессиях с очисткой LRU-кэша каждые 180 секунд без статтеров.
- Изолированная 8-уровневая архитектура движков, выравнивание GMEM Vauzi-17 и защита 2D-атласов шрифтов и вершинных буферов.
- Поддержка Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS и LTPO 1-120Hz Frame Pacing.

Скачайте архив `STORM_DRIVER.zip` и выберите его в разделе Менеджер драйверов GPU вашего приложения или эмулятора.

</div>

</details>

<details>
<summary><strong>Українська</strong></summary>

<div>

**Кастомний високопродуктивний графічний драйвер Vulkan на базі Mesa Turnip і PanVK для Adreno та ARM Mali.**

- Підтримка Qualcomm Adreno 6xx-8xx (зокрема Adreno 840 і Adreno 830) та графічних прискорювачів ARM Mali / Immortalis.
- Автоматичний захист від витоків відеопам'яті з очищенням LRU-кешу кожні 180 секунд без статерів.
- Ізольовані 8-рівневі профілі рушіїв, вирівнювання GMEM Vauzi-17 і захист атласів шрифтів та вершинних буферів.
- Підтримка Vulkan 1.3 / 1.4, Samsung OneUI UBWC Framebuffer Guard, Eco-Cool DVFS та LTPO 1-120Hz Frame Pacing.

Завантажте `STORM_DRIVER.zip` та встановіть його через Менеджер драйверів GPU у налаштуваннях застосунку або емулятора.

</div>

</details>

<details>
<summary><strong>اردو</strong></summary>

<div dir="rtl">

**Qualcomm Adreno اور ARM Mali GPUs کے لیے Mesa Turnip اور PanVK پر مبنی تیز رفتار کسٹم Vulkan ڈرائیور۔**

- Qualcomm Adreno 6xx-8xx (بشمول Adreno 840 اور Adreno 830) اور ARM Mali / Immortalis GPU کی مکمل سپورٹ۔
- طویل گیمنگ سیشنز میں میموری لیک سے بچاؤ کے لیے بغیر رکاوٹ ہر 180 سیکنڈ بعد خودکار LRU کیش صفائی۔
- 8 درجوں پر مشتمل علیحدہ انجن پروفائلز، Vauzi-17 GMEM اسٹریڈ الائنمنٹ اور فونٹ و ورٹیکس بفر تحفظ۔
- Vulkan 1.3 / 1.4 مطابقت، Samsung OneUI UBWC گارڈ، Eco-Cool DVFS اور LTPO 1-120Hz فریم پیسنگ۔

`STORM_DRIVER.zip` ڈاؤن لوڈ کریں اور اپنی ایپ یا ایمولیٹر کے GPU ڈرائیور مینیجر سے اسے انسٹال و منتخب کریں۔

</div>

</details>

<details>
<summary><strong>العربية</strong></summary>

<div dir="rtl">

**تعريف Vulkan مخصص عالي الأداء مبني على Mesa Turnip وPanVK لمعالجات Adreno وARM Mali.**

- دعم معالجات Qualcomm Adreno 6xx و7xx و8xx بما في ذلك Adreno 840 وAdreno 830 على منصات Snapdragon 8 Elite.
- حماية تلقائية من تسرب ذاكرة الفيديو عبر تنظيف ذاكرة التخزين المؤقت LRU كل 180 ثانية دون تقطيع في الإطارات.
- محاذاة GMEM ومعالجة أخطاء القنوات الرسومية وملفات تعريف مخصصة للألعاب والمحاكيات على Android وLinux.
- توافق كامل مع معايير Vulkan 1.3 وVulkan 1.4 وتقنيات التبريد Eco-Cool DVFS ومزامنة الشاشة LTPO 1-120Hz.

قم بتنزيل ملف `STORM_DRIVER.zip` وتثبيته مباشرة عبر مدير تعريفات GPU داخل التطبيق أو المحاكي المدعوم.

</div>

</details>

<details>
<summary><strong>हिन्दी</strong></summary>

<div>

**Qualcomm Adreno और ARM Mali GPU के लिए Mesa Turnip और PanVK पर आधारित हाई-परफॉर्मेंस कस्टम Vulkan ड्राइवर।**

- Snapdragon 8 Elite के Adreno 840 व Adreno 830 सहित Qualcomm Adreno 6xx-8xx और ARM Mali / Immortalis GPU के लिए समर्थन।
- लंबे गेमिंग सेशन में मेमोरी लीक रोकने के लिए बिना लैग के हर 180 सेकंड में स्वचालित LRU कैश क्लीनअप।
- 8-टियर आइसोलेटेड इंजन प्रोफाइल, Vauzi-17 GMEM स्ट्राइड अलाइनमेंट और फॉन्ट एटलस व वर्टेक्स बफर सुरक्षा।
- Vulkan 1.3 / 1.4 सपोर्ट, Samsung OneUI UBWC फ्रेमबफर गार्ड, Eco-Cool DVFS और LTPO 1-120Hz फ्रेम पेसिंग।

`STORM_DRIVER.zip` डाउनलोड करें और अपने समर्थित ऐप या एमुलेटर की GPU ड्राइवर मैनेजर सेटिंग्स से इसे इंस्टॉल करें।

</div>

</details>

<details>
<summary><strong>বাংলা</strong></summary>

<div>

**Adreno এবং ARM Mali জিপিইউ-র জন্য Mesa Turnip ও PanVK ভিত্তিক উচ্চ-গতির কাস্টম Vulkan ড্রাইভার।**

- Snapdragon 8 Elite প্ল্যাটফর্মের Adreno 840 ও Adreno 830 সহ Qualcomm Adreno 6xx-8xx এবং ARM Mali / Immortalis জিপিইউ সমর্থন।
- দীর্ঘ গেমিং সেশনে মেমরি লিক রোধে প্রতি 180 সেকেন্ডে স্বয়ংক্রিয় LRU ক্যাশ রিক্লেইম ও ফ্রেম-স্টাটার মুক্ত পারফরম্যান্স।
- Vauzi-17 GMEM স্ট্রাইড অ্যালাইনমেন্ট, 8-স্তরের ইঞ্জিন আর্কিটেকচার এবং ফন্ট ও ভার্টেক্স বাফার সুরক্ষা।
- Vulkan 1.3 / 1.4 স্পেসিফিকেশন, Samsung OneUI UBWC গার্ড, Eco-Cool DVFS এবং LTPO 1-120Hz ফ্রেম পেসিং।

`STORM_DRIVER.zip` আর্কাইভটি ডাউনলোড করে আপনার অ্যাপ বা এমুলেটরের GPU ড্রাইভার ম্যানেজার থেকে ইনস্টল ও নির্বাচন করুন।

</div>

</details>

<details>
<summary><strong>日本語</strong></summary>

<div>

**Mesa Turnip と PanVK を基盤とした Adreno / ARM Mali 向け高性能カスタム Vulkan ドライバ。**

- Adreno 840 / 830 を含む Qualcomm Adreno 6xx-8xx および ARM Mali / Immortalis GPU に幅広く対応。
- 180秒ごとの自動 LRU バッファキャッシュ回収により、長時間プレイ時のメモリリークとカクつきを防止。
- 8段階のエンジン別プロファイル分離、Vauzi-17 GMEM ストライド整合、フォントと頂点バッファの保護を実装。
- Vulkan 1.3 / 1.4 準拠、Samsung OneUI UBWC ガード、Eco-Cool DVFS、LTPO 1-120Hz フレームペーシングに対応。

`STORM_DRIVER.zip` をダウンロードし、対応アプリまたはエミュレータの GPU ドライバマネージャからインストールして選択してください。

</div>

</details>

<details>
<summary><strong>简体中文</strong></summary>

<div>

**基于 Mesa Turnip 与 PanVK 打造的高性能定制 Vulkan 图形驱动，面向 Adreno 与 ARM Mali GPU。**

- 全面支持 Qualcomm Adreno 6xx-8xx（含 Adreno 840 与 Adreno 830）及 ARM Mali / Immortalis GPU。
- 针对长时间游戏会话提供自动内存泄漏防护，每 180 秒无卡顿回收 LRU 缓存并清理闲置描述符池。
- 隔离的 8 级引擎架构配置、Vauzi-17 GMEM 步长对齐、2D 字体图集防撕裂及顶点缓冲区越界保护。
- 支持 Vulkan 1.3 / 1.4 规范、Samsung OneUI UBWC 帧缓冲保护、Eco-Cool DVFS 与 LTPO 1-120Hz 帧率同步。

下载 `STORM_DRIVER.zip` 后，在受支持的应用或模拟器的 GPU 驱动管理器中导入并启用该驱动包。

</div>

</details>
