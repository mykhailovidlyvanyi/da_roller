//lib/data/l10n/equipment/equipment_name_translations.dart

/// Translated names of catalog items, keyed by catalogId.
///
/// English names live in the catalog itself (the item's `name`), so only
/// other languages are listed here.
const Map<String, Map<String, String>> equipmentNameTranslations = {
  'uk': {
    // Starting equipment
    'backpack': 'Рюкзак',
    'travellers_clothes': 'Дорожній одяг',
    'waterskin': 'Бурдюк',
    'fists': 'Кулаки',

    // Armour
    'light_leather_armour': 'Легкий шкіряний обладунок',
    'heavy_leather_armour': 'Важкий шкіряний обладунок',
    'light_mail_armour': 'Легка кольчуга',
    'heavy_mail_armour': 'Важка кольчуга',
    'light_plate_armour': 'Легкий латний обладунок',
    'heavy_plate_armour': 'Важкий латний обладунок',

    // Shields
    'light_shield': 'Легкий щит',
    'medium_shield': 'Середній щит',
    'heavy_shield': 'Важкий щит',

    // Melee weapons
    'mace': 'Булава',
    'hammer': 'Бойовий молот',
    'maul': 'Великий молот',
    'halberd': 'Алебарда',
    'military_fork': 'Військові вила',
    'glaive': 'Глефа',
    'improvised_weapon': 'Імпровізована зброя',
    'gauntlet': 'Латна рукавиця',
    'fist': 'Кулак',
    'staff': 'Посох',
    'morningstar': 'Моргенштерн',
    'club': 'Кийок',
    'spiked_buckler': 'Шипований баклер',
    'rapier': 'Рапіра',
    'main_gauche': 'Дага',
    'dagger': 'Кинджал',
    'shortsword': 'Короткий меч',
    'bastard_sword': 'Півторучний меч',
    'greatsword': 'Дворучний меч',
    'longsword': 'Довгий меч',
    'spear': 'Спис',
    'pike': 'Піка',
    'jousting_lance': 'Турнірний спис',
    'mounted_lance': 'Кавалерійський спис',
    'heavy_mounted_lance': 'Важкий кавалерійський спис',
    'battleaxe': 'Бойова сокира',
    'greataxe': 'Дворучна сокира',

    // Ranged weapons
    'shortbow': 'Короткий лук',
    'longbow': 'Довгий лук',
    'crossbow': 'Арбалет',
    'javelin': 'Дротик',
    'throwing_knife': 'Метальний ніж',
    'throwing_axe': 'Метальна сокира',

    // Ammunition
    'arrows': 'Стріли',
    'bolts': 'Болти',

    // Travel & Adventure
    'whistle': 'Свисток',
    'string_common_50_m': 'Мотузка звичайна (50 м)',
    'fishing_line_50_m': 'Волосінь (50 м)',
    'cork_float': 'Корковий поплавець',
    'stink_bomb': 'Смердюча бомба',
    'smoke_bomb': 'Димова бомба',
    'compass': 'Компас',
    'brass_cane': 'Латунна тростина',
    'playing_cards': 'Гральні карти',
    'blanket': 'Ковдра',
    'rope_common_20_m': 'Канат звичайний (20 м)',
    'rope_silk_20_m': 'Канат шовковий (20 м)',
    'chain_5_m': 'Ланцюг (5 м)',
    'dice': 'Гральні кості',
    'fishing_equipment': 'Рибальське спорядження',
    'hand_mirror_metal': 'Ручне дзеркальце (металеве)',
    'spike': 'Кілок',
    'frying_pan_iron': 'Сковорода (залізна)',
    'grappling_hook_common': 'Кішка (звичайна)',
    'grappling_hook_harpoon': 'Кішка (гарпун)',
    'lockpicks': 'Відмички',
    'chalk': 'Крейда',
    'manacles': 'Кайдани',
    'pole': 'Жердина',
    'incense': 'Пахощі',
    'hunter_trap': 'Мисливський капкан',
    'lantern': 'Ліхтар',
    'canvas_common': 'Полотно (звичайне)',
    'canvas_waterproof': 'Полотно (непромокальне)',
    'spyglass': 'Підзорна труба',
    'pot_iron': 'Казанок (залізний)',
    'flint_and_steel': 'Кресало й кремінь',
    'whetstone': 'Точильний камінь',
    'plate_brass': 'Тарілка (латунна)',
    'sleeping_bag': 'Спальний мішок',
    'cutlery': 'Столове приладдя',
    'tent_small': 'Намет (малий)',
    'tent_large': 'Намет (великий)',
    'torch': 'Смолоскип',
    'fire_starter_tube': 'Трубка для розпалювання',
    'candle_2': 'Свічка (2)',
    'candle_clock': 'Свічковий годинник',

    // Transport & Storage
    'bucket_wooden': 'Відро (дерев\'яне)',
    'barrel': 'Бочка',
    'small_barrel': 'Барильце',
    'chest_small': 'Скриня (мала)',
    'chest_large': 'Скриня (велика)',
    'bag': 'Торба',
    'belt_pouch': 'Поясний гаманець',
    'padlock_cylindrical': 'Навісний замок (циліндричний)',
    'padlock_keyed': 'Навісний замок (з ключем)',
    'crate': 'Ящик',
    'basket_wicker': 'Кошик (плетений)',
    'hinge': 'Завіса',
    'bolt': 'Засув',
    'metal_flask': 'Металева фляга',
    'bottle_clay': 'Пляшка (глиняна)',
    'bottle_glass': 'Пляшка (скляна)',
    'backpack_traveller': 'Рюкзак (мандрівний)',
    'sack': 'Мішок',
    'sawdust_30_cm3': 'Тирса (30 см³)',

    // Tools
    'rake': 'Граблі',
    'portable_anvil': 'Похідне ковадло',
    'drill': 'Свердло',
    'small_glue_pot': 'Горщик клею',
    'hoe': 'Сапа',
    'rope_ladder_4_m': 'Мотузяна драбина (4 м)',
    'wooden_ladder_4_m': 'Дерев\'яна драбина (4 м)',
    'skinning_knife': 'Ніж для свіжування',
    'sickle': 'Серп',
    'scythe': 'Коса',
    'bellows': 'Ковальський міх',
    'pitchfork': 'Вила',
    'chisel': 'Долото',
    'hatchet': 'Топірець',
    'woodcutter_axe': 'Сокира лісоруба',
    'mallet': 'Киянка',
    'hammer_iron': 'Молоток (залізний)',
    'hammer_blacksmith': 'Молот (ковальський)',
    'hammer_construction': 'Молот (будівельний)',
    'shovel': 'Лопата',
    'garden_trowel': 'Садова лопатка',
    'crowbar': 'Лом',
    'tongs_hand': 'Щипці (ручні)',
    'tongs_forge': 'Кліщі (ковальські)',
    'nails_25': 'Цвяхи (25)',
    'saw': 'Пилка',
    'awl': 'Шило',

    // Clothing
    'boots': 'Чоботи',
    'trousers': 'Штани',
    'knee_length_trousers': 'Бриджі',
    'shirt': 'Сорочка',
    'hood': 'Каптур',
    'hat': 'Капелюх',
    'slippers': 'Капці',
    'belt': 'Пасок',
    'vest': 'Жилет',
    'sash': 'Кушак',
    'doublet': 'Дублет',
    'jacket': 'Куртка',
    'gloves': 'Рукавички',
    'cloak': 'Плащ',
    'cloth_mask': 'Тканинна маска',
    'moulded_mask': 'Лита маска',
    'socks': 'Шкарпетки',
    'wizard_robe': 'Мантія мага',
    'robe_clothing': 'Халат',
    'underwear': 'Спідня білизна',
    'skirt': 'Спідниця',
    'sandals': 'Сандалі',
    'shoes': 'Черевики',
    'tabard': 'Табард',
    'loincloth': 'Пов\'язка на стегна',
    'dress': 'Сукня',
    'formal_dress': 'Святкове вбрання',

    // Trade Goods & Raw Materials
    'cotton_10_m_thread': 'Бавовна (10 м нитки)',
    'beeswax_500_g': 'Бджолиний віск (500 г)',
    'food_500_g_dried': 'Їжа (500 г, сушена)',
    'food_500_g_fresh': 'Їжа (500 г, свіжа)',
    'dye_500_ml': 'Барвник (500 мл)',
    'leather_500_g': 'Шкіра (500 г)',
    'flour_500_g': 'Борошно (500 г)',
    'wool_500_g': 'Вовна (500 г)',
    'linen_10_m_thread': 'Льон (10 м нитки)',
    'honey_30_ml': 'Мед (30 мл)',
    'beads_10': 'Намистини (10)',
    'small_hide': 'Мала шкура',
    'large_hide': 'Велика шкура',
    'feathers_500_g': 'Пір\'я (500 г)',
    'salt_500_g': 'Сіль (500 г)',
    'silk_1_m2': 'Шовк (1 м²)',
    'spices_30_g': 'Прянощі (30 г)',

    // Professional Equipment
    'book_lock': 'Замок для книги',
    'sealing_wax': 'Сургуч',
    'hunting_horn': 'Мисливський ріг',
    'musical_instrument_horn': 'Музичний інструмент (ріг)',
    'musical_instrument_string': 'Музичний інструмент (струнний)',
    'musical_instrument_drum': 'Музичний інструмент (барабан)',
    'musical_instrument_wind': 'Музичний інструмент (духовий)',
    'healer_kit': 'Набір цілителя',
    'illumination_kit': 'Набір ілюмінатора',
    'painter_kit': 'Набір художника',
    'pencil': 'Олівець',
    'blank_book_30_pages': 'Чиста книга (30 сторінок)',
    'paper': 'Папір',
    'map_paper': 'Папір для мап',
    'quill': 'Перо',
    'parchment': 'Пергамент',
    'seal_standard': 'Печатка (звичайна)',
    'seal_custom': 'Печатка (на замовлення)',
    'canvas': 'Полотно для малювання',
    'ink_bottle': 'Чорнило (пляшечка)',
    'oil_paint_pot': 'Олійна фарба (баночка)',

    // Household Objects
    'bed_frame': 'Каркас ліжка',
    'bench': 'Лава',
    'chair_wooden': 'Стілець (дерев\'яний)',
    'chair_upholstered': 'Крісло (м\'яке)',
    'cauldron': 'Котел',
    'goblet': 'Келих',
    'mug_clay': 'Кухоль (глиняний)',
    'mug_metal': 'Кухоль (металевий)',
    'cotton_blanket': 'Бавовняна ковдра',
    'bedspread': 'Покривало',
    'mattress_straw': 'Матрац (солом\'яний)',
    'mattress_feather': 'Перина',
    'cup_clay': 'Чашка (глиняна)',
    'cup_brass': 'Чашка (латунна)',
    'cup_wooden': 'Чашка (дерев\'яна)',
    'brush': 'Щітка',
    'full_length_mirror': 'Дзеркало на повний зріст',
    'small_mirror': 'Мале дзеркало',
    'oil_lamp': 'Олійна лампа',
    'small_table': 'Малий стіл',
    'large_table': 'Великий стіл',
    'oil_500_ml': 'Олія (500 мл)',
    'comb': 'Гребінець',
    'soap_500_g': 'Мило (500 г)',
    'bowl_clay': 'Миска (глиняна)',
    'bowl_wooden': 'Миска (дерев\'яна)',
    'bowl_metal': 'Миска (металева)',
    'pillow': 'Подушка',
    'broom': 'Мітла',

    // Food & Lodging
    'lodging_1_night_common_room': 'Нічліг (1 ніч, спільна кімната)',
    'beer_mug': 'Пиво (кухоль)',
    'cheese_500_g': 'Сир (500 г)',
    'rations_1_week': 'Харчі (1 тиждень)',
    'beer_jug': 'Пиво (глечик)',
    'lodging_1_night_private_room': 'Нічліг (1 ніч, окрема кімната)',
    'tea_500_g': 'Чай (500 г)',
    'pickled_vegetables': 'Квашені овочі',
    'meal_full_inn_meal': 'Їжа (повний обід у корчмі)',
    'lodging_1_week_private_room': 'Нічліг (1 тиждень, окрема кімната)',
    'sweets_500_g': 'Солодощі (500 г)',
    'meal_stew': 'Їжа (рагу)',
    'lodging_1_week_private_house': 'Нічліг (1 тиждень, окремий будинок)',
    'fruit_fresh_basket': 'Фрукти (кошик свіжих)',
    'bath': 'Купіль',
    'mead_mug': 'Медовуха (кухоль)',
    'vegetables_fresh_basket': 'Овочі (кошик свіжих)',
    'basic_hygiene': 'Базова гігієна',
    'wine_cheap_bottle': 'Вино (дешева пляшка)',
    'dried_meat_500_g': 'В\'ялене м\'ясо (500 г)',
    'bread_slice': 'Хліб (скибка)',
    'wine_fine_bottle': 'Вино (добра пляшка)',

    // Animals, Mounts & Services
    'saddlebags': 'Сідельні сумки',
    'dog': 'Собака',
    'cart': 'Візок',
    'wagon': 'Віз',
    'riding_horse': 'Верховий кінь',
    'draft_horse': 'Тягловий кінь',
    'stable_per_day': 'Стайня (за день)',
    'falcon': 'Сокіл',
    'mule': 'Мул',
    'feed_per_day': 'Корм (за день)',
    'saddle': 'Сідло',
  },
};

const Map<String, Map<String, String>> equipmentCategoryNameTranslations = {
  'en': {
    'travel_and_adventure': 'Travel & Adventure',
    'transport_and_storage': 'Transport & Storage',
    'tools': 'Tools',
    'clothing': 'Clothing',
    'trade_goods_and_raw_materials': 'Trade Goods & Raw Materials',
    'professional_equipment': 'Professional Equipment',
    'household_objects': 'Household Objects',
    'food_and_lodging': 'Food & Lodging',
    'animals_mounts_and_services': 'Animals, Mounts & Services',
  },
  'uk': {
    'travel_and_adventure': 'Подорожі та пригоди',
    'transport_and_storage': 'Перенесення та зберігання',
    'tools': 'Інструменти',
    'clothing': 'Одяг',
    'trade_goods_and_raw_materials': 'Товари та сировина',
    'professional_equipment': 'Професійне спорядження',
    'household_objects': 'Хатні речі',
    'food_and_lodging': 'Їжа та нічліг',
    'animals_mounts_and_services': 'Тварини, скакуни та послуги',
  },
};

/// The name to show for an item: the translation of its catalog entry,
/// or the stored name for items the player created or renamed.
String getEquipmentName({
  required String? catalogId,
  required String name,
  required String languageCode,
}) {
  if (catalogId == null) return name;

  return equipmentNameTranslations[languageCode]?[catalogId] ?? name;
}

String getEquipmentCategoryName(String categoryId, String languageCode) {
  return equipmentCategoryNameTranslations[languageCode]?[categoryId] ??
      equipmentCategoryNameTranslations['en']?[categoryId] ??
      categoryId;
}

/// Decides what to store after the player edits an item's name.
///
/// If the edited name still equals the shown (translated) catalog name, the
/// item keeps its catalogId and stored name. Otherwise it becomes the
/// player's own item with the edited name.
({String? catalogId, String name}) resolveEditedEquipmentName({
  required String? catalogId,
  required String storedName,
  required String editedName,
  required String languageCode,
}) {
  final shownName = getEquipmentName(
    catalogId: catalogId,
    name: storedName,
    languageCode: languageCode,
  );

  if (catalogId != null && editedName == shownName) {
    return (catalogId: catalogId, name: storedName);
  }

  return (catalogId: null, name: editedName);
}
