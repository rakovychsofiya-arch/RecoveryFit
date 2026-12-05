class DefaultExerciseSeed {
  final String name;
  final String category;
  final String equipment;
  final String description;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;

  const DefaultExerciseSeed({
    required this.name,
    required this.category,
    required this.equipment,
    required this.description,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
  });
}

/// Каталог вправ із розкладкою м'язів у форматі yuhonas/free-exercise-db
/// (`primaryMuscles`: вага 1.0, `secondaryMuscles`: вага 0.5)
const List<DefaultExerciseSeed> defaultExercisesCatalog = [
  // ================= 1. НОГИ =================
  DefaultExerciseSeed(
    name: 'Присідання зі штангою',
    category: 'Ноги',
    equipment: 'barbell',
    description:
        'Базова багатосуглобова вправа: задіюються квадрицепси, сідниці та м\'язи-стабілізатори кору',
    primaryMuscles: ['quadriceps'],
    secondaryMuscles: ['glutes', 'hamstrings', 'lower back', 'calves'],
  ),
  DefaultExerciseSeed(
    name: 'Присідання в тренажері Сміта / Гак',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Базова вправа з фіксованою траєкторією: дозволяє акцентувати навантаження на квадрицепси та сідниці без осьового тиску',
    primaryMuscles: ['quadriceps'],
    secondaryMuscles: ['glutes', 'hamstrings', 'calves'],
  ),
  DefaultExerciseSeed(
    name: 'Присідання з гантеллю (Пліє / Кубкові)',
    category: 'Ноги',
    equipment: 'dumbbells',
    description:
        'Глибокий присід з гантеллю: задіюються сідничні м\'язи, квадрицепси та внутрішня поверхня стегна',
    primaryMuscles: ['quadriceps', 'glutes'],
    secondaryMuscles: ['adductors', 'hamstrings'],
  ),
  DefaultExerciseSeed(
    name: 'Присід до п\'ят',
    category: 'Ноги',
    equipment: 'bodyweight',
    description:
        'Варіація присідань з акцентом на ізоляцію квадрицепса та розтягування біцепса стегна',
    primaryMuscles: ['quadriceps'],
    secondaryMuscles: ['glutes', 'hamstrings'],
  ),
  DefaultExerciseSeed(
    name: 'Болгарські спліт-присідання',
    category: 'Ноги',
    equipment: 'dumbbells',
    description:
        'Одноногі присідання з задньою ногою на лаві: глибоке навантаження на сідниці, квадрицепс та баланс',
    primaryMuscles: ['quadriceps', 'glutes'],
    secondaryMuscles: ['hamstrings', 'adductors', 'calves'],
  ),
  DefaultExerciseSeed(
    name: 'Сідничний міст зі штангою',
    category: 'Ноги',
    equipment: 'barbell',
    description:
        'Базова вправа: максимальна ізоляція та пікове навантаження на великий сідничний м\'яз',
    primaryMuscles: ['glutes'],
    secondaryMuscles: ['hamstrings', 'quadriceps', 'abdominals'],
  ),
  DefaultExerciseSeed(
    name: 'Сідничний міст у тренажері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізольоване опрацювання сідниць у спеціальному тренажері з плавним опором',
    primaryMuscles: ['glutes'],
    secondaryMuscles: ['hamstrings'],
  ),
  DefaultExerciseSeed(
    name: 'Сідничний міст на одній нозі',
    category: 'Ноги',
    equipment: 'bodyweight',
    description:
        'Асиметричний підйом тазу з акцентом на ізоляцію сідничного м\'яза та усунення дисбалансу',
    primaryMuscles: ['glutes'],
    secondaryMuscles: ['hamstrings', 'abdominals'],
  ),
  DefaultExerciseSeed(
    name: 'Румунська тяга зі штангою',
    category: 'Ноги',
    equipment: 'barbell',
    description:
        'Базова вправа: потужне розтягування та навантаження задньої поверхні стегна і сідниць',
    primaryMuscles: ['hamstrings', 'glutes'],
    secondaryMuscles: ['lower back', 'forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Румунська тяга з гантелями',
    category: 'Ноги',
    equipment: 'dumbbells',
    description:
        'Комфортна варіація румунської тяги: задіюються біцепс стегна та сідниці з природною траєкторією кистей',
    primaryMuscles: ['hamstrings', 'glutes'],
    secondaryMuscles: ['lower back', 'forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Румунська тяга на одній нозі',
    category: 'Ноги',
    equipment: 'dumbbells',
    description:
        'Однонога тяга з гантеллю: глибоке опрацювання сідниць, біцепса стегна та покращення балансу',
    primaryMuscles: ['hamstrings', 'glutes'],
    secondaryMuscles: ['lower back', 'abdominals'],
  ),
  DefaultExerciseSeed(
    name: 'Станова тяга класична',
    category: 'Ноги',
    equipment: 'barbell',
    description:
        'Комплексна базова тяга з підлоги для розвитку задньої поверхні стегна, сідниць та м\'язів спини',
    primaryMuscles: ['hamstrings', 'glutes', 'lower back'],
    secondaryMuscles: ['quadriceps', 'traps', 'forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Згинання ніг у тренажері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізольована вправа: прицільне навантаження на двоголовий м\'яз стегна (біцепс стегна)',
    primaryMuscles: ['hamstrings'],
    secondaryMuscles: ['calves'],
  ),
  DefaultExerciseSeed(
    name: 'Розгинання ніг у тренажері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізольована вправа: опрацювання чотириголового м\'яза стегна (квадрицепса)',
    primaryMuscles: ['quadriceps'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Розведення ніг у тренажері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізольована вправа для середніх та малих сідничних м\'язів, формує круглу форму сідниць',
    primaryMuscles: ['abductors', 'glutes'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Зведення ніг у тренажері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізольоване навантаження на привідні м\'язи внутрішньої частини стегна',
    primaryMuscles: ['adductors'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Жим ногами в тренажері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Базова багатосуглобова вправа: розвиток квадрицепсів, біцепсів стегна та сідниць без перевантаження спини',
    primaryMuscles: ['quadriceps'],
    secondaryMuscles: ['glutes', 'hamstrings', 'calves'],
  ),
  DefaultExerciseSeed(
    name: 'Випади з гантелями',
    category: 'Ноги',
    equipment: 'dumbbells',
    description:
        'Багатосуглобова вправа: задіюються сідниці, квадрицепси та м\'язи-стабілізатори тазу',
    primaryMuscles: ['quadriceps', 'glutes'],
    secondaryMuscles: ['hamstrings', 'calves'],
  ),
  DefaultExerciseSeed(
    name: 'Відведення ноги назад у кросовері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізольована вправа в кросовері з нижнього блоку: пікове скорочення великого сідничного м\'яза',
    primaryMuscles: ['glutes'],
    secondaryMuscles: ['hamstrings'],
  ),
  DefaultExerciseSeed(
    name: 'Відведення ноги в сторону в кросовері',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізоляція середнього сідничного м\'яза для формування округлості та верхньої лінії стегна',
    primaryMuscles: ['abductors', 'glutes'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Гіперекстензія',
    category: 'Ноги',
    equipment: 'bodyweight',
    description:
        'Базова вправа: зміцнення поперекових розгиначів спини, сідниць та підколінних сухожиль',
    primaryMuscles: ['lower back', 'glutes'],
    secondaryMuscles: ['hamstrings'],
  ),
  DefaultExerciseSeed(
    name: 'Підйом на ікри',
    category: 'Ноги',
    equipment: 'machine',
    description:
        'Ізольоване навантаження на литкові та камбалоподібні м\'язи гомілки',
    primaryMuscles: ['calves'],
    secondaryMuscles: [],
  ),

  // ================= 2. СПИНА =================
  DefaultExerciseSeed(
    name: 'Підтягування на турніку',
    category: 'Спина',
    equipment: 'bodyweight',
    description:
        'Базова багатосуглобова вправа: задіюються найширші м\'язи спини, круглі м\'язи, плечі та біцепс',
    primaryMuscles: ['lats'],
    secondaryMuscles: ['biceps', 'middle back', 'shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Тяга верхнього блоку до грудей',
    category: 'Спина',
    equipment: 'machine',
    description:
        'Базова вправа на тренажері: задіюються широкі м\'язи спини, плечі та біцепс, розширює силует спини',
    primaryMuscles: ['lats'],
    secondaryMuscles: ['biceps', 'middle back', 'shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Тяга нижнього блоку до пояса',
    category: 'Спина',
    equipment: 'machine',
    description:
        'Базова горизонтальна тяга: опрацьовує товщину спини, найширші, ромбоподібні м\'язи та задню дельту',
    primaryMuscles: ['middle back', 'lats'],
    secondaryMuscles: ['biceps', 'shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Тяга гантелі однією рукою в нахилі',
    category: 'Спина',
    equipment: 'dumbbells',
    description:
        'Базова одностороння тяга: глибока амплітуда для найширших м\'язів спини та трапецій',
    primaryMuscles: ['middle back', 'lats'],
    secondaryMuscles: ['biceps', 'shoulders', 'traps'],
  ),
  DefaultExerciseSeed(
    name: 'Пуловер у кросовері на спину',
    category: 'Спина',
    equipment: 'machine',
    description:
        'Ізольована тяга прямими руками: розтягування та пікове скорочення найширших м\'язів спини',
    primaryMuscles: ['lats'],
    secondaryMuscles: ['triceps', 'shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Тяга штанги в нахилі',
    category: 'Спина',
    equipment: 'barbell',
    description:
        'Базова багатосуглобова вправа для формування маси та товщини м\'язів спини',
    primaryMuscles: ['middle back', 'lats'],
    secondaryMuscles: ['biceps', 'shoulders', 'lower back'],
  ),
  DefaultExerciseSeed(
    name: 'Тяга Т-грифа',
    category: 'Спина',
    equipment: 'barbell',
    description:
        'Потужна базова тяга для товщини середини спини, найширших і задніх дельт',
    primaryMuscles: ['middle back'],
    secondaryMuscles: ['lats', 'biceps', 'shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Шраги з гантелями',
    category: 'Спина',
    equipment: 'dumbbells',
    description:
        'Ізольоване піднімання плечей для верхнього та середнього відділів трапецій',
    primaryMuscles: ['traps'],
    secondaryMuscles: ['forearms'],
  ),

  // ================= 3. ПЛЕЧІ =================
  DefaultExerciseSeed(
    name: 'Махи гантелями в сторони',
    category: 'Плечі',
    equipment: 'dumbbells',
    description:
        'Ізольована вправа для середньої дельти: візуально розширює плечі та створює спортивний силует',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['traps'],
  ),
  DefaultExerciseSeed(
    name: 'Махи гантелями перед собою',
    category: 'Плечі',
    equipment: 'dumbbells',
    description: 'Ізольована вправа для переднього пучка дельтоподібного м\'яза',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['chest'],
  ),
  DefaultExerciseSeed(
    name: 'Жим гантелей вгору сидячи',
    category: 'Плечі',
    equipment: 'dumbbells',
    description:
        'Базова вправа над головою: комплексний розвиток передніх і середніх дельт та трицепса',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['triceps', 'traps'],
  ),
  DefaultExerciseSeed(
    name: 'Жим Арнольда',
    category: 'Плечі',
    equipment: 'dumbbells',
    description:
        'Жим гантелей сидячи з розворотом кистей: рівномірно включає передню та середню дельти й трицепс',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['triceps', 'traps'],
  ),
  DefaultExerciseSeed(
    name: 'Армійський жим стоячи',
    category: 'Плечі',
    equipment: 'barbell',
    description:
        'Класичний базовий жим над головою для сили та об\'єму дельт і верхнього плечового пояса',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['triceps', 'traps', 'abdominals'],
  ),
  DefaultExerciseSeed(
    name: 'Протяжка штанги до підборіддя',
    category: 'Плечі',
    equipment: 'barbell',
    description:
        'Тяга вузьким або середнім хватом вгору для середніх дельт і верхніх трапецій',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['traps', 'biceps'],
  ),
  DefaultExerciseSeed(
    name: 'Зворотний метелик (задня дельта)',
    category: 'Плечі',
    equipment: 'machine',
    description:
        'Ізольована вправа у тренажері для заднього пучка дельт і ромбоподібних м\'язів',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['middle back'],
  ),
  DefaultExerciseSeed(
    name: 'Тяга канату до лоба (Face Pull)',
    category: 'Плечі',
    equipment: 'machine',
    description:
        'Вправа в кросовері: опрацьовує задню дельту, ротатори плеча та покращує поставу',
    primaryMuscles: ['shoulders'],
    secondaryMuscles: ['middle back', 'traps'],
  ),

  // ================= 4. ГРУДИ =================
  DefaultExerciseSeed(
    name: 'Жим штанги лежачи',
    category: 'Груди',
    equipment: 'barbell',
    description:
        'Базова вправа: задіюються великі грудні м\'язи, передні дельти та трицепс',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders', 'triceps'],
  ),
  DefaultExerciseSeed(
    name: 'Жим штанги на похилій лаві',
    category: 'Груди',
    equipment: 'barbell',
    description:
        'Базовий жим під кутом 30–45° з акцентом на верхню частину грудних, передню дельту та трицепс',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders', 'triceps'],
  ),
  DefaultExerciseSeed(
    name: 'Жим гантелей лежачи',
    category: 'Груди',
    equipment: 'dumbbells',
    description:
        'Базова вправа з гантелями: дозволяє глибше опустити вагу для максимального розтягування грудних',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders', 'triceps'],
  ),
  DefaultExerciseSeed(
    name: 'Жим гантелей на похилій лаві',
    category: 'Груди',
    equipment: 'dumbbells',
    description:
        'Базова вправа під кутом: акцент на верхню частину грудних м\'язів та передню дельту',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders', 'triceps'],
  ),
  DefaultExerciseSeed(
    name: 'Метелик на груди (Pec-Deck)',
    category: 'Груди',
    equipment: 'machine',
    description:
        'Ізольоване зведення рук у тренажері: акцентоване навантаження та пампінг грудних м\'язів',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Зведення рук у кросовері',
    category: 'Груди',
    equipment: 'machine',
    description:
        'Ізольована вправа на блоках для деталізації внутрішньої та нижньої зони грудних м\'язів',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Віджимання на брусах',
    category: 'Груди',
    equipment: 'bodyweight',
    description:
        'Базова силова вправа з власною вагою для нижніх грудних м\'язів, трицепса та передніх дельт',
    primaryMuscles: ['chest', 'triceps'],
    secondaryMuscles: ['shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Віджимання від підлоги',
    category: 'Груди',
    equipment: 'bodyweight',
    description:
        'Класична багатосуглобова вправа для грудей, передніх дельт, трицепсів та стабілізації тіла',
    primaryMuscles: ['chest'],
    secondaryMuscles: ['shoulders', 'triceps', 'abdominals'],
  ),

  // ================= 5. РУКИ =================
  DefaultExerciseSeed(
    name: 'Згинання рук зі штангою на біцепс',
    category: 'Руки',
    equipment: 'barbell',
    description:
        'Базова вправа: максимальне навантаження на двоголовий м\'яз плеча (біцепс)',
    primaryMuscles: ['biceps'],
    secondaryMuscles: ['forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Згинання рук з гантелями на біцепс',
    category: 'Руки',
    equipment: 'dumbbells',
    description:
        'Ізольована вправа з супінацією кисті для розвитку піку біцепса',
    primaryMuscles: ['biceps'],
    secondaryMuscles: ['forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Концентроване згинання на біцепс',
    category: 'Руки',
    equipment: 'dumbbells',
    description:
        'Ізольоване згинання однією рукою сидячи для максимальної концентрації на біцепсі',
    primaryMuscles: ['biceps'],
    secondaryMuscles: ['forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Згинання рук у тренажері Скотта',
    category: 'Руки',
    equipment: 'machine',
    description:
        'Сувора ізоляція біцепса без читингу на похилій опорі',
    primaryMuscles: ['biceps'],
    secondaryMuscles: ['forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Молотки з гантелями (Hammer Curls)',
    category: 'Руки',
    equipment: 'dumbbells',
    description:
        'Вправа нейтральним хватом: задіюються плечопроменевий м\'яз (брахіаліс), біцепс та передпліччя',
    primaryMuscles: ['biceps', 'forearms'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Розгинання рук на трицепс у кросовері',
    category: 'Руки',
    equipment: 'machine',
    description:
        'Ізольоване розгинання рук на блоці: прицільне навантаження на латеральну та медіальну голівки трицепса',
    primaryMuscles: ['triceps'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Розгинання на трицепс над головою в кросовері',
    category: 'Руки',
    equipment: 'machine',
    description:
        'Розтягування та ізольована робота довгої голівки трицепса з канатною рукояткою',
    primaryMuscles: ['triceps'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Французький жим з гантеллю з-за голови',
    category: 'Руки',
    equipment: 'dumbbells',
    description: 'Ізоляція трицепса: максимальне розтягування довгої голівки трицепса',
    primaryMuscles: ['triceps'],
    secondaryMuscles: ['forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Французький жим зі штангою',
    category: 'Руки',
    equipment: 'barbell',
    description: 'Класична вправа для формування маси та об\'єму трицепса',
    primaryMuscles: ['triceps'],
    secondaryMuscles: ['forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Зворотні віджимання від лавки',
    category: 'Руки',
    equipment: 'bodyweight',
    description: 'Базова вправа з власною вагою на трицепс, передню дельту та груди',
    primaryMuscles: ['triceps'],
    secondaryMuscles: ['shoulders', 'chest'],
  ),

  // ================= 6. КОР =================
  DefaultExerciseSeed(
    name: 'Скручування на прес',
    category: 'Кор',
    equipment: 'bodyweight',
    description:
        'Класична вправа для прямих м\'язів живота та формування плоского преса',
    primaryMuscles: ['abdominals'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Підйом ніг у висі на турніку',
    category: 'Кор',
    equipment: 'bodyweight',
    description:
        'Потужна вправа для нижньої та середньої частини преса й стабілізації корпусу',
    primaryMuscles: ['abdominals'],
    secondaryMuscles: ['forearms'],
  ),
  DefaultExerciseSeed(
    name: 'Скручування в кросовері (Молитва)',
    category: 'Кор',
    equipment: 'machine',
    description:
        'Силове навантаження на прямий м\'яз живота з регульованою вагою блоку',
    primaryMuscles: ['abdominals'],
    secondaryMuscles: [],
  ),
  DefaultExerciseSeed(
    name: 'Планка на ліктях',
    category: 'Кор',
    equipment: 'bodyweight',
    description:
        'Статична стабілізація всього кору, глибоких м\'язів преса та попереку',
    primaryMuscles: ['abdominals'],
    secondaryMuscles: ['lower back', 'shoulders'],
  ),
  DefaultExerciseSeed(
    name: 'Бічна планка',
    category: 'Кор',
    equipment: 'bodyweight',
    description:
        'Ізометричне зміцнення косих м\'язів живота та бокової стабілізації корпусу',
    primaryMuscles: ['abdominals'],
    secondaryMuscles: ['glutes', 'shoulders'],
  ),
];
