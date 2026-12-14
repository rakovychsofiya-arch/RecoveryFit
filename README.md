# RecoveryFit

> *Кросплатформний мобільний застосунок на Flutter (Android та iOS) для обліку тренувань, моніторингу сну й денної активності та комплексної аналітики відновлення організму.*

---

## Автор

- **ПІБ**: Ракович Софія Дмитрівна
- **Група**: ФЕІ-32
- **Керівник**: ас. Патинко А.М.
- **Дата виконання**: 2026 рік

---

## Загальна інформація

- **Тип проєкту**: Кросплатформний мобільний застосунок (Android / iOS)
- **Мова програмування**: Dart (`^3.13.4`)
- **Фреймворк / Бібліотеки**: Flutter (`3.47.5`), `flutter_bloc`, `equatable`, `sqflite`, `health`, `fl_chart`, `flutter_local_notifications`, `uuid`, `path`
- **Локальне зберігання та сервіси здоров’я**: SQLite, Android Health Connect, Apple HealthKit
- **Архітектура**: Clean Architecture + Feature-first (BLoC / Cubit)

---

## Основні можливості

- **Тренування:** облік силових (підходи, вага, повторення, вибір обладнання, розминкові/робочі сети, таймер відпочинку зі сповіщеннями), кардіо та розтяжки; створення власних програм-шаблонів; швидкий перегляд попередніх робочих ваг; банер щоденної готовності на стартовому екрані.
- **Здоров’я:** інтеграція з **Health Connect** (Android) та **Apple Health / HealthKit** (iOS) — зчитування сну (разом із фазами Deep / REM / Light / Awake), нічного пульсу, кроків, активних калорій, дистанції та тренувань.
- **Аналітика (календар відновлення + 4 модулі):**
  1. **Календар відновлення** — щоденна класифікація сну, кроків і тренувань із детальним описом обраного дня.
  2. **Аналітика сну** — інтегральна оцінка (15–100) за тривалістю, стадіями, ефективністю, регулярністю та нічним пульсом, індекс стабільності засинання і соціальний джетлаг за 7 / 14 / 30 днів.
  3. **Прогрес у вправах** — динаміка робочої ваги, повторень, розрахункового 1ПМ за формулою Еплі, особистих рекордів (PR) та зв’язку результатів зі сном (30 / 90 днів / Весь час).
  4. **Готовність і навантаження (Readiness & ACWR)** — щоденний індекс готовності (10–100%) і 28-денна крива співвідношення гострого (7 днів) та хронічного (28 днів) навантаження за моделлю Т. Габбетта.
  5. **Баланс м’язів** — 8-осьова радарна діаграма («павутинка») ефективних підходів (основні × 1.0, додаткові × 0.5) і тоннажу з виявленням дисбалансів (7 / 14 / 30 днів).
- **Історія:** перегляд і редагування виконаних сесій, фільтрація за датою, синхронізація тренувань із даними годинника (калорії, пульс, імпорт кардіо/розтяжки).
- **Інтерфейс і демо-режим:** підтримка світлої та темної тем, а також вбудовані генератори реалістичних даних сну, кроків і тренувань для повної перевірки застосунку без смартгодинника.

---

## Опис основних класів / файлів

| Клас / Файл | Призначення |
| :--- | :--- |
| `lib/main.dart` | Точка входу в застосунок, ініціалізація БД, сервісів, репозиторіїв і `MultiBlocProvider` |
| `lib/core/database/database_helper.dart` | Локальна реляційна БД SQLite (9 таблиць, зовнішні ключі, міграції) |
| `lib/core/database/default_exercises_data.dart` | Початковий каталог силових вправ із основними та допоміжними м’язами (`free-exercise-db`) |
| `lib/core/services/notification_service.dart` | Локальні сповіщення, звук і вібрація після завершення таймера відпочинку |
| `lib/core/theme/theme_cubit.dart` | Перемикання світлої/темної теми та збереження вибору в `app_settings` |
| `lib/features/navigation/main_navigation_screen.dart` | Головна навігація між 4 вкладками (`Тренування`, `Здоров'я`, `Аналітика`, `Історія`) |
| `lib/features/workouts/presentation/cubit/active_workout_cubit.dart` | Управління активним силовим тренуванням, підходами, обладнанням і таймером відпочинку |
| `lib/features/workouts/domain/usecases/sync_workouts_with_health_usecase.dart` | Синхронізація тренувань із годинником (імпорт кардіо/розтяжки, доповнення силових калоріями та пульсом у межах ±40 хв) |
| `lib/features/health/data/datasources/health_remote_data_source.dart` | Доступ до Android Health Connect та Apple HealthKit (кроки, калорії, пульс, сон і стадії) |
| `lib/features/health/domain/services/demo_health_data_generator.dart` | Генератор 30-денних демонстраційних даних сну, фаз, нічного пульсу та кроків |
| `lib/features/analytics/domain/services/recovery_calendar_calculator.dart` | Класифікація днів у календарі відновлення за сном, кроками та тренуваннями |
| `lib/features/analytics/domain/services/sleep_analytics_calculator.dart` | Інтегральна оцінка сну (15–100), перерозподіл ваг без стадій, стабільність засинання та Social Jetlag |
| `lib/features/analytics/domain/services/exercise_progress_calculator.dart` | Розрахунок силового прогресу, 1ПМ за Еплі, особистих рекордів (PR) та зіставлення зі сном |
| `lib/features/analytics/domain/services/readiness_acwr_calculator.dart` | Обчислення індексу готовності (`Readiness Score`), навантаження (`AU` через HRR Карвонена) та зчепленого `ACWR 7/28` |
| `lib/features/analytics/domain/services/muscle_balance_calculator.dart` | Підрахунок ефективних підходів (1.0 / 0.5), 8-осьового радарного балансу та правил виявлення дисбалансів |

### Структура проєкту

```text
lib/
├── main.dart                         # Точка входу та ініціалізація залежностей / Cubit
├── core/                             # SQLite (database_helper), каталог вправ, тема, сповіщення
└── features/
    ├── navigation/                   # Головна навігація (4 вкладки)
    ├── workouts/                     # Тренування, шаблони, історія, демо-тренування
    ├── health/                       # Health Connect / HealthKit, демо-генератор здоров'я
    └── analytics/                    # Календар відновлення + 4 модулі аналітики
        ├── domain/
        │   ├── entities/             # Моделі результатів аналітики
        │   ├── services/             # Калькулятори формул (Sleep, Progress, ACWR, Muscle, Calendar)
        │   └── usecases/             # Збір вхідних даних із репозиторіїв
        └── presentation/             # Cubit-и, сторінки та віджети графіків
screenshots/                          # Скриншоти інтерфейсу застосунку
test/                                 # Unit- та widget-тести (9 файлів, 22 тести)
.github/workflows/                    # GitHub Actions (ios_simulator_build.yml)
```

---

## Приклади / скриншоти

### 1. Тренування, шаблони та таймер відпочинку

<table>
  <tr>
    <td align="center" width="33%"><img src="screenshots/01_workouts_home.jpg" width="220" alt="Головний екран Тренування"/><br/><sub><b>Скр. 1.</b> Головний екран «Тренування» (готовність, швидкий старт, шаблони)</sub></td>
    <td align="center" width="33%"><img src="screenshots/02_template_workout.jpg" width="220" alt="Тренування за шаблоном"/><br/><sub><b>Скр. 2.</b> Активне тренування за шаблоном (сети, вага, повтори, «око»)</sub></td>
    <td align="center" width="33%"><img src="screenshots/03_equipment_select.jpg" width="220" alt="Вибір обладнання"/><br/><sub><b>Скр. 3.</b> Вибір типу обладнання у вправі</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/04_exercise_prev_weights.jpg" width="220" alt="Попередні робочі ваги"/><br/><sub><b>Скр. 4.</b> Кнопка «око»: історія попередніх робочих ваг вправи</sub></td>
    <td align="center"><img src="screenshots/05_exercise_catalog.jpg" width="220" alt="Каталог вправ"/><br/><sub><b>Скр. 5.</b> Каталог вправ із пошуком та основними/додатковими м’язами</sub></td>
    <td align="center"><img src="screenshots/06_new_free_workout.jpg" width="220" alt="Вільне тренування"/><br/><sub><b>Скр. 6.</b> Створення нового вільного тренування</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/07_rest_timer.jpg" width="220" alt="Таймер відпочинку"/><br/><sub><b>Скр. 7.</b> Таймер відпочинку та секундомір між підходами</sub></td>
    <td align="center"><img src="screenshots/08_cardio_entry.jpg" width="220" alt="Запис кардіо"/><br/><sub><b>Скр. 8.</b> Ручний запис кардіо-тренування</sub></td>
    <td align="center"><img src="screenshots/09_stretching_entry.jpg" width="220" alt="Запис розтяжки"/><br/><sub><b>Скр. 9.</b> Ручний запис розтяжки</sub></td>
  </tr>
</table>

### 2. Показники здоров’я та Календар відновлення

<table>
  <tr>
    <td align="center" width="25%"><img src="screenshots/10_health_steps.jpg" width="200" alt="Кроки та калорії"/><br/><sub><b>Скр. 10.</b> Здоров’я: кроки, активні калорії та тижневий графік</sub></td>
    <td align="center" width="25%"><img src="screenshots/11_health_sleep.jpg" width="200" alt="Сон і фази сну"/><br/><sub><b>Скр. 11.</b> Здоров’я: тривалість, ефективність та фази сну</sub></td>
    <td align="center" width="25%"><img src="screenshots/12_recovery_calendar.jpg" width="200" alt="Календар відновлення"/><br/><sub><b>Скр. 12.</b> Календар відновлення та опис обраного дня</sub></td>
    <td align="center" width="25%"><img src="screenshots/13_analytics_hub.jpg" width="200" alt="Модулі аналітики"/><br/><sub><b>Скр. 13.</b> Меню чотирьох модулів аналітики</sub></td>
  </tr>
</table>

### 3. Чотири модулі аналітики

<table>
  <tr>
    <td align="center" width="25%"><img src="screenshots/14_sleep_analytics.jpg" width="200" alt="Аналітика сну"/><br/><sub><b>Скр. 14.</b> Аналітика сну (7/14/30 днів, стабільність, графік)</sub></td>
    <td align="center" width="25%"><img src="screenshots/15_exercise_progress_chart.jpg" width="200" alt="Прогрес у вправах графік"/><br/><sub><b>Скр. 15.</b> Прогрес у вправах: графік робочої ваги та 1ПМ</sub></td>
    <td align="center" width="25%"><img src="screenshots/16_exercise_progress_insights.jpg" width="200" alt="Силова аналітика та підказки"/><br/><sub><b>Скр. 16.</b> Силова аналітика, розрахунок 1ПМ та підказки</sub></td>
    <td align="center" width="25%"><img src="screenshots/17_readiness_score.jpg" width="200" alt="Готовність до навантаження"/><br/><sub><b>Скр. 17.</b> Готовність до навантаження (Readiness Score)</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center" width="33%"><img src="screenshots/18_acwr_chart.jpg" width="220" alt="Динаміка навантаження ACWR"/><br/><sub><b>Скр. 18.</b> Динаміка навантаження (крива ACWR 7/28 дн.)</sub></td>
    <td align="center" width="33%"><img src="screenshots/19_muscle_balance_radar.jpg" width="220" alt="Баланс м'язів павутинка"/><br/><sub><b>Скр. 19.</b> Баланс м’язів: 8-осьова радарна «павутинка»</sub></td>
    <td align="center" width="33%"><img src="screenshots/20_muscle_balance_details.jpg" width="220" alt="Детально по м'язах"/><br/><sub><b>Скр. 20.</b> Деталізація навантаження по м’язах (осн. + дод.)</sub></td>
  </tr>
</table>

### 4. Історія тренувань і темна тема

<table>
  <tr>
    <td align="center" width="25%"><img src="screenshots/21_workout_history.jpg" width="200" alt="Історія тренувань"/><br/><sub><b>Скр. 21.</b> Історія тренувань (дані з годинника + силові)</sub></td>
    <td align="center" width="25%"><img src="screenshots/22_workout_details_eye.jpg" width="200" alt="Деталі тренування"/><br/><sub><b>Скр. 22.</b> Кнопка «око»: детальний перегляд вправ і підходів</sub></td>
    <td align="center" width="25%"><img src="screenshots/23_dark_theme_home.jpg" width="200" alt="Темна тема Тренування"/><br/><sub><b>Скр. 23.</b> Темна тема: екран «Тренування»</sub></td>
    <td align="center" width="25%"><img src="screenshots/24_dark_theme_history.jpg" width="200" alt="Темна тема Історія"/><br/><sub><b>Скр. 24.</b> Темна тема: екран «Історія»</sub></td>
  </tr>
</table>

---

## Інструкція для користувача

1. **Вкладка «Тренування» (Скр. 1–9):**
   - У верхній частині відображається банер щоденної готовності (`Readiness Score` та `ACWR`), за натисканням на який відкривається детальна аналітика (**Скр. 1**).
   - У блоці **«Мої програми»** можна відкрити заготовлений шаблон кнопкою «Розпочати це тренування» (**Скр. 1–2**) або створити власний шаблон кнопкою «+ Створити».
   - У блоці **«Швидкий старт»** можна створити нове **силове** вільне тренування (**Скр. 5–6**), додаючи вправи з каталогу з пошуком та фільтрами за групами м’язів, а також записати **кардіо** (**Скр. 8**) або **розтяжку** (**Скр. 9**).
   - Під час силового тренування (**Скр. 2–3**) для кожної вправи можна вибрати тип обладнання (*Гантелі*, *Штанга*, *Тренажер*, *Власна вага*), змінити робочу вагу, кількість повторень, позначити тип підходу (*Робочий* / *Розминка*) та запустити **таймер відпочинку** або секундомір (**Скр. 7**).
   - Кнопка **«око»** біля назви вправи відкриває історію попередніх тренувань саме цієї вправи, щоб одразу бачити, з якою вагою та кількістю повторень ви працювали раніше (**Скр. 4**).

2. **Вкладка «Здоров’я» (Скр. 10–11):**
   - Відображає синхронізовані зі смартгодинника (через Health Connect / Apple HealthKit) дані за обрану дату: кількість кроків, активні калорії, 7-денний графік активності (**Скр. 10**), тривалість сну, ефективність, деталізацію фаз (*Глибокий*, *Легкий*, *REM*, *Пробудження*) та пояснення оцінки сну (**Скр. 11**).
   - Перемикач світлої/темної теми доступний у верхній панелі будь-якої вкладки (**Скр. 23–24**).

3. **Вкладка «Аналітика» (Скр. 12–20):**
   - **Календар відновлення (Скр. 12):** відображає зведену інформацію за кожен день місяця (кольором — рівень сну, піктограмою — тренування, кроки 8k+, відпочинок або втома). При натисканні на конкретну дату нижче з’являється текстовий опис дня (тривалість та бал сну, кроки, наявність тренування).
   - Нижче розташовані **4 аналітичні модулі (Скр. 13):**
     - **Аналітика сну (Скр. 14):** середня тривалість, інтегральний бал, індекс стабільності засинання, соціальний джетлаг і динаміка по днях за 7 / 14 / 30 днів.
     - **Прогрес у вправах (Скр. 15–16):** дозволяє обрати вправу й переглянути, як зросла робоча вага або кількість повторень за 30 / 90 днів чи весь час, побачити розрахований можливий максимум на 1 раз (**1ПМ за Еплі**), оцінку сну напередодні та практичні підказки щодо прогресії.
     - **Готовність і навантаження (Скр. 17–18):** показує поточний ресурс організму (`Readiness Score`), 28-денну криву `ACWR 7/28`, порівняння гострого та хронічного навантаження й інформаційні рекомендації щодо відновлення.
     - **Баланс м’язів (Скр. 19–20):** на 8-осьовій радарній діаграмі та в детальному списку видно, які м’язові групи достатньо навантажені, а які варто довантажити; у підрахунку враховуються як **основні** (`× 1.0`), так і **додаткові** (`× 0.5`) м’язи.

4. **Вкладка «Історія» (Скр. 21–22):**
   - Відображає всі виконані тренування з фільтрацією за датою, можливістю редагування та видалення записів.
   - Із годинника автоматично підтягуються записи **кардіо та розтяжки** (із позначкою «з годинника»), а до **силових тренувань** додаються показники спалених калорій, середнього пульсу та розрахованого навантаження (**Скр. 21**).
   - **Важливо для синхронізації:** щоб дані пульсу та калорій із годинника коректно прив’язалися до силового тренування в застосунку, запуск тренування на телефоні та на смартгодиннику має відбуватися в діапазоні **до ±40 хвилин** одне від одного.
   - Натискання на кнопку **«око»** на картці тренування відкриває детальну інформацію про конкретну сесію — загальну статистику, усі виконані вправи, робочу вагу, повторення та тип кожного підходу (**Скр. 22**).

---

## Вимоги до середовища та запуск «з нуля»

### 1. Вимоги до середовища та версії

| Інструмент / параметр | Версія / вимога |
| :--- | :--- |
| **Flutter SDK** | `3.47.5` (канал `stable`, revision `6a19cca564`) |
| **Dart SDK** | `^3.13.4` (протестовано на `3.13.4`) |
| **Android SDK / Gradle** | `minSdk = 26` (Android 8.0+), Java 17, `coreLibraryDesugaring` (`desugar_jdk_libs:2.0.4`) |
| **iOS** | Xcode 15+ (для локального збирання на macOS) або GitHub Actions workflow |

**Основні залежності (`pubspec.yaml`):**
- `flutter_bloc` (`^8.1.6`), `equatable` (`^2.0.7`) — управління станом (BLoC / Cubit);
- `sqflite` (`^2.4.1`), `path` (`^1.9.0`), `uuid` (`^4.5.1`) — локальна база даних SQLite;
- `health` (`^13.3.2`) — доступ до Health Connect (Android) та Apple Health / HealthKit (iOS);
- `fl_chart` (`^0.70.2`) — графіки сну, прогресу, ACWR та радарна діаграма м’язового балансу;
- `flutter_local_notifications` (`^17.2.4`) — локальні сповіщення таймера відпочинку.

### 2. Клонування, встановлення залежностей та запуск

1. Клонуйте репозиторій та перейдіть у директорію проєкту:
   ```bash
   git clone https://github.com/rakovychsofiya-arch/RecoveryFit.git
   cd RecoveryFit
   ```
2. Перевірте середовище Flutter:
   ```bash
   flutter doctor
   ```
3. Встановіть залежності:
   ```bash
   flutter pub get
   ```
4. Перегляньте доступні пристрої / емулятори та запустіть застосунок:
   ```bash
   flutter devices
   flutter run
   ```

### 3. Збирання для Android та iOS

**Android (API 26+):**
- Запуск на пристрої або емуляторі: `flutter run -d <android_device_id>`
- Збирання релізного APK:
  ```bash
  flutter build apk --release
  ```
  Готовий файл: `build/app/outputs/flutter-apk/app-release.apk`.
- Збирання App Bundle (для Google Play):
  ```bash
  flutter build appbundle --release
  ```

**iOS:**
- Локальне збирання для iOS Simulator (на macOS із Xcode):
  ```bash
  flutter build ios --simulator --no-codesign
  ```
- Збирання для фізичного iPhone (потрібен Apple Developer Team у `ios/Runner.xcworkspace`):
  ```bash
  flutter build ios --release
  ```
- Якщо macOS недоступна локально, див. розділ **«CI/CD: iOS Simulator Workflow»** нижче.

### 4. Налаштування Health Connect (Android) та HealthKit (iOS)

#### Android — Health Connect
У маніфесті `android/app/src/main/AndroidManifest.xml` уже налаштовані всі необхідні компоненти:
- дозволи на читання даних Health Connect: `READ_STEPS`, `READ_SLEEP`, `READ_HEART_RATE`, `READ_ACTIVE_CALORIES_BURNED`, `READ_TOTAL_CALORIES_BURNED`, `READ_EXERCISE`, `READ_DISTANCE`;
- системні дозволи: `ACTIVITY_RECOGNITION`, `BODY_SENSORS`, `ACCESS_FINE_LOCATION`, `POST_NOTIFICATIONS`, `VIBRATE`;
- видимість пакета `<package android:name="com.google.android.apps.healthdata" />` у блоці `<queries>`;
- обробники `androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE` та `ViewPermissionUsageActivity`.

**Кроки на Android-пристрої:**
1. На Android 14+ **Health Connect** вбудований у систему (*Налаштування → Безпека та конфіденційність → Health Connect*). На Android 8–13 встановіть застосунок **Health Connect** із Google Play.
2. Переконайтеся, що ваш фітнес-трекер (Mi Fitness, Google Fit, Samsung Health тощо) записує дані сну, пульсу та кроків у Health Connect.
3. Відкрийте вкладку **«Здоров’я»** в RecoveryFit, натисніть кнопку оновлення / синхронізації та надайте дозволи на читання обраних категорій даних.

#### iOS — Apple Health (HealthKit)
У проєкті вже прописано:
- описи використання даних у `ios/Runner/Info.plist`: `NSHealthShareUsageDescription` та `NSHealthUpdateUsageDescription`;
- право доступу у `ios/Runner/Runner.entitlements`: `com.apple.developer.healthkit = true`.

**Кроки на iOS / у Xcode:**
1. При збиранні на реальний iPhone відкрийте `ios/Runner.xcworkspace` у Xcode, оберіть target **Runner → Signing & Capabilities** та переконайтеся, що додано capability **HealthKit** і вказано ваш Development Team.
2. Після запуску на iPhone відкрийте вкладку **«Здоров’я»** та дозвольте читання категорій сну, кроків, пульсу, калорій і тренувань у системному вікні Apple Health.

### 5. Увімкнення демо-режиму та повторення ключового сценарію

Щоб повністю перевірити всі екрани й розрахунки аналітики без підключеного годинника (зокрема на емуляторі Android або iOS Simulator), у застосунку передбачено два незалежні перемикачі демо-даних:

1. **Увімкніть демо-дані здоров’я:** вкладка **«Здоров’я»** → меню **`⋮`** у правому верхньому куті → **«Демо-дані сну та кроків»** (генерує 30-денну історію сну з фазами, нічного пульсу та кроків; вимикається в тому ж меню).
2. **Додайте демо-тренування:** вкладка **«Історія»** → меню **`⋮`** у правому верхньому куті → **«Додати демо-тренування»** (додає в SQLite силові, кардіо та розтяжку; видаляється пунктом **«Очистити демо-дані»** без втрати власних записів).
3. **Повторіть ключовий сценарій:**
   - на вкладці **«Тренування»** перевірте банер готовності, запустіть шаблон або нове силове тренування, зафіксуйте 1–2 робочі підходи, перевірте таймер відпочинку та завершіть сесію;
   - на вкладці **«Здоров’я»** перегляньте кроки, активні калорії та стадії сну за різні дати;
   - на вкладці **«Аналітика»** огляньте Календар відновлення та послідовно відкрийте **«АНАЛІТИКА СНУ»**, **«ПРОГРЕС У ВПРАВАХ»**, **«ГОТОВНІСТЬ І НАВАНТАЖЕННЯ (ACWR)»** та **«БАЛАНС М’ЯЗІВ»**.

---

## Запуск автоматизованих тестів та CI/CD (iOS Simulator)

### Автоматизовані тести та статичний аналіз

```bash
flutter test
flutter analyze
```

Набір тестів у директорії `test/` (9 файлів, **22 модульні та віджет-тести**):
- `sleep_analytics_calculator_test.dart` — оцінка сну, перерозподіл ваг із фазами/без фаз, індекс стабільності засинання та соціальний джетлаг;
- `exercise_progress_calculator_test.dart` — 1ПМ за Еплі, bodyweight-режим, PR та підказки;
- `readiness_acwr_calculator_test.dart` — індекс готовності, формули навантаження AU і зони ACWR;
- `muscle_balance_calculator_test.dart` — ефективні підходи (1.0 / 0.5), тоннаж, 8 осей, правила дисбалансу та ігнорування нерозпізнаних вправ;
- `recovery_calendar_calculator_test.dart` — класифікація днів календаря відновлення;
- `recovery_calendar_widget_test.dart` — widget-тест відображення картки календаря та тем;
- `exercise_muscle_taxonomy_test.dart` — таксономія та каталог вправ;
- `demo_health_data_generator_test.dart`, `demo_workouts_builder_test.dart` — коректність демо-генераторів.

### CI/CD: iOS Simulator Workflow (GitHub Actions)

У репозиторії налаштований workflow `.github/workflows/ios_simulator_build.yml` (**Build iOS Simulator (.app)**) для автоматизованого збирання iOS-версії на хмарному runner `macos-latest` без локального Mac:

1. Відкрийте репозиторій на GitHub → вкладка **Actions** → **Build iOS Simulator (.app)** → **Run workflow** (`workflow_dispatch`).
2. Workflow виконує `flutter pub get` → `flutter test` → `flutter build ios --simulator --no-codesign`, пакує `Runner.app` у `RecoveryFit-iOS-Simulator.zip` та публікує артефакт (термін зберігання — 30 днів).
3. Отриманий `.zip`-артефакт придатний для запуску в iOS Simulator на macOS або хмарному емуляторі **Appetize.io**.

---

## Проблеми і рішення

| Проблема | Рішення |
| :--- | :--- |
| Дані про кроки чи сон не завантажуються на Android | Перевірте наявність **Health Connect** (вбудований в Android 14+, для Android 8–13 встановлюється з Google Play) та переконайтеся, що фітнес-застосунок (наприклад, Mi Fitness) має дозвіл на запис, а RecoveryFit — на читання |
| До силового тренування в «Історії» не підтягнулися калорії й пульс із годинника | Переконайтеся, що тренування на телефоні та на годиннику розпочалися з різницею **не більше ±40 хвилин**, після чого натисніть кнопку синхронізації на вкладці «Історія» |
| Немає смартгодинника або запуск відбувається на емуляторі | Увімкніть вбудований демо-режим: **«Здоров’я» → `⋮` → «Демо-дані сну та кроків»** та **«Історія» → `⋮` → «Додати демо-тренування»** |
| Годинник не передає фази сну (Deep / REM) | Алгоритм `SleepAnalyticsCalculator` автоматично перерозподіляє ваги оцінки на доступні метрики (50 / 0 / 22 / 28) без помилок |
| Помилка збирання Android через `flutter_local_notifications` | Переконайтеся, що встановлено **JDK 17** і в `android/app/build.gradle.kts` увімкнено `isCoreLibraryDesugaringEnabled = true` (`desugar_jdk_libs:2.0.4`) та `minSdk = 26` |
| Неможливо зібрати iOS-версію локально на Windows | Запустіть workflow **Build iOS Simulator (.app)** у вкладці **GitHub Actions** і відкрийте артефакт `RecoveryFit-iOS-Simulator.zip` у **Appetize.io** |

---

## Використані джерела / література

- [Flutter Documentation](https://docs.flutter.dev) — офіційна документація фреймворку Flutter
- [Dart Documentation](https://dart.dev/guides) — офіційна документація мови програмування Dart
- [SQLite Documentation](https://www.sqlite.org/about.html) та [sqflite](https://pub.dev/packages/sqflite) — локальна реляційна БД
- [Bloc State Management Library (`flutter_bloc`)](https://bloclibrary.dev) — керування станом (BLoC / Cubit)
- [Android Health Connect Guide](https://developer.android.com/health-and-fitness/guides/health-connect), [Apple HealthKit Documentation](https://developer.apple.com/documentation/healthkit) та пакет [health (CARP, DTU)](https://pub.dev/packages/health)
- [fl_chart](https://pub.dev/packages/fl_chart), [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications), [uuid](https://pub.dev/packages/uuid)
- [yuhonas / free-exercise-db](https://github.com/yuhonas/free-exercise-db) — відкритий каталог вправ і таксономія м’язових груп (The Unlicense / Public Domain)
- Martin R. C. *Clean Architecture: A Craftsman's Guide to Software Structure and Design*. Prentice Hall, 2017.
- Gabbett T. J. *The training—injury prevention paradox: should athletes be training smarter and harder?* British Journal of Sports Medicine, 2016, Vol. 50(5), P. 273–280.
- Karvonen M. J., Kentala E., Mustala O. *The effects of training on heart rate: a longitudinal study.* Ann. Med. Exp. Biol. Fenn., 1957, Vol. 35(3), P. 307–315.
- Foster C. et al. *A new approach to monitoring exercise training.* JSCR, 2001, Vol. 15(1), P. 109–115.
- Epley B. *Poundage Chart. Boyd Epley Workout.* Body Enterprises, 1985, P. 86.
- Schoenfeld B. J. et al. *Calculating Set-Volume for the Limb Muscles with the Performance of Multi-Joint Exercises.* Sports, 2019, Vol. 7(7), Art. 177.
- Hirshkowitz M. et al. *National Sleep Foundation's sleep time duration recommendations.* Sleep Health, 2015, Vol. 1(1), P. 40–43.
- Wittmann M. et al. *Social jetlag: misalignment of biological and social time.* Chronobiology International, 2006, Vol. 23(1–2), P. 497–509.
- Tudor-Locke C. et al. *How many steps/day are enough? For adults.* IJBNPA, 2011, Vol. 8, Art. 79.
- [GitHub Actions Documentation](https://docs.github.com/en/actions) та [Appetize.io Documentation](https://docs.appetize.io)
