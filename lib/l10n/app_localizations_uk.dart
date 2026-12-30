// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Кидач кубиків';

  @override
  String get languageTooltip => 'Мова';

  @override
  String get languageSystem => 'Системна';

  @override
  String get myCharacters => 'МОЇ ПЕРСОНАЖІ';

  @override
  String get noCharactersYet => 'Персонажів ще немає';

  @override
  String get unnamedCharacter => 'Персонаж без імені';

  @override
  String get openCharacterSheet => 'Відкрити аркуш персонажа';

  @override
  String get continueCharacterCreation => 'Продовжити створення персонажа';

  @override
  String get createNewCharacter => 'СТВОРИТИ ПЕРСОНАЖА';

  @override
  String get createCharacter => 'Створення персонажа';

  @override
  String get back => 'НАЗАД';

  @override
  String get next => 'ДАЛІ';

  @override
  String get saveAsDraft => 'ЗБЕРЕГТИ ЧЕРНЕТКУ';

  @override
  String get draftSaved => 'ЗБЕРЕЖЕНО';

  @override
  String get saveDraftDialogTitle => 'Зберегти чернетку?';

  @override
  String get saveDraftDialogMessage =>
      'Персонажа не збережено. Зберегти його як чернетку, щоб пізніше продовжити створення з цього кроку?';

  @override
  String get dontSaveDraft => 'НЕ ЗБЕРІГАТИ';

  @override
  String get saveDraft => 'ЗБЕРЕГТИ';

  @override
  String unableToRollDice(String error) {
    return 'Не вдалося кинути кубики: $error';
  }

  @override
  String get noBackgroundBonusForRoll =>
      'Для цього кидка немає бонусу походження.';

  @override
  String diceRollTooltip(String subject) {
    return 'Кинути: $subject';
  }

  @override
  String diceRerollTooltip(String subject) {
    return 'Перекинути: $subject';
  }

  @override
  String diceRollingTooltip(String subject) {
    return 'Кидок: $subject';
  }

  @override
  String diceAlreadyRolledTooltip(String subject) {
    return '$subject: уже кинуто';
  }

  @override
  String get noOptionsAvailable => 'Немає доступних варіантів.';

  @override
  String get sectionDescription => 'Опис';

  @override
  String get attributesHint =>
      'Киньте 3d6 для кожного атрибута. Сума визначає значення атрибута.';

  @override
  String attributesRolledCount(int rolled, int total) {
    return 'Кинуто $rolled з $total';
  }

  @override
  String get chooseRace => 'Оберіть расу';

  @override
  String get chooseRaceMessage =>
      'Оберіть расу зі списку, щоб побачити подробиці.';

  @override
  String get chooseGender => 'Оберіть стать';

  @override
  String get chooseGenderMessage =>
      'Оберіть стать зі списку, щоб побачити подробиці.';

  @override
  String get noBackgroundsAvailable =>
      'Для цієї раси та статі немає доступних походжень.';

  @override
  String get chooseBackground => 'Оберіть походження';

  @override
  String get chooseBackgroundMessage =>
      'Оберіть походження зі списку, щоб побачити його опис і переваги.';

  @override
  String get homeCounty => 'Батьківщина';

  @override
  String get selectHomeCountyToContinue =>
      'Оберіть батьківщину, щоб продовжити.';

  @override
  String get homeCountySelected => 'Батьківщину обрано.';

  @override
  String get backgroundBenefits => 'Переваги походження';

  @override
  String get attribute => 'Атрибут';

  @override
  String get languages => 'Мови';

  @override
  String get focus => 'Фокус';

  @override
  String get grantedAutomatically => 'Надається автоматично:';

  @override
  String chooseFocusOfCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Оберіть 1 з $count фокусів, щоб продовжити.',
      one: 'Оберіть фокус, щоб продовжити.',
    );
    return '$_temp0';
  }

  @override
  String get focusSelected => 'Фокус обрано.';

  @override
  String get caste => 'Каста';

  @override
  String get race => 'Раса';

  @override
  String get resistances => 'Опір';

  @override
  String resistanceTo(String name) {
    return 'Опір: $name';
  }

  @override
  String get resistanceHint =>
      'Натисніть перед такою перевіркою: діє лише на наступну перевірку характеристики чи фокуса';

  @override
  String get greyWarden => 'Сірий Страж';

  @override
  String get tranquil => 'Усмирений';

  @override
  String chooseCasteOfCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Оберіть 1 з $count каст, щоб продовжити.',
      one: 'Оберіть касту, щоб продовжити.',
    );
    return '$_temp0';
  }

  @override
  String get casteSelected => 'Касту обрано.';

  @override
  String get randomBackgroundBonuses => 'Випадкові бонуси походження';

  @override
  String get randomBonusesHint =>
      'Двічі киньте 2d6, щоб отримати два різні бонуси за поєднання раси та походження.';

  @override
  String get notRolledYet => 'Ще не кинуто';

  @override
  String rollNumber(int number) {
    return 'Кидок $number';
  }

  @override
  String bonusRollSubject(int number) {
    return 'бонус $number';
  }

  @override
  String get duplicateBonusHint =>
      'Цей бонус повторює наявний. Киньте ще раз, щоб отримати інший.';

  @override
  String get bothBonusesReceived => 'Обидва випадкові бонуси отримано.';

  @override
  String languageBonus(String name) {
    return 'Мова: $name';
  }

  @override
  String weaponProficiencyBonus(String group) {
    return 'Володіння зброєю: $group';
  }

  @override
  String fallbackFocusNote(String group, String focus) {
    return 'Якщо ваш клас уже дає $group, натомість ви отримуєте фокус $focus.';
  }

  @override
  String get noClassesAvailable => 'Немає доступних класів.';

  @override
  String get chooseClass => 'Оберіть клас';

  @override
  String get chooseClassMessage =>
      'Оберіть клас зі списку, щоб побачити його опис, атрибути, групи зброї та здібності класу.';

  @override
  String get attributes => 'Атрибути';

  @override
  String get primaryAttributes => 'Основні атрибути';

  @override
  String get secondaryAttributes => 'Другорядні атрибути';

  @override
  String get startingResources => 'Стартові ресурси';

  @override
  String get health => 'Здоров\'я';

  @override
  String get mana => 'Мана';

  @override
  String get weaponGroups => 'Групи зброї';

  @override
  String get classPowersLevel1 => 'Здібності класу - рівень 1';

  @override
  String chooseWeaponGroupsToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count груп',
      few: '$count групи',
      one: '$count групу',
    );
    return 'Додатково оберіть $_temp0 зброї, щоб продовжити (обрано $selected/$count).';
  }

  @override
  String weaponGroupsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Групи зброї обрано.',
      one: 'Групу зброї обрано.',
    );
    return '$_temp0';
  }

  @override
  String choosePowerOptionsToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count варіантів',
      few: '$count варіанти',
      one: '$count варіант',
    );
    return 'Оберіть $_temp0, щоб продовжити (обрано $selected/$count).';
  }

  @override
  String powerOptionsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Варіанти обрано.',
      one: 'Варіант обрано.',
    );
    return '$_temp0';
  }

  @override
  String talentLanguagesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нові мови',
      one: 'Нова мова',
    );
    return '$_temp0';
  }

  @override
  String chooseLanguagesToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мов',
      few: '$count мови',
      one: '$count мову',
    );
    return 'Оберіть $_temp0, щоб продовжити (обрано $selected/$count).';
  }

  @override
  String languagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Мови обрано.',
      one: 'Мову обрано.',
    );
    return '$_temp0';
  }

  @override
  String get languageKnown => 'Ви вже знаєте цю мову.';

  @override
  String talentFocusesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фокуси для перекидання провалених перевірок',
      one: 'Фокус для перекидання провалених перевірок',
    );
    return '$_temp0';
  }

  @override
  String chooseTalentFocusesToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фокусів',
      few: '$count фокуси',
      one: '$count фокус',
    );
    return 'Оберіть $_temp0, щоб продовжити (обрано $selected/$count).';
  }

  @override
  String talentFocusesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фокуси обрано.',
      one: 'Фокус обрано.',
    );
    return '$_temp0';
  }

  @override
  String get talentFocusTaken => 'Цей фокус уже обрано для таланту.';

  @override
  String talentFocusesChosen(String talent, String focuses) {
    return '$talent - перекидання провалених перевірок: $focuses';
  }

  @override
  String talentFocusesMissing(int count, String talent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'обрати $count фокусів',
      few: 'обрати $count фокуси',
      one: 'обрати фокус',
    );
    return '$talent: $_temp0';
  }

  @override
  String get grimoire => 'Ґримуар';

  @override
  String chooseSpellsToContinue(int count, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заклинань',
      few: '$count заклинання',
      one: '$count заклинання',
    );
    return 'Додайте до Ґримуара $_temp0, щоб продовжити (додано $selected/$count).';
  }

  @override
  String get grimoireComplete => 'Ґримуар заповнено.';

  @override
  String get grimoireEmpty =>
      'Тут поки порожньо. Оберіть заклинання зі списку й додайте його до Ґримуара.';

  @override
  String get noSpellsAvailable => 'Немає доступних заклинань.';

  @override
  String get chooseSpell => 'Оберіть заклинання';

  @override
  String get chooseSpellMessage =>
      'Оберіть заклинання зі списку, щоб побачити його опис і додати до Ґримуара.';

  @override
  String get addToGrimoire => 'Додати до Ґримуара';

  @override
  String get removeFromGrimoire => 'Прибрати з Ґримуара';

  @override
  String get grimoireFullHint =>
      'Ґримуар заповнено. Приберіть заклинання, щоб додати інше.';

  @override
  String get spellManaCost => 'Вартість мани';

  @override
  String get spellCastingTime => 'Час творення';

  @override
  String get spellTargetNumber => 'Цільове число';

  @override
  String get spellTest => 'Перевірка';

  @override
  String get spellPrerequisites => 'Вимоги';

  @override
  String get spellInGrimoire => 'Вже в Ґримуарі';

  @override
  String spellRequires(String requirements) {
    return 'Потрібно: $requirements';
  }

  @override
  String get levelUpChooseSpell => 'Обрати заклинання';

  @override
  String get spells => 'Заклинання';

  @override
  String get spellTargetNumberShort => 'ЦЧ';

  @override
  String get spellResist => 'Опір';

  @override
  String get spellPower => 'Сила';

  @override
  String get spellEffect => 'Ефект';

  @override
  String spellResistAgainst(String test, int power) {
    return '$test проти $power';
  }

  @override
  String spellOpposedAgainst(String test, String casterTest) {
    return '$test проти $casterTest';
  }

  @override
  String get targetTestAwaited => 'Ціль ще не пройшла перевірку';

  @override
  String get targetTestPassed =>
      'Ціль пройшла перевірку: це заклинання не завдає їй шкоди';

  @override
  String targetTestRollFirst(String name) {
    return 'Спершу киньте підсвічену перевірку проти $name';
  }

  @override
  String targetTestRequest(String name, String spell) {
    return '$name: $spell - киньте підсвічену перевірку';
  }

  @override
  String targetTestWaitingFor(String name) {
    return 'Чекаємо на перевірку $name';
  }

  @override
  String targetTestMayReroll(String name) {
    return '$name ще може перекинути перевірку';
  }

  @override
  String get testMayReroll => 'Перевірку провалено, але її ще можна перекинути';

  @override
  String targetTestWon(String name) {
    return '$name перемагає в протиставленій перевірці';
  }

  @override
  String get targetTestTie => 'Нічия: обидва кидають знову';

  @override
  String get npcTests => 'Перевірки NPC';

  @override
  String npcTestAgainst(String name, String spell) {
    return '$name: $spell';
  }

  @override
  String spellSecondaryTargets(int count) {
    return 'Цілі ($count)';
  }

  @override
  String spellPickSecondaryTooltip(int count, int meters) {
    return 'Обери на мапі до $count цілей у межах $meters м від основної';
  }

  @override
  String get spellPickSecondaryDone => 'Завершити вибір цілей';

  @override
  String get areaPickButton => 'Вибрати місце';

  @override
  String get areaPickTargetsButton => 'Вибрати цілі';

  @override
  String areaPickTooltip(int cost) {
    return 'Обери на мапі, на кого подіє заклинання. Мана витратиться лише тоді, коли сотвориш його ($cost мани)';
  }

  @override
  String get areaPickPlace => 'Торкнись гексагона, щоб поставити область';

  @override
  String get areaPickTargetPlace =>
      'Торкнись жетона, щоб поставити область навколо нього';

  @override
  String get areaPickDirection => 'Торкнись гексагона, щоб вибрати напрямок';

  @override
  String get areaPickMove => 'Торкнись іншого гексагона, щоб перенести область';

  @override
  String get areaPickChangeTargets =>
      'Торкнись жетона в області, щоб додати або прибрати ціль';

  @override
  String get areaPickChangeSecondary =>
      'Торкнись жетона в області, щоб додати або прибрати ціль. Торкнись основної цілі, щоб почати заново';

  @override
  String areaPickTargets(int count) {
    return 'Торкнись жетонів, щоб вибрати до $count цілей';
  }

  @override
  String castTestResults(String spell, String failed, String passed) {
    return '$spell: провалили перевірку - $failed; пройшли - $passed';
  }

  @override
  String spellpowerValue(int power) {
    return 'Сила заклинань $power';
  }

  @override
  String spellNoResist(int power) {
    return 'Без перевірки. Сила заклинань $power';
  }

  @override
  String get spellCast => 'Сотворити';

  @override
  String get spellCasting => 'Творення';

  @override
  String get spellpower => 'Сила заклинань';

  @override
  String spellCastTooltip(int cost) {
    return 'Сотворити: витратити $cost мани і кинути 3d6 + Магія + фокус';
  }

  @override
  String get spellRollHealing => 'Кинути лікування';

  @override
  String get spellCastOnSelf => 'На себе';

  @override
  String spellCastOnSelfTooltip(int cost) {
    return 'Сотворити заклинання на себе ($cost мани)';
  }

  @override
  String get spellCastTarget => 'Ціль';

  @override
  String spellCastTargetGone(String name) {
    return '$name уже поза досяжністю';
  }

  @override
  String get spellCastOutOfFight =>
      'Творіння триває довше за хід: лише поза боєм';

  @override
  String get spellCastFromGrimoire => 'Творити з ґримуару';

  @override
  String revivalRefused(String name) {
    return '$name не при смерті: Здоров\'я не змінилося';
  }

  @override
  String spellStrengthen(int cost) {
    return 'Посилити: +$cost мани';
  }

  @override
  String spellWeaken(int cost) {
    return 'Послабити: -$cost мани';
  }

  @override
  String get spellStrongest => 'Це найсильніша версія';

  @override
  String get spellWeakest => 'Це найслабша версія';

  @override
  String get spellNotEnoughManaToStrengthen =>
      'Не вистачає мани, щоб посилити заклинання';

  @override
  String spellPowerStep(int step) {
    return 'Рівень $step';
  }

  @override
  String get spellPenetratingShort => 'проб.';

  @override
  String get spellPenetratingTooltip => 'Пробивна шкода ігнорує обладунок';

  @override
  String get spellBonus => 'Бонус';

  @override
  String spellRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раундів',
      few: '$count раунди',
      one: '$count раунд',
    );
    return '$_temp0';
  }

  @override
  String spellMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хвилин',
      few: '$count хвилини',
      one: '$count хвилина',
    );
    return '$_temp0';
  }

  @override
  String spellHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count годин',
      few: '$count години',
      one: '$count година',
    );
    return '$_temp0';
  }

  @override
  String spellTargets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count цілей',
      few: '$count цілі',
      one: '$count ціль',
    );
    return '$_temp0';
  }

  @override
  String get openGrimoireTooltip => 'Відкрити Ґримуар з повними описами';

  @override
  String get close => 'Закрити';

  @override
  String diceTargetNumber(int target) {
    return 'ЦЧ $target';
  }

  @override
  String get diceHitTooltip => 'Сума досягла Захисту цілі';

  @override
  String get diceMissTooltip => 'Сума не досягла Захисту цілі';

  @override
  String get healthNoteLabel => 'Здоров\'я';

  @override
  String get healthNoteFull => 'максимум';

  @override
  String get healthNoteNotDying => 'без змін, не при смерті';

  @override
  String get diceSuccess => 'Успіх';

  @override
  String get diceFailure => 'Провал';

  @override
  String diceSuccessTooltip(int target) {
    return 'Сума досягла цільового числа $target';
  }

  @override
  String diceFailureTooltip(int target) {
    return 'Сума не досягла цільового числа $target';
  }

  @override
  String get startingHealthSubject => 'стартове здоров\'я';

  @override
  String rollStartingHealthToContinue(String dice) {
    return 'Киньте $dice, щоб визначити стартове здоров\'я і продовжити.';
  }

  @override
  String startingHealthRolled(int health) {
    return 'Стартове здоров\'я: $health.';
  }

  @override
  String get startingManaSubject => 'стартова мана';

  @override
  String rollStartingManaToContinue(String dice) {
    return 'Киньте $dice, щоб визначити стартову ману і продовжити.';
  }

  @override
  String startingManaRolled(int mana) {
    return 'Стартова мана: $mana.';
  }

  @override
  String get failedToSelectImage => 'Не вдалося вибрати зображення персонажа.';

  @override
  String get characterPortrait => 'Портрет персонажа';

  @override
  String get changeImage => 'Змінити зображення';

  @override
  String get addImage => 'Додати зображення';

  @override
  String get removeImage => 'Прибрати зображення';

  @override
  String get portraitHint =>
      'Необов\'язково. Оберіть зображення для свого персонажа.';

  @override
  String get nameLabel => 'Ім\'я *';

  @override
  String get nameHint => 'Введіть ім\'я персонажа';

  @override
  String get ageLabel => 'Вік';

  @override
  String get ageHint => 'Введіть вік персонажа';

  @override
  String get genderLabel => 'Стать';

  @override
  String get notSelected => 'Не обрано';

  @override
  String get heightLabel => 'Зріст';

  @override
  String get heightHint => 'Введіть зріст персонажа';

  @override
  String get weightLabel => 'Вага';

  @override
  String get weightHint => 'Введіть вагу персонажа';

  @override
  String get appearanceLabel => 'Зовнішність';

  @override
  String get appearanceHint => 'Опишіть свого персонажа';

  @override
  String get nameSuggestions => 'Варіанти імен';

  @override
  String get nameSuggestionsHint =>
      'Приклади на основі вашої раси та походження. Використовуйте їх як натхнення, вигадуючи ім\'я персонажа.';

  @override
  String get femaleNames => 'Жіночі імена';

  @override
  String get maleNames => 'Чоловічі імена';

  @override
  String get goalsLabel => 'Цілі';

  @override
  String get goalsHint => 'Чого прагне ваш персонаж?';

  @override
  String get goalsHelper =>
      'Подумайте про короткострокові та довгострокові цілі. Радимо щонайменше три цілі.';

  @override
  String get relationshipsLabel => 'Стосунки';

  @override
  String get relationshipsHint => 'Опишіть зв\'язки свого персонажа...';

  @override
  String get relationshipsHelper =>
      'Подумайте про зв\'язки з іншими членами загону та важливими людьми в житті персонажа.';

  @override
  String get startingMoney => 'Стартові гроші';

  @override
  String get startingMoneySubject => 'стартові гроші';

  @override
  String get startingMoneyHint => 'Киньте 3d6, щоб визначити стартові гроші.';

  @override
  String get startingMoneyUseHint =>
      'Витратьте стартові гроші на додаткове спорядження.';

  @override
  String quantity(int count) {
    return 'Кількість: $count';
  }

  @override
  String get chooseYourWeapons => 'Оберіть зброю';

  @override
  String get chooseWeaponsHint =>
      'Оберіть безкоштовну зброю з груп, якими ви володієте. Одну й ту саму зброю можна обрати кілька разів.';

  @override
  String freeWeaponsChosen(int chosen, int total) {
    return 'Обрано: $chosen з $total';
  }

  @override
  String get mageStaffHint => 'Посох видається автоматично і не враховується.';

  @override
  String get noWeaponsForClass => 'Немає зброї, якою ви володієте.';

  @override
  String minimumStrength(int value) {
    return 'Мінімальна Сила: $value';
  }

  @override
  String get addFree => 'Обрати';

  @override
  String get meleeWeapons => 'Зброя ближнього бою';

  @override
  String get rangedWeapons => 'Дистанційна зброя';

  @override
  String get armour => 'Обладунки';

  @override
  String armorStats(int rating, int penalty) {
    return 'РО $rating • Штраф $penalty';
  }

  @override
  String get buy => 'Купити';

  @override
  String ammunitionPackName(String name) {
    return '$name (пачка з 20)';
  }

  @override
  String buyOneMorePackTooltip(String name) {
    return 'Купити ще одну пачку з 20: $name';
  }

  @override
  String sellOnePackTooltip(String name) {
    return 'Продати одну пачку з 20: $name';
  }

  @override
  String get chooseFreeWeaponTooltip => 'Обрати безкоштовну зброю';

  @override
  String addFreeWeaponTooltip(String name) {
    return 'Додати ще одну безкоштовну зброю класу: $name';
  }

  @override
  String removeFreeWeaponTooltip(String name) {
    return 'Прибрати безкоштовну зброю: $name';
  }

  @override
  String get freeWeaponLimitReachedTooltip =>
      'Досягнуто ліміту безкоштовної зброї класу';

  @override
  String get freeWeaponCannotBeRemovedTooltip =>
      'Цю безкоштовну зброю класу не можна прибрати';

  @override
  String get notEnoughStrengthTooltip => 'Не вистачає Сили для цієї зброї';

  @override
  String buyItemTooltip(String name) {
    return 'Купити: $name';
  }

  @override
  String buyOneMoreTooltip(String name) {
    return 'Купити ще одну одиницю: $name';
  }

  @override
  String sellOneTooltip(String name) {
    return 'Продати одну одиницю: $name';
  }

  @override
  String get notEnoughFundsTooltip => 'Недостатньо коштів';

  @override
  String get rollStartingMoneyFirstTooltip => 'Спершу киньте стартові гроші';

  @override
  String get cannotSellClassItemTooltip =>
      'Цей предмет не можна продати через правила класу';

  @override
  String get startingItemCannotBeSoldTooltip =>
      'Стартове спорядження не можна продати';

  @override
  String get shields => 'Щити';

  @override
  String defenseBonus(int bonus) {
    return '+$bonus до Захисту';
  }

  @override
  String get ammunition => 'Боєприпаси';

  @override
  String get otherEquipment => 'Інше спорядження';

  @override
  String get goldCoins => 'Золоті монети';

  @override
  String get silverCoins => 'Срібні монети';

  @override
  String get copperCoins => 'Мідні монети';

  @override
  String get goldCoinsAbbr => 'ЗМ';

  @override
  String get silverCoinsAbbr => 'СМ';

  @override
  String get copperCoinsAbbr => 'ММ';

  @override
  String get insufficientFunds => 'Недостатньо коштів.';

  @override
  String get weaponProficiencies => 'Володіння зброєю';

  @override
  String get abilitiesAndTalents => 'Здібності та таланти';

  @override
  String get equipment => 'Спорядження';

  @override
  String get money => 'Гроші';

  @override
  String get notes => 'Нотатки';

  @override
  String get characterNotesHint =>
      'Що варто пам\'ятати: події, імена, борги, обіцянки';

  @override
  String get characterAbilities => 'Можливості персонажа';

  @override
  String get hero => 'Герой';

  @override
  String get biography => 'Біографія';

  @override
  String get editName => 'Змінити ім\'я';

  @override
  String get finishEditingName => 'Завершити редагування імені';

  @override
  String get collapse => 'Згорнути';

  @override
  String get expand => 'Розгорнути';

  @override
  String get focusLetter => 'ф';

  @override
  String get rollFocusTooltip => 'Кинути тест з фокусом';

  @override
  String get loadingUpper => 'ЗАВАНТАЖЕННЯ...';

  @override
  String get addPhoto => 'ДОДАТИ ФОТО';

  @override
  String get name => 'Ім\'я';

  @override
  String get background => 'Походження';

  @override
  String get characterClass => 'Клас';

  @override
  String get experience => 'Досвід';

  @override
  String get level => 'Рівень';

  @override
  String get characterAppearanceHint => 'Опишіть зовнішність персонажа';

  @override
  String get combat => 'Бій';

  @override
  String get combatStatistics => 'Бойові характеристики';

  @override
  String get defense => 'Захист';

  @override
  String get defence => 'Захист';

  @override
  String get shieldBonus => 'Бонус щита';

  @override
  String get shieldActive => 'Щит активний';

  @override
  String get armor => 'Обладунок';

  @override
  String get shield => 'Щит';

  @override
  String get armorPenalty => 'Штраф обладунку';

  @override
  String get armorType => 'Тип обладунку';

  @override
  String armorOfType(String type) {
    return 'Обладунок ($type)';
  }

  @override
  String get leatherArmor => 'Шкіра';

  @override
  String get mailArmor => 'Кольчуга';

  @override
  String get plateArmor => 'Лати';

  @override
  String get movement => 'Пересування';

  @override
  String get speed => 'Швидкість';

  @override
  String get charge => 'Натиск';

  @override
  String get run => 'Біг';

  @override
  String get mounted => 'Верхи';

  @override
  String get prone => 'Лежить';

  @override
  String get maxHealth => 'Макс. здоров\'я';

  @override
  String get currentHealth => 'Поточне здоров\'я';

  @override
  String get bonusHealth => 'Бонусне здоров\'я';

  @override
  String get bonusHealthTooltip =>
      'Втрачається раніше за поточне здоров\'я. Не менше 0, не відновлюється відпочинком чи лікуванням';

  @override
  String get dyingRounds => 'Раунди до смерті';

  @override
  String dyingRound(int round) {
    return 'Раунд $round';
  }

  @override
  String get dyingRoundsHint =>
      'Здоров\'я 0: персонаж може лише говорити. Потрібне лікування до кінця раундів';

  @override
  String get dyingRoundsOver => 'Раунди без лікування скінчилися';

  @override
  String get maxMana => 'Макс. мана';

  @override
  String get currentMana => 'Поточна мана';

  @override
  String get clearBonusHealth => 'Обнулити бонусне здоров\'я';

  @override
  String get clearBonusMana => 'Обнулити бонусну ману';

  @override
  String get bonusBlockedTooltip =>
      'Здоров\'я 0: персонаж вмирає, перед бонусом потрібне лікування';

  @override
  String get bonusMana => 'Бонусна мана';

  @override
  String get bonusManaTooltip =>
      'Витрачається раніше за поточну ману. Не менше 0, не відновлюється відпочинком чи медитацією';

  @override
  String get damage => 'Шкода';

  @override
  String get damageTaken => 'Отримана шкода';

  @override
  String get includeArmor => 'Враховувати обладунок';

  @override
  String get penetratingDamage => 'Проникна шкода';

  @override
  String get healingReceived => 'Отримане лікування';

  @override
  String breather(int minutes) {
    return 'Перепочинок $minutes хв';
  }

  @override
  String sleep(int hours) {
    return 'Сон $hours год';
  }

  @override
  String get restManaHour => 'Медитація 1 год';

  @override
  String breatherTooltip(
    int base,
    int constitution,
    int level,
    int total,
    int gain,
  ) {
    return 'Лише після бою: $base + Статура ($constitution) + рівень ($level) = $total. Відновить $gain здоров\'я';
  }

  @override
  String sleepTooltip(
    int hours,
    int base,
    int constitution,
    int level,
    int total,
    int gain,
  ) {
    return 'Щонайменше $hours год спокійного сну: $base + Статура ($constitution) + рівень ($level) = $total. Відновить $gain здоров\'я';
  }

  @override
  String restManaHourTooltip(int magic, int max) {
    return 'Кожна година відпочинку чи медитації: 1d6 + Магія ($magic), кидок у панелі кубиків. Не більше $max мани за кидок';
  }

  @override
  String restManaFullTooltip(int hours, int missing) {
    return '$hours год відпочинку чи медитації без перерв: відновить $missing мани';
  }

  @override
  String get healthFullTooltip => 'Здоров\'я повне: нічого відновлювати';

  @override
  String get manaFullTooltip => 'Мана повна: нічого відновлювати';

  @override
  String damageTakenTooltip(int armor) {
    return 'Віднімається після обладунку ($armor): спершу з бонусного здоров\'я, потім з поточного';
  }

  @override
  String get damageTakenNoArmorTooltip =>
      'Віднімається повністю, обладунок не враховується: спершу з бонусного здоров\'я, потім з поточного';

  @override
  String damageTakenPenetratingTooltip(int armor) {
    return 'Проникна шкода, віднімається після половини обладунку ($armor, Володіння обладунками: Майстер): спершу з бонусного здоров\'я, потім з поточного';
  }

  @override
  String get damageTakenPenetratingNoArmorTooltip =>
      'Проникна шкода оминає обладунок і віднімається повністю: спершу з бонусного здоров\'я, потім з поточного';

  @override
  String get shieldBonusUntrainedTooltip =>
      'Без Стилю зброї та щита щит дає не більше +1';

  @override
  String get shieldBonusFullTooltip => 'Стиль зброї та щита: повний бонус щита';

  @override
  String get shieldBonusMasterTooltip =>
      'Стиль зброї та щита (Майстер): бонус щита +1';

  @override
  String get shieldPutAwayTooltip =>
      'Щит не захищає, поки в руках лук чи арбалет';

  @override
  String get damageBlockedTooltip =>
      'Здоров\'я 0: персонаж уже вмирає, втрачати більше нічого';

  @override
  String healingReceivedTooltip(int missing) {
    return 'Зілля, заклинання чи допомога союзника. Додається до здоров\'я, не більше $missing';
  }

  @override
  String get healingBlockedTooltip => 'Здоров\'я повне: нічого лікувати';

  @override
  String get armorStrain => 'Тягар обладунку';

  @override
  String armorStrainStat(int strain) {
    return 'Тягар $strain';
  }

  @override
  String armorStrainTooltip(int strain) {
    return 'Додаткова мана за кожне заклинання в спорядженому обладунку: +$strain';
  }

  @override
  String armorDexterityPenaltyTooltip(int penalty) {
    return 'Штраф обладунку без навички носити такий обладунок: -$penalty до Спритності, її перевірок, атак і Захисту';
  }

  @override
  String notEnoughManaForSpell(int total, int available) {
    return 'Мани замало: з тягарем обладунку заклинання потребує $total, лишилось лише $available';
  }

  @override
  String get dyingRestTooltip =>
      'Здоров\'я 0: відпочинок не допоможе, потрібне лікування';

  @override
  String restManaFull(int hours) {
    return 'Медитація $hours год';
  }

  @override
  String get rollAttack => 'Кинути атаку';

  @override
  String get rollDamage => 'Кинути шкоду';

  @override
  String rollDamageOfFirst(String target, int count) {
    return 'Кинути шкоду по цілі $target. Атак, що чекають на шкоду: $count';
  }

  @override
  String get removeWeapon => 'Прибрати зброю';

  @override
  String get addWeaponDetails => 'Додайте опис зброї...';

  @override
  String get attack => 'Атака';

  @override
  String get attackBonus => 'Бонус атаки';

  @override
  String get damageModifier => 'Модифікатор шкоди';

  @override
  String get focusShort => 'Ф';

  @override
  String get weaponShort => 'З';

  @override
  String get talentShort => 'Т';

  @override
  String get equip => 'Узяти';

  @override
  String get unequip => 'Зняти';

  @override
  String get noRangedWeapons => 'Дистанційну зброю не додано';

  @override
  String get rangeLabel => 'Дальність';

  @override
  String get reload => 'Перезаряджання';

  @override
  String get majorAction => 'Основна дія';

  @override
  String get minorAction => 'Другорядна дія';

  @override
  String usualReloadCost(String cost) {
    return 'Зазвичай: $cost';
  }

  @override
  String get freeAction => 'Вільна дія';

  @override
  String get notApplicable => 'Н/Д';

  @override
  String get quantityShort => 'К-сть';

  @override
  String get ammunitionTypeShort => 'Тип';

  @override
  String get notSpecified => 'Не вказано';

  @override
  String get removeAmmunition => 'Прибрати боєприпаси';

  @override
  String get addAmmunitionDetails => 'Додайте опис боєприпасів...';

  @override
  String get addAmmunition => 'Додати боєприпаси';

  @override
  String get addMeleeWeapon => 'Додати зброю ближнього бою';

  @override
  String get editItem => 'Редагувати';

  @override
  String get editMeleeWeapon => 'Редагувати зброю ближнього бою';

  @override
  String get addRangedWeapon => 'Додати дистанційну зброю';

  @override
  String get editRangedWeapon => 'Редагувати дистанційну зброю';

  @override
  String get editAmmunition => 'Редагувати боєприпаси';

  @override
  String get addMiscellaneousItem => 'Додати інший предмет';

  @override
  String get editMiscellaneousItem => 'Редагувати інший предмет';

  @override
  String get addArmor => 'Додати обладунок';

  @override
  String get editArmor => 'Редагувати обладунок';

  @override
  String get addShield => 'Додати щит';

  @override
  String get editShield => 'Редагувати щит';

  @override
  String get armorRating => 'Рейтинг обладунку';

  @override
  String get shieldDefenseBonus => 'Бонус до Захисту';

  @override
  String get itemName => 'Назва';

  @override
  String get weaponGroup => 'Група зброї';

  @override
  String get mainAttribute => 'Основний атрибут';

  @override
  String get minStrength => 'Мін. Сила';

  @override
  String get cost => 'Ціна';

  @override
  String get weaponDetails => 'Опис зброї';

  @override
  String get twoHandedWeapon => 'Дворучна';

  @override
  String get strikeType => 'Тип удару';

  @override
  String get strikeTypePiercing => 'Колюча';

  @override
  String get strikeTypeSlashing => 'Рубляча';

  @override
  String get strikeTypeNone => 'Не вказано';

  @override
  String get mageWeapon => 'Зброя мага';

  @override
  String get shortRange => 'Мала дальність';

  @override
  String get longRange => 'Велика дальність';

  @override
  String get quantityLabel => 'Кількість';

  @override
  String get details => 'Опис';

  @override
  String get ammunitionType => 'Тип боєприпасів';

  @override
  String get ammunitionTypeArrows => 'Стріли';

  @override
  String get ammunitionTypeBolts => 'Болти';

  @override
  String get noAmmunitionNeeded => 'Немає';

  @override
  String get ammunitionDetails => 'Опис боєприпасів';

  @override
  String get cancel => 'Скасувати';

  @override
  String get save => 'Зберегти';

  @override
  String get fieldRequired => 'Це поле обов\'язкове';

  @override
  String get enterValidNumber => 'Введіть коректне число';

  @override
  String minimumValue(int value) {
    return 'Мінімальне значення: $value';
  }

  @override
  String get select => 'Оберіть';

  @override
  String get addItem => 'Додати предмет';

  @override
  String get meleeWeapon => 'Зброя ближнього бою';

  @override
  String get rangedWeapon => 'Дистанційна зброя';

  @override
  String get miscellaneous => 'Різне';

  @override
  String get deleteItem => 'Видалити предмет';

  @override
  String get equipped => 'Споряджено';

  @override
  String get actions => 'Дії';

  @override
  String get allItemTypes => 'Усі';

  @override
  String typeFilter(String type) {
    return 'Тип: $type';
  }

  @override
  String get noItemsInInventory => 'В інвентарі немає предметів';

  @override
  String get searchCatalog => 'Пошук';

  @override
  String get clearSearch => 'Очистити пошук';

  @override
  String get nothingFound => 'Нічого не знайдено';

  @override
  String get createCustomItem => 'Створити власний предмет';

  @override
  String get payFromPurse => 'Сплатити з гаманця';

  @override
  String get paymentAmount => 'Сума оплати';

  @override
  String purseBalance(String amount) {
    return 'У гаманці: $amount';
  }

  @override
  String balanceAfterPayment(String amount) {
    return 'Залишок після оплати: $amount';
  }

  @override
  String get editBeforeAdding => 'Спершу змінити';

  @override
  String get add => 'Додати';

  @override
  String get noFittingWeaponTooltip => 'В інвентарі немає зброї для цих набоїв';

  @override
  String get noFocusesYet => 'Фокусів ще немає';

  @override
  String get manageFocuses => 'Керування фокусами';

  @override
  String get focusSourceBackground => 'Походження';

  @override
  String get focusSourceClass => 'Клас';

  @override
  String get focusSourceSpecialAbility => 'Особлива здібність';

  @override
  String get focusSourceCustom => 'Власний';

  @override
  String get removeGainedFocusesTitle => 'Прибрати набуті фокуси?';

  @override
  String removeGainedFocusesMessage(String attribute) {
    return 'Фокуси атрибута «$attribute» буде збережено без:';
  }

  @override
  String removedGainedFocus(String focus, String source) {
    return '$focus, джерело: $source';
  }

  @override
  String get manageAttributeValue => 'Керування значенням';

  @override
  String get attributeSourceRoll => 'Кидок';

  @override
  String get attributeSourceBackground => 'Походження';

  @override
  String attributeSourceBackgroundRoll(int number) {
    return 'Кидок походження $number';
  }

  @override
  String get attributeSourceCustom => 'Власне';

  @override
  String get attributeSourceNone => 'немає';

  @override
  String attributeAdvanceProgress(int progress, int cost, int next) {
    return 'Вкладено очок: $progress з $cost до $next';
  }

  @override
  String attributeAdvancesSpent(int progress) {
    return 'Вкладено очок: $progress';
  }

  @override
  String get changeGainedValuesTitle => 'Змінити набуті значення?';

  @override
  String changeGainedValuesMessage(String attribute) {
    return 'Атрибут «$attribute» буде збережено з такими змінами:';
  }

  @override
  String changedGainedValue(String source, String from, String to) {
    return '$source: $from → $to';
  }

  @override
  String get noLanguages => 'Мов немає';

  @override
  String get canSpeak => 'Говорить';

  @override
  String get canRead => 'Читає';

  @override
  String get noWeaponProficiencies => 'Володіння зброєю немає';

  @override
  String get noTalents => 'Талантів немає';

  @override
  String get backToCharacters => 'Назад до персонажів';

  @override
  String get diceSkins => 'Вигляд кубиків';

  @override
  String get apply => 'Застосувати';

  @override
  String get skinClassic => 'Класичний';

  @override
  String get dragonDie => 'Кубик дракона';

  @override
  String get skinSymbolDie => 'Кубик із символом';

  @override
  String get rollAll => 'Кинути всі';

  @override
  String get total => 'Разом';

  @override
  String dieNumber(int number) {
    return 'Кубик $number';
  }

  @override
  String get diceSumLabel => 'Сума кубиків';

  @override
  String get modifier => 'Модифікатор';

  @override
  String get stunts => 'Трюки';

  @override
  String stuntCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трюків',
      few: '$count трюки',
      one: '$count трюк',
    );
    return '$_temp0';
  }

  @override
  String get combatStunts => 'Бойові трюки';

  @override
  String get spellStunts => 'Магічні трюки';

  @override
  String get favoriteStunt => 'Улюблений трюк';

  @override
  String get addFavoriteStunt => 'Додати до улюблених';

  @override
  String get removeFavoriteStunt => 'Прибрати з улюблених';

  @override
  String customStuntOf(String name) {
    return 'Цей трюк має лише $name';
  }

  @override
  String stuntPoints(int count) {
    return 'Очки трюків: $count';
  }

  @override
  String get showStunts => 'Показати трюки';

  @override
  String get closeStunts => 'Закрити трюки';

  @override
  String get dismissStunts => 'Прибрати трюки';

  @override
  String get rollHistory => 'Історія кидків';

  @override
  String get showRollHistory => 'Показати історію кидків';

  @override
  String get hideRollHistory => 'Сховати історію кидків';

  @override
  String get rollHistoryEmpty => 'Кидків ще не було';

  @override
  String rollHistoryAttack(String weapon) {
    return 'Атака ($weapon)';
  }

  @override
  String rollHistoryDamage(String weapon) {
    return 'Шкода ($weapon)';
  }

  @override
  String get rollHistoryRestMana => 'Відпочинок для мани';

  @override
  String rollHistorySpellcasting(String spell) {
    return 'Заклинання ($spell)';
  }

  @override
  String rollHistoryHealing(String spell) {
    return 'Лікування ($spell)';
  }

  @override
  String rollHistoryDice(int count) {
    return 'Кидок ${count}d6';
  }

  @override
  String get levelUp => 'Підняти рівень';

  @override
  String get levelUpMaxLevelTooltip => 'Персонаж уже на найвищому рівні';

  @override
  String get levelUpInFightTooltip => 'Рівень не можна підняти під час бою';

  @override
  String levelUpTitle(String name, int level) {
    return 'Вітаємо! $name досягає $level рівня';
  }

  @override
  String levelUpTitleUnnamed(int level) {
    return 'Вітаємо! Ваш герой досягає $level рівня';
  }

  @override
  String get levelUpSubtitle =>
      'Зробіть усі вибори нового рівня, щоб підняти героя.';

  @override
  String get levelUpAdvanceTitle => 'Підвищення атрибута';

  @override
  String get levelUpPrimaryAdvance =>
      'Парний рівень: додайте 1 до основного атрибута.';

  @override
  String get levelUpSecondaryAdvance =>
      'Непарний рівень: додайте 1 до другорядного атрибута.';

  @override
  String get levelUpAnyAdvance => 'Додайте 1 до атрибута.';

  @override
  String get levelUpChooseAttribute =>
      'Витратіть очко підвищення, щоб продовжити.';

  @override
  String get levelUpAdvancePointsTooltip =>
      'Очки підвищення атрибутів, які можна витратити';

  @override
  String levelUpAdvanceProgress(
    String attribute,
    int value,
    int progress,
    int cost,
    int next,
  ) {
    return '$attribute $value ($progress/$cost очок, щоб підняти до $next)';
  }

  @override
  String levelUpAdvanceMaxRating(String attribute, int value) {
    return '$attribute $value (вище підняти не можна)';
  }

  @override
  String levelUpAdvanceSpent(String attribute) {
    return 'Очко витрачено на атрибут «$attribute».';
  }

  @override
  String get levelUpNoAdvanceTarget =>
      'Жоден атрибут цього рівня вже не можна підняти.';

  @override
  String get levelUpSpend => 'Витратити';

  @override
  String get levelUpUnspend => 'Повернути';

  @override
  String levelUpAttributeChosen(String attribute, int value) {
    return '$attribute зростає до $value.';
  }

  @override
  String get levelUpHealthSubject => 'здоров\'я за рівень';

  @override
  String levelUpRollHealth(String dice) {
    return 'Киньте $dice, щоб отримати здоров\'я.';
  }

  @override
  String levelUpHealthGained(int health) {
    return '+$health до здоров\'я.';
  }

  @override
  String levelUpHealthTotal(String current, String gain, String total) {
    return 'Повне здоров\'я: $current + $gain = $total';
  }

  @override
  String levelUpManaTotal(String current, String gain, String total) {
    return 'Повна мана: $current + $gain = $total';
  }

  @override
  String get levelUpHealthNoRoll =>
      'На рівнях 11-20 здоров\'я зростає лише на Статуру.';

  @override
  String get levelUpManaSubject => 'мана за рівень';

  @override
  String levelUpRollMana(String dice) {
    return 'Киньте $dice, щоб отримати ману.';
  }

  @override
  String levelUpManaGained(int mana) {
    return '+$mana до мани.';
  }

  @override
  String get levelUpFocusTitle => 'Фокус';

  @override
  String get levelUpPrimaryFocus =>
      'Парний рівень: оберіть фокус основного атрибута.';

  @override
  String get levelUpSecondaryFocus =>
      'Непарний рівень: оберіть фокус другорядного атрибута.';

  @override
  String get levelUpAnyFocus => 'Оберіть фокус будь-якого атрибута.';

  @override
  String get levelUpNoFocusTarget => 'Для цього рівня не залишилося фокусів.';

  @override
  String get levelUpPrimaryFocusOrImprove =>
      'Парний рівень: оберіть новий або покращте наявний фокус основного атрибута.';

  @override
  String get levelUpSecondaryFocusOrImprove =>
      'Непарний рівень: оберіть новий або покращте наявний фокус другорядного атрибута.';

  @override
  String get levelUpAnyFocusOrImprove =>
      'Оберіть новий або покращте наявний фокус.';

  @override
  String get levelUpUpgradePrimaryFocus =>
      'Покращте наявний фокус основного атрибута до +3.';

  @override
  String get levelUpUpgradeSecondaryFocus =>
      'Покращте наявний фокус другорядного атрибута до +3.';

  @override
  String get levelUpUpgradeAnyFocus => 'Покращте наявний фокус до +3.';

  @override
  String get levelUpNewFocusTab => 'Новий фокус';

  @override
  String get levelUpImproveFocusTab => 'Покращити фокус';

  @override
  String levelUpFocusTaken(String attribute, String focus) {
    return 'Новий фокус: $attribute ($focus) +2.';
  }

  @override
  String levelUpFocusImproved(String attribute, String focus) {
    return '$attribute ($focus) покращено до +3.';
  }

  @override
  String get focusSourceLevel => 'Підвищення рівня';

  @override
  String get levelUpClassPowers => 'Здібності класу';

  @override
  String get levelUpChoosePower => 'Обрати';

  @override
  String get levelUpChoosePowerOption => 'Зробіть вибір, щоб продовжити.';

  @override
  String get levelUpNoPowerOptions => 'Вибирати вже нічого.';

  @override
  String levelUpPowerOptionChosen(String option) {
    return 'Обрано: $option.';
  }

  @override
  String get levelUpSpecializationPlaceholder =>
      'Спеціалізації ще не підтримуються, тож поки ця здібність нічого не дає.';

  @override
  String get weaponGroupKnown => 'Ви вже володієте цією групою зброї.';

  @override
  String get levelUpDiceRollingTooltip => 'Зачекайте, доки кубики зупиняться';

  @override
  String levelUpAdvanceAlreadySpentTooltip(String attribute) {
    return 'Очко вже витрачено на атрибут «$attribute». Поверніть його, щоб витратити деінде';
  }

  @override
  String levelUpAdvanceMaxRatingTooltip(String attribute) {
    return 'Атрибут «$attribute» вище підняти не можна';
  }

  @override
  String get levelUpFocusOwnedTooltip => 'Ви вже маєте цей фокус';

  @override
  String get levelUpFocusTakenAsLevelFocusTooltip =>
      'Уже обрано як фокус рівня';

  @override
  String levelUpStillToDo(String items) {
    return 'Ще треба: $items.';
  }

  @override
  String get levelUpTodoAdvance => 'витратити очко підвищення';

  @override
  String get levelUpTodoFocus => 'обрати фокус';

  @override
  String levelUpTodoPower(String power) {
    return 'обрати «$power»';
  }

  @override
  String levelUpTodoLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'обрати $count мов',
      few: 'обрати $count мови',
      one: 'обрати мову',
    );
    return '$_temp0';
  }

  @override
  String get levelUpTodoHealth => 'кинути здоров\'я';

  @override
  String get levelUpTodoMana => 'кинути ману';

  @override
  String get levelUpConfirm => 'Підняти';

  @override
  String get levelUpOnceMore => 'Підняти ще на 1';

  @override
  String get levelUpCongratulations => 'Вітаємо!';

  @override
  String attributeSourceLevel(int level) {
    return 'Рівень $level';
  }

  @override
  String get exportCharacter => 'Експортувати персонажа';

  @override
  String get importCharacterButton => 'ІМПОРТУВАТИ ПЕРСОНАЖА';

  @override
  String get importCharacter => 'Імпортувати персонажа';

  @override
  String get characterExported => 'Персонажа збережено у файл';

  @override
  String characterExportFailed(String error) {
    return 'Не вдалося зберегти файл: $error';
  }

  @override
  String get characterImportFailed =>
      'Це не файл персонажа або він пошкоджений';

  @override
  String get gameTable => 'Стіл';

  @override
  String get joinTable => 'Приєднатися до столу';

  @override
  String get tablePublishKeyLabel => 'Publish key';

  @override
  String get tableSubscribeKeyLabel => 'Subscribe key';

  @override
  String get tableKeysHint =>
      'Введіть ключі PubNub вашої групи. Для keyset має бути ввімкнено Presence.';

  @override
  String get tablePinLabel => 'PIN';

  @override
  String get tablePinHint => 'Від 4 до 12 символів';

  @override
  String get showSecret => 'Показати';

  @override
  String get hideSecret => 'Приховати';

  @override
  String get tableJoin => 'Приєднатися';

  @override
  String get tableLeave => 'Вийти зі столу';

  @override
  String get tablePublishKeyInvalid =>
      'Введіть publish key: він починається з pub-c-.';

  @override
  String get tableSubscribeKeyInvalid =>
      'Введіть subscribe key: він починається з sub-c-.';

  @override
  String get tableSecretKeyRejected =>
      'Це secret key (sec-c-). Ніколи не вводьте його в застосунок.';

  @override
  String get tablePinInvalid => 'PIN - від 4 до 12 літер або цифр.';

  @override
  String tableJoinFailed(String details) {
    return 'Не вдалося приєднатися до столу. Перевірте ключі, з\'єднання і чи ввімкнено Presence. $details';
  }

  @override
  String tableJoined(String pin) {
    return 'Ви за столом $pin';
  }

  @override
  String get tablePlayers => 'Гравці';

  @override
  String get tablePlayersUnknown =>
      'PubNub не показує, хто за столом. Кидки й поле бою працюють. Щоб бачити гравців, увімкніть Presence для всіх каналів у налаштуваннях keyset.';

  @override
  String get tableYou => 'ви';

  @override
  String get tableGameMaster => 'Майстер гри';

  @override
  String rollHistoryMagicMishap(String spell, String roll) {
    return 'Магічний нещасний випадок ($spell): $roll';
  }

  @override
  String get magicMishapBacklashRounds => 'Раунди Віддачі';

  @override
  String get magicMishapTranceMinutes => 'Хвилини трансу';

  @override
  String get magicMishapWrongTargetDamage => 'Шкода не тій цілі';

  @override
  String get magicMishapWrongTargetHealing => 'Лікування не тієї цілі';

  @override
  String get magicMishap => 'Магічний нещасний випадок';

  @override
  String get magicMishapBadge => 'НЕЩАСНИЙ\nВИПАДОК';

  @override
  String get magicMishapBadgeTooltip =>
      'Магічний нещасний випадок: заклинання провалилося з 1 на кубику дракона';

  @override
  String magicMishapIntro(String spell, int target) {
    return '$spell - провал з 1 на кубику дракона. Пройдіть перевірку Сили волі (Самодисципліна) проти ЦЧ $target: при успіху маг лише впаде.';
  }

  @override
  String magicMishapTestSelfDiscipline(int target) {
    return 'Сила волі (Самодисципліна), ЦЧ $target';
  }

  @override
  String magicMishapTestPassed(int total, int target) {
    return 'Перевірку Сили волі пройдено: $total проти ЦЧ $target.';
  }

  @override
  String get magicMishapFall =>
      'Маг падає: щоб підвестися, потрібна дія руху, а вороги отримують +1 до кидків атаки проти нього. Якщо ще раз заплатити вартість заклинання, маг устоїть.';

  @override
  String get magicMishapFallButton => 'Впасти';

  @override
  String magicMishapAvoidFall(int mana) {
    return 'Заплатити $mana мани, щоб устояти';
  }

  @override
  String magicMishapNotEnoughMana(int mana, int available) {
    return 'Мани замало: $available з $mana';
  }

  @override
  String magicMishapTestFailed(int total, int target, int dragon) {
    return 'Перевірку Сили волі провалено: $total проти ЦЧ $target, кубик дракона $dragon.';
  }

  @override
  String get magicMishapDone => 'Готово';

  @override
  String get magicMishapManaDrain => 'Дренаж мани';

  @override
  String get magicMishapManaDrainDescription =>
      'Маг втрачає ще подвійну вартість заклинання в мані понад уже сплачену - разом утричі більше.';

  @override
  String get magicMishapManaBurn => 'Опік мани';

  @override
  String get magicMishapManaBurnDescription =>
      'Маг втрачає здоров\'я, що дорівнює подвійній вартості заклинання.';

  @override
  String get magicMishapBacklash => 'Віддача';

  @override
  String get magicMishapBacklashDescription =>
      'Шок від нещасного випадку не дає магу чаклувати 1d6 раундів.';

  @override
  String get magicMishapWrongTarget => 'Не та ціль';

  @override
  String get magicMishapWrongTargetDescription =>
      'Заклинання спрацьовує, але на союзника замість ворога чи навпаки, або дає протилежний ефект, як-от лікує замість шкодити. Вирішує ведучий.';

  @override
  String get magicMishapLostInFade => 'Загублений у Тіні';

  @override
  String get magicMishapLostInFadeDescription =>
      'Маг впадає в транс, його дух губиться в глибинах Тіні на 2d6 хвилин. Увесь цей час маг безпорадний, і ворог може вбити його одним ударом.';

  @override
  String get magicMishapTorment => 'Мука';

  @override
  String get magicMishapTormentDescription =>
      'Як Загублений у Тіні, але кожні дві хвилини маг проходить перевірку Сили волі (Віра або Самодисципліна) проти ЦЧ 13. При провалі ним оволодіває демон: маг стає одержимим під контролем ведучого, а гравець створює нового персонажа.';

  @override
  String magicMishapLoseMana(int mana) {
    return 'Втратити $mana мани';
  }

  @override
  String magicMishapLoseHealth(int health) {
    return 'Втратити $health здоров\'я';
  }

  @override
  String magicMishapPenaltyCapped(int penalty, int amount) {
    return 'Подвійна вартість - $penalty, але в мага лише $amount.';
  }

  @override
  String magicMishapRounds(int count) {
    return 'Раундів без заклинань: $count';
  }

  @override
  String magicMishapMinutes(int count) {
    return 'Хвилин у трансі: $count';
  }

  @override
  String magicMishapTormentFaith(int target) {
    return 'Сила волі (Віра), ЦЧ $target';
  }

  @override
  String magicMishapTormentSelfDiscipline(int target) {
    return 'Сила волі (Самодисципліна), ЦЧ $target';
  }

  @override
  String magicMishapLastTest(int total, int target, String outcome) {
    return 'Остання перевірка: $total проти ЦЧ $target - $outcome';
  }

  @override
  String magicMishapTormentTests(int made, int count) {
    return 'Перевірки Сили волі: $made/$count';
  }

  @override
  String get magicMishapPossessed =>
      'Магом оволодіває демон: він стає одержимим під контролем ведучого.';

  @override
  String magicMishapDamageRolled(int total) {
    return 'Шкода: $total';
  }

  @override
  String magicMishapHealingRolled(int total) {
    return 'Лікування: $total';
  }

  @override
  String get dmTitle => 'NPC';

  @override
  String get npcAdd => 'Додати NPC';

  @override
  String get npcUnnamed => 'Без імені';

  @override
  String get npcEmpty =>
      'Поки немає NPC. Додайте одного, щоб заповнити його характеристики.';

  @override
  String get npcDescription => 'Опис';

  @override
  String get npcAbilities => 'Атрибути (фокуси)';

  @override
  String get npcAddFocus => 'Додати фокус';

  @override
  String get npcRemoveFocus => 'Прибрати фокус';

  @override
  String get npcCombatRatings => 'Бойові показники';

  @override
  String get npcPowers => 'Здібності';

  @override
  String get npcFavoredStunts => 'Улюблені трюки';

  @override
  String get npcFavoredStuntsNote => 'Улюблені трюки, примітка';

  @override
  String get npcAddFavoredStunt => 'Додати улюблений трюк';

  @override
  String get npcRemoveFavoredStunt => 'Прибрати улюблений трюк';

  @override
  String get npcStuntName => 'Трюк';

  @override
  String get npcStuntCost => 'Ціна (ОТ)';

  @override
  String npcStuntPoints(String cost) {
    return '$cost ОТ';
  }

  @override
  String get npcStuntTable => 'Таблиця';

  @override
  String get npcStuntScalable => 'Можна витратити більше очок';

  @override
  String get npcStuntFavored => 'Улюблений';

  @override
  String get npcAddCustomStunt => 'Додати власний трюк';

  @override
  String get npcRemoveStunt => 'Прибрати трюк';

  @override
  String get npcPowerName => 'Здібність';

  @override
  String get npcPowerDescription => 'Що вона робить';

  @override
  String get npcAddPower => 'Додати здібність';

  @override
  String get npcRemovePower => 'Прибрати здібність';

  @override
  String get npcTalents => 'Таланти';

  @override
  String get npcDelete => 'Видалити NPC';

  @override
  String npcDeleteConfirm(String name) {
    return 'Видалити $name? Повернути не вийде.';
  }

  @override
  String npcDeleteTokens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Його токени теж зникнуть із карти: $count.',
      one: 'Його токен теж зникне з карти.',
    );
    return '$_temp0';
  }

  @override
  String get npcDeleteAction => 'Видалити';

  @override
  String get npcImport => 'Імпортувати NPC';

  @override
  String get npcExport => 'Експорт';

  @override
  String get npcExportOne => 'Експортувати цього NPC';

  @override
  String get npcExportAll => 'Експортувати всіх NPC';

  @override
  String get npcExported => 'NPC збережено у файл';

  @override
  String get npcImportFailed => 'Це не файл NPC або він пошкоджений';

  @override
  String get npcHidesRollDetails => 'Приховувати деталі кидків';

  @override
  String get npcHidesRollDetailsOn => 'Гравці бачать лише суму його кидків';

  @override
  String get npcHidesRollDetailsOff =>
      'Гравці бачать кубики й бонус його кидків';

  @override
  String get npcRollDetailsHidden => 'Гравці бачать лише суму кидків';

  @override
  String get npcSave => 'Зберегти';

  @override
  String get npcEdit => 'Редагувати';

  @override
  String get npcSheet => 'Лист NPC';

  @override
  String get npcTemplate => 'Шаблон';

  @override
  String get npcCopiesHint =>
      'Кожна копія на полі має власні здоров\'я, ману, набої, ефекти й хід. Нові копії починають із шаблону.';

  @override
  String get npcClassNone => 'Немає';

  @override
  String get npcAuto => 'авто';

  @override
  String get npcOverrideHint =>
      'Залиште Захист, Швидкість і Рейтинг обладунку порожніми, щоб вони рахувались з атрибутів і спорядження, як у героя.';

  @override
  String get npcEquipmentHint =>
      'Зброю, обладунки, щити й предмети додають на листі після збереження, у Спорядженні: з каталогу або як власні предмети лише цього NPC.';

  @override
  String get npcAddTalent => 'Додати талант';

  @override
  String get npcRemoveTalent => 'Прибрати талант';

  @override
  String get npcAddCatalogSpell => 'Додати заклинання з каталогу';

  @override
  String get npcRemoveSpell => 'Прибрати заклинання';

  @override
  String get npcCustomSpells => 'Власні заклинання';

  @override
  String get npcAddCustomSpell => 'Додати власне заклинання';

  @override
  String get npcSpellName => 'Заклинання';

  @override
  String get npcSpellSchool => 'Школа';

  @override
  String get npcSpellType => 'Тип';

  @override
  String get npcSpellEffect => 'Ефект';

  @override
  String get npcSpellEffectNone => 'Немає';

  @override
  String get npcSpellEffectDamage => 'Шкода';

  @override
  String get npcSpellEffectHealing => 'Лікування';

  @override
  String get npcSpellDice => 'Кубики (d6)';

  @override
  String get npcSpellBonus => 'Бонус';

  @override
  String get npcSpellAddsMagic => '+ Магія';

  @override
  String get npcSpellPenetrating => 'Пробивна';

  @override
  String get rollHistoryDetailsGmOnly => 'деталі бачить лише GM';

  @override
  String get mainHand => 'Основна рука';

  @override
  String get offHand => 'Додаткова рука';

  @override
  String get mainHandShort => 'Осн.';

  @override
  String get offHandShort => 'Дод.';

  @override
  String get takeInMainHand => 'Узяти в основну руку';

  @override
  String get takeInOffHand => 'Узяти в додаткову руку';

  @override
  String get freeOffHand => 'Звільнити додаткову руку';

  @override
  String get offHandNoTalent => 'Потрібен Стиль парної зброї';

  @override
  String get inventory => 'Інвентар';

  @override
  String get inventorySubtitle =>
      'Перетягніть річ на героя, щоб спорядити, або назад, щоб зняти';

  @override
  String get rangedSlot => 'Лук чи арбалет';

  @override
  String get emptySlot => 'Порожньо';

  @override
  String get bothHands => 'Обидві руки';

  @override
  String get takeInHands => 'Узяти в руки';

  @override
  String shieldStats(String bonus) {
    return 'Захист $bonus';
  }

  @override
  String armorRatingStat(int rating) {
    return 'РО $rating';
  }

  @override
  String armorPenaltyStat(int penalty) {
    return 'Штраф $penalty';
  }

  @override
  String get oneLess => 'На один менше';

  @override
  String get oneMore => 'На один більше';

  @override
  String get switchWeaponSet => 'Змінити зброю в руках';

  @override
  String get ammunitionMisfit => 'Не підходять до зброї';

  @override
  String get weaponNotMounted => 'Не верхи';

  @override
  String get weaponOnlyMounted => 'Лише верхи';

  @override
  String get offHandNoMainWeapon =>
      'Спершу візьміть зброю ближнього бою в основну руку';

  @override
  String get offHandInMainHand => 'Ця зброя в основній руці';

  @override
  String get offHandTwoHanded =>
      'Дворучну зброю не можна взяти в додаткову руку';

  @override
  String get offHandMainTwoHanded => 'Зброя в основній руці потребує обох рук';

  @override
  String offHandNotEnoughStrength(int strength) {
    return 'Для додаткової руки потрібна Сила $strength';
  }

  @override
  String get talentLevelNotImplemented =>
      'застосунок ще не враховує цей рівень або враховує лише частково';

  @override
  String get talentRequirements => 'Вимоги:';

  @override
  String get availableTalents => 'Доступні';

  @override
  String get unavailableTalents => 'Недоступні';

  @override
  String get requirementOr => 'або';

  @override
  String get noTalentMeetsRequirements =>
      'Персонаж не відповідає вимогам жодного з цих талантів. Можна продовжити без таланту.';

  @override
  String stuntSourceClassPower(String className, int level) {
    return '$className, рівень $level';
  }

  @override
  String get actionsSubtitle => 'Що можна зробити за хід';

  @override
  String get majorActions => 'Основні дії';

  @override
  String get minorActions => 'Другорядні дії';

  @override
  String get freeActions => 'Вільні дії';

  @override
  String get noFreeActions => 'Немає вільних дій';

  @override
  String get actionRollTest => 'Кинути перевірку';

  @override
  String get backstabTestTooltip =>
      'Кинути Спритність (Скритність) проти Сприйняття (Зір) цілі. Якщо переможете, можете вдарити в спину';

  @override
  String rollDamageYourself(String damage) {
    return 'Киньте $damage самостійно';
  }

  @override
  String get actionBlockDying => 'Здоров\'я 0';

  @override
  String get actionBlockNoAmmunition => 'Немає набоїв';

  @override
  String get actionBlockNotLoaded => 'Не заряджено';

  @override
  String get actionBlockAlreadyLoaded => 'Уже заряджено';

  @override
  String get actionBlockNotEnoughMana => 'Не вистачає мани';

  @override
  String get actionBlockWeaponMounted => 'Не можна використати верхи';

  @override
  String get actionBlockWeaponOnFoot => 'Можна використати лише верхи';

  @override
  String get actionBlockWrongWeapons => 'Потрібна інша зброя в руках';

  @override
  String get actionBlockProne => 'Спершу встаньте';

  @override
  String get actionBlockMounted => 'Спершу спішіться';

  @override
  String get singleWeaponStyleWeapons => 'Одноручна зброя, друга рука вільна';

  @override
  String get dualWeaponStyleWeapons => 'Зброя в обох руках';

  @override
  String get polearmStyleWeapons => 'Древкова зброя або піка';

  @override
  String get actionBlockWeaponNotDrawn => 'Спершу дістаньте';

  @override
  String weaponInHands(String name) {
    return 'У руках: $name';
  }

  @override
  String switchToWeapon(String name) {
    return 'Замінити на: $name';
  }

  @override
  String actionDistance(int meters) {
    return '$meters м';
  }

  @override
  String actionPush(int meters) {
    return 'відкидання $meters м';
  }

  @override
  String actionRange(int shortRange, int longRange) {
    return '$shortRange/$longRange м';
  }

  @override
  String actionManaCost(int cost) {
    return '$cost мани';
  }

  @override
  String get actionUsed => 'використано';

  @override
  String get performAction => 'Виконати дію';

  @override
  String get rollInitiative => 'Кинути ініціативу';

  @override
  String get rollInitiativeTooltip => 'Починає сутичку';

  @override
  String get reroll => 'Перекинути';

  @override
  String get rerollTooltip => 'Можна перекинути. Другий результат остаточний';

  @override
  String get rerollFailedTooltip =>
      'Якщо перевірку провалено, її можна перекинути. Другий результат остаточний';

  @override
  String rerollOnlyForFocus(String focus) {
    return 'лише для фокуса $focus';
  }

  @override
  String get rerollOnlyForGroup => 'лише коли переконуєте групу';

  @override
  String get dismissReroll => 'Прибрати перекидання';

  @override
  String get dismissOutcome => 'Прибрати результат перевірки';

  @override
  String get dismissMagicMishapBadge => 'Прибрати позначку випадку';

  @override
  String get dismissTalentReminder => 'Прибрати нагадування';

  @override
  String get talentReminderLore =>
      'Якщо перевірка успішна, Майстер гри має розповісти вам ще одну річ про предмет розпитувань';

  @override
  String get talentReminderContacts =>
      'Якщо ви намагалися завести знайомство і перевірка успішна, персонаж стає вашим знайомим. З тими, хто вас уже не любить, це не діє';

  @override
  String get rollHistoryInitiative => 'Ініціатива';

  @override
  String get rollHistoryReroll => 'перекинуто';

  @override
  String rollHistoryRerollTalent(String talent) {
    return 'перекинуто: $talent';
  }

  @override
  String get endTurn => 'Завершити хід';

  @override
  String get rewindTurn => 'Відмотати хід';

  @override
  String get endTurnQuestion =>
      'Основну дію ще не використано, або хтось іще має відповісти чи кинути кубики. Те, на що ще чекають, не спрацює. Точно завершити хід?';

  @override
  String get endTurnFailed => 'Не вдалося завершити хід. Спробуйте ще раз';

  @override
  String get initiativeEndFailed =>
      'Не вдалося завершити бій. Спробуйте ще раз';

  @override
  String get turnStartUnknown =>
      'Цей пристрій не бачив початку ходу. Кнопка запрацює з наступного';

  @override
  String get turnChangeAwaited => 'Зачекайте, доки завершиться попередня дія';

  @override
  String get turnOfNobody => 'Зараз нічий хід';

  @override
  String get rewindTurnFailed => 'Не вдалося відмотати хід. Спробуйте ще раз';

  @override
  String get rewindTurnTooltip =>
      'Усе повернеться до стану на початку цього ходу';

  @override
  String get rewindTurnQuestion =>
      'Відмотати весь хід? Здоров\'я, мана, боєприпаси, ефекти, заклинання, дії, поле бою та порядок ініціативи повернуться до початку ходу для всіх. Зникне й те, що за цей хід зробили інші.';

  @override
  String get endTurnTooltip => 'Далі ходить наступний у порядку ініціативи';

  @override
  String get turnAwaitsBeginning => 'Чекаємо на початок бою';

  @override
  String turnOfOther(String name) {
    return 'Зараз ходить: $name';
  }

  @override
  String initiativeRound(int round) {
    return 'Раунд $round';
  }

  @override
  String get initiativeGathering => 'Кидаємо ініціативу';

  @override
  String get initiativeYourTurn => 'Ваш хід';

  @override
  String get initiativeNoRoll => 'не кинув';

  @override
  String get initiativeBeginWhenReady => 'Почніть бій за готовністю';

  @override
  String get initiativeBegin => 'Почати бій';

  @override
  String get initiativeNext => 'Наступний хід';

  @override
  String get initiativeBack =>
      'Назад до попереднього ходу (дії та ефекти не відновлюються)';

  @override
  String get initiativeEnd => 'Завершити бій';

  @override
  String get initiativeEndQuestion =>
      'Завершити бій для всіх? Порядок ініціативи зникне, а все, що чекає на відповідь, не спрацює.';

  @override
  String initiativeRoll(String name, String roll, int total) {
    return '$name: $roll = $total';
  }

  @override
  String initiativeTotal(String name, int total) {
    return '$name: $total';
  }

  @override
  String initiativeCorrected(String name, int total) {
    return '$name: $total (встановив ГМ)';
  }

  @override
  String get initiativeTie => 'Нічия';

  @override
  String get initiativeTieTooltip =>
      'Нічия, яку правила не вирішують: перетягніть одного з них або залиште цей порядок';

  @override
  String initiativeEdit(String name) {
    return 'Змінити місце: $name';
  }

  @override
  String get initiativeSetTotal => 'Змінити результат';

  @override
  String get initiativeSettleTie => 'Залишити цей порядок';

  @override
  String get initiativeSeize => 'Перехопити ініціативу';

  @override
  String get stuntSeized => 'Перший';

  @override
  String get stuntSeizeTooltip => 'Ставить токен першим у порядку ініціативи';

  @override
  String get newTurn => 'Новий хід';

  @override
  String get newTurnTooltip =>
      'Починається ваш хід: дії знову доступні, ефекти до вашого наступного ходу чи до кінця раунду минають';

  @override
  String get endRound => 'Кінець раунду';

  @override
  String get endEncounter => 'Кінець сутички';

  @override
  String get endEncounterTooltip =>
      'Усі ефекти минають, крім заклинань на хвилини й години, а вся зброя знову заряджена';

  @override
  String get removeEffect => 'Прибрати ефект';

  @override
  String get effectNextAction => 'до наступної дії';

  @override
  String get effectRound => 'до кінця раунду';

  @override
  String get effectNextTest => 'до наступної перевірки';

  @override
  String effectPierceArmor(int count) {
    return 'Пробити обладунок: дешевше на $count ОТ';
  }

  @override
  String get stayAwareApplyTooltip =>
      'Спершу пройдіть перевірку Сприйняття проти 11. Застосуйте, якщо майстер дав +1 до наступної перевірки.';

  @override
  String get effectNextTurn => 'до вашого наступного ходу';

  @override
  String get effectEncounter => 'до кінця сутички';

  @override
  String get chooseAttackBonus => '+1 до атак ближнього бою';

  @override
  String get chooseMeleeDefenceBonus => '+1 до Захисту від атак ближнього бою';

  @override
  String get meleeDefence => 'Захист у ближньому бою';

  @override
  String effectDefence(String bonus) {
    return '$bonus до Захисту';
  }

  @override
  String effectMeleeDefence(String bonus) {
    return '$bonus до Захисту в ближньому бою';
  }

  @override
  String effectRangedDefence(String bonus) {
    return '$bonus до Захисту від дальніх атак';
  }

  @override
  String effectMeleeAttack(String bonus) {
    return '$bonus до ближніх атак';
  }

  @override
  String effectRangedAttack(String bonus) {
    return '$bonus до дальніх атак';
  }

  @override
  String effectSpellcasting(String bonus) {
    return '$bonus до чаклування';
  }

  @override
  String effectWillpowerTests(String bonus) {
    return '$bonus до перевірок Сили волі';
  }

  @override
  String effectAttack(String bonus) {
    return '$bonus до атаки';
  }

  @override
  String effectTests(String bonus) {
    return '$bonus до перевірок';
  }

  @override
  String get expertStrikeOff => 'без обміну';

  @override
  String get expertStrikeMoreAttack => 'Більше до атаки, менше до шкоди';

  @override
  String get expertStrikeMoreDamage => 'Більше до шкоди, менше до атаки';

  @override
  String get expertStrikeShort => 'УФ';

  @override
  String expertStrikeValue(String attack, String damage) {
    return 'атака $attack, шкода $damage';
  }

  @override
  String effectArmor(String bonus) {
    return '$bonus до обладунку';
  }

  @override
  String effectStuntPoints(String bonus) {
    return '$bonus до очок трюків';
  }

  @override
  String get stuntApply => 'Застосувати';

  @override
  String get stuntInEffect => 'Діє';

  @override
  String effectSpeed(String bonus) {
    return '$bonus до Швидкості';
  }

  @override
  String effectMeleeDamage(String bonus) {
    return '$bonus до шкоди в ближньому бою';
  }

  @override
  String effectPrimalDamage(String bonus) {
    return '$bonus до шкоди атак первісної школи';
  }

  @override
  String effectSpellpower(String bonus) {
    return '$bonus до сили заклинань';
  }

  @override
  String effectCastingCost(String bonus) {
    return 'заклинання коштують $bonus мани';
  }

  @override
  String effectShieldDefence(int value) {
    return 'Захист $value';
  }

  @override
  String get effectUntilRemoved => 'поки не завершите';

  @override
  String get spellNeedsUpkeep => 'час сплатити';

  @override
  String spellRoundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ще $count раундів',
      few: 'ще $count раунди',
      one: 'ще $count раунд',
    );
    return '$_temp0';
  }

  @override
  String spellExtend(int mana) {
    return 'Продовжити: $mana мани';
  }

  @override
  String get spellOnSelf => 'на собі';

  @override
  String get spellOnOther => 'на іншому';

  @override
  String effectAttribute(String bonus, String attribute) {
    String _temp0 = intl.Intl.selectLogic(attribute, {
      'COMMUNICATION': 'Спілкування',
      'CONSTITUTION': 'Статури',
      'CUNNING': 'Хитрості',
      'DEXTERITY': 'Спритності',
      'MAGIC': 'Магії',
      'PERCEPTION': 'Сприйняття',
      'STRENGTH': 'Сили',
      'WILLPOWER': 'Сили волі',
      'other': '$attribute',
    });
    return '$bonus до $_temp0';
  }

  @override
  String effectTestsAgainstSpellpower(String bonus) {
    return '$bonus до перевірок проти сили заклинань';
  }

  @override
  String effectPenetratingMeleeDamage(String bonus) {
    return '$bonus проникної шкоди в ближньому бою';
  }

  @override
  String effectLightningAttack(int cost) {
    return 'Блискавична атака за $cost ОТ';
  }

  @override
  String get effectNoMajorAction => 'без основної дії';

  @override
  String get effectNoMoveOrAttack => 'без руху й атак';

  @override
  String get effectNoActions => 'без дій';

  @override
  String get effectImmuneToDamage => 'не отримує шкоди';

  @override
  String get effectOverruled => 'таке саме вже діє';

  @override
  String get effectAwaitsUpkeep => 'чекає на підтримку';

  @override
  String zoneEventEntered(String name) {
    return '$name: вхід у зону';
  }

  @override
  String zoneEventTurnStarted(String name) {
    return '$name: початок ходу в зоні';
  }

  @override
  String zoneEventMoved(String name) {
    return '$name: рух у зоні';
  }

  @override
  String zoneEventIgnited(String name) {
    return 'Загорілося: $name';
  }

  @override
  String zoneEventBumped(String name) {
    return '$name: удар об перешкоду. Шкоду визначаєш ти';
  }

  @override
  String zoneTestRollFirst(String spell) {
    return 'Спершу киньте перевірку проти заклинання: $spell';
  }

  @override
  String get zoneEventDismiss => 'Прибрати';

  @override
  String get zoneAwaitsUpkeep => 'чекає на ману';

  @override
  String zoneRemove(String name) {
    return 'Прибрати зону: $name';
  }

  @override
  String get zoneIgnite => 'Підпалити';

  @override
  String get zoneIgniteTooltip =>
      '1d6 проникної шкоди всім у зоні, далі щоходу, доки не вигорить';

  @override
  String get battleMapClosedBeforeFight => 'До початку бою сюди не можна стати';

  @override
  String get zonesTitle => 'Зони';

  @override
  String get spellZonesPanelTitle => 'Що відбувається в зонах';

  @override
  String spellTurnTitle(String name) {
    return 'Початок ходу: $name';
  }

  @override
  String spellTurnTest(int power) {
    return 'Перевірка проти сили заклинань $power';
  }

  @override
  String spellTurnDamage(String dice) {
    return 'Шкода $dice';
  }

  @override
  String spellTurnHealing(String dice) {
    return 'Лікування $dice';
  }

  @override
  String spellTurnAfterTest(String name) {
    return 'Якщо $name провалить перевірку';
  }

  @override
  String spellTurnWaitingForRoll(String name) {
    return 'Чекаємо на кидок: $name';
  }

  @override
  String spellEscapeTest(String test) {
    return 'Звільнитися: $test';
  }

  @override
  String get spellEscapeWithoutTest => 'Вибратися';

  @override
  String get spellEscapeFreeTooltip =>
      'Перевірка, щоб зняти із себе заклинання. Вільна дія, раз за хід';

  @override
  String get spellEscapeMinorTooltip =>
      'Перевірка, щоб зняти із себе заклинання. Другорядна дія';

  @override
  String get spellEscapeOnlyTooltip =>
      'Перевірка, щоб зняти із себе заклинання, раз за хід. Дії не забирає, але після провалу всі дії цього ходу втрачено';

  @override
  String get spellEscapeWithoutTestTooltip =>
      'Вибратися без перевірки. Другорядна дія';

  @override
  String get spellEscapeOtherTurn => 'Лише у свій хід';

  @override
  String get spellEscapeTried => 'У цьому ході спроба вже була';

  @override
  String healingRefused(String name) {
    return '$name не може відновлювати здоров\'я через заклинання';
  }

  @override
  String get healingForbiddenTooltip =>
      'Заклинання не дає відновлювати здоров\'я';

  @override
  String get healthNoteForbidden => 'без змін, заклинання не дає лікуватися';

  @override
  String effectSetSpeed(int value) {
    return 'Швидкість $value';
  }

  @override
  String effectSpeedCut(int percent) {
    return '-$percent% до Швидкості';
  }

  @override
  String get effectNoDexterityInDefence => 'без Спритності в Захисті';

  @override
  String get effectNoDexterityInSpeed => 'без Спритності у Швидкості';

  @override
  String get effectNoHealing => 'не можна лікуватися';

  @override
  String get effectNoStuntPoints => 'без очок трюків';

  @override
  String effectAttackAgainst(String bonus) {
    return 'нападникам: $bonus до атаки';
  }

  @override
  String effectDamageAgainst(String bonus) {
    return 'нападникам: $bonus до шкоди';
  }

  @override
  String effectStuntPointsAgainst(String bonus) {
    return 'нападникам: $bonus до очок трюків за влучання';
  }

  @override
  String get effectNoRun => 'без бігу';

  @override
  String get effectNoMove => 'без руху';

  @override
  String effectCastBy(String name) {
    return 'від: $name';
  }

  @override
  String actionForbiddenBySpell(String spell) {
    return 'Не дозволяє заклинання: $spell';
  }

  @override
  String battleMapEndEffect(String spell) {
    return 'Завершити ефект: $spell';
  }

  @override
  String get spellTargetTooltip => 'Змінити, на кому заклинання';

  @override
  String extraManaTooltip(int mana) {
    return 'Обладунок і чинні заклинання додають $mana мани до кожного заклинання';
  }

  @override
  String get actionBeforeMajor => 'лише до основної дії';

  @override
  String actionTargetTooFar(String name, int meters) {
    return '$name поза досяжністю: $meters м';
  }

  @override
  String actionTargetTooClose(String name) {
    return '$name надто близько';
  }

  @override
  String healingAlly(int health) {
    return 'Союзник відновлює $health Здоров\'я';
  }

  @override
  String healingDetails(String die, int cunning) {
    return '(кубик дракона $die + Хитрість $cunning)';
  }

  @override
  String majorActionCount(int left) {
    return '$left/1 основна';
  }

  @override
  String minorActionCount(int left) {
    return '$left/1 другорядна';
  }

  @override
  String twoMinorActionCount(int left) {
    return '$left/2 другорядні';
  }

  @override
  String metersLeftCount(int left, int total) {
    return '$left/$total м';
  }

  @override
  String get oneMajorAction => '1 основна дія';

  @override
  String get oneMinorAction => '1 другорядна\nдія';

  @override
  String get actionCounterTooltip => 'Скільки лишилося від ходу';

  @override
  String get actionCountOr => 'або';

  @override
  String get combatSourceBase => 'Базове значення';

  @override
  String get combatSourceStatBlock => 'Блок характеристик';

  @override
  String get combatSourceMounted => 'Верхи (Верхова їзда)';

  @override
  String get combatSourceUntrainedArmor => 'Без навички носити обладунок';

  @override
  String get combatSourceHalfSpeed => 'Половина Швидкості';

  @override
  String get combatSourceDoubleSpeed => 'Подвоєна Швидкість';

  @override
  String get combatSourceLost => 'Втрачено';

  @override
  String get combatSourceSpent => 'Витрачено';

  @override
  String combatSourceLevel(int level, String attribute, int value) {
    return 'Рівень $level: $attribute $value';
  }

  @override
  String combatSourceLevelRoll(
    int level,
    String attribute,
    int value,
    int roll,
  ) {
    return 'Рівень $level: $attribute $value, кидок $roll';
  }

  @override
  String get changeCombatValueTitle => 'Змінити це значення?';

  @override
  String changeCombatValueMessage(String source) {
    return 'Нове значення може не відповідати правилам гри. Різниця збережеться в рядку «$source», де її можна прибрати.';
  }

  @override
  String get majorActionUsedNote => 'Основну дію цього ходу вже виконано';

  @override
  String get minorActionUsedNote => 'Другорядну дію цього ходу вже виконано';

  @override
  String get twoMinorActionsUsedNote =>
      'Цей хід уже витрачено на дві другорядні дії';

  @override
  String get actionTooLateNote =>
      'Можна лише до основної дії, а її в цьому ході вже виконано';

  @override
  String get damageNeedsAttack =>
      'Спершу киньте атаку: шкоду завдає лише влучання';

  @override
  String get damageAwaitsAnswer => 'Чекаємо, поки GM скаже, чи влучила атака';

  @override
  String damageAwaitsHero(String name) {
    return 'Чекаємо, поки пристрій гравця ($name) скаже, чи влучила атака';
  }

  @override
  String attackAwaitsGm(String name) {
    return 'Атака: чекаємо на майстра ($name)';
  }

  @override
  String attackAwaitsPlayer(String name) {
    return 'Атака: чекаємо на гравця ($name)';
  }

  @override
  String castAwaitsTests(String spell, String names) {
    return '$spell: чекаємо на тест ($names)';
  }

  @override
  String get rollHistoryCancelled => 'скасовано';

  @override
  String get rollHistoryRewound => 'відмотано';

  @override
  String get damageAttackMissed =>
      'Атака не влучила: шкоду завдає лише влучання';

  @override
  String get damageAlreadyRolled =>
      'Шкоду цієї атаки вже кинуто: спершу атакуйте знову';

  @override
  String get effectAlreadyRolled =>
      'Ефект цього заклинання вже кинуто: спершу сотворіть його знову';

  @override
  String effectAlreadyActive(String duration) {
    return 'Уже діє $duration';
  }

  @override
  String get testsShort => 'Перевірки';

  @override
  String get effectNeedsCast => 'Спершу сотворіть заклинання';

  @override
  String get effectCastFailed =>
      'Заклинання не вдалося: останній кидок творення провалено';

  @override
  String get actionStillWorks => 'Кнопка все одно працює, якщо дозволить GM';

  @override
  String get actionTestShort => 'Перевірка';

  @override
  String get performActionShort => 'Виконати';

  @override
  String get healingShort => 'Лікування';

  @override
  String get endRoundTooltip =>
      'Раунд завершується: ефекти до кінця раунду минають';

  @override
  String get spellExtendTooltip =>
      'Сплатити ману, щоб заклинання тривало ще один раунд';

  @override
  String get expertStrikeLimit => 'Це найбільший можливий обмін';

  @override
  String get battleMap => 'Поле бою';

  @override
  String get battleMapEnter => 'На поле';

  @override
  String get battleMapLeave => 'Прибрати з поля';

  @override
  String get battleMapClearTitle => 'Очистити мапу?';

  @override
  String get battleMapClearQuestion =>
      'Усі жетони й ефекти заклинань зникнуть. Повернути їх не вийде.';

  @override
  String get battleMapClearFight => 'Бій теж завершиться.';

  @override
  String get battleMapClearConfirm => 'Очистити';

  @override
  String get battleMapClear => 'Очистити поле';

  @override
  String get battleMapEnemies => 'Противники';

  @override
  String get battleMapAllies => 'Союзники гравців';

  @override
  String get battleMapEmptySide => 'Перетягніть жетон сюди';

  @override
  String get battleMapHideList => 'Сховати список NPC та персонажів';

  @override
  String get battleMapShowList => 'Показати список NPC та персонажів';

  @override
  String battleMapTokenHealth(String name, int health, int maxHealth) {
    return '$name - Здоров\'я $health/$maxHealth';
  }

  @override
  String battleMapAddNpc(String name) {
    return 'Додати на поле: $name';
  }

  @override
  String battleMapRemoveToken(String name) {
    return 'Прибрати з поля: $name';
  }

  @override
  String get battleMapNoNpcs => 'NPC ще немає. Додайте їх на екрані NPC.';

  @override
  String battleMapDistance(int distance) {
    return '$distance м';
  }

  @override
  String get moveCostRunGoesOn => 'біг триває';

  @override
  String get moveCostMoveGoesOn => 'рух триває';

  @override
  String get moveCostMinor => 'другорядна дія';

  @override
  String get moveCostRunInstead => 'основна дія замість другорядної';

  @override
  String get moveCostMajor => 'основна дія';

  @override
  String get moveCostMajorAndMinor => 'основна й другорядна дії';

  @override
  String get moveCostOver => 'понад основну й другорядну дії';

  @override
  String rollHistoryMana(String spell) {
    return 'Мана ($spell)';
  }

  @override
  String spellTurnMana(String dice) {
    return 'Мана $dice';
  }

  @override
  String get manaNoteLabel => 'Мана';

  @override
  String get spellNoteShielded => 'магічний щит, заклинання не діє';

  @override
  String get spellNoteWithoutMana => 'немає мани, заклинання не діє';

  @override
  String get spellNoteStopped => 'скасовано заклинання';

  @override
  String spellNoteDispelled(String spell) {
    return 'розвіяно: $spell';
  }

  @override
  String castAwaitsStop(String spell, String names) {
    return '$spell: чекаємо, чи його не скасують ($names)';
  }

  @override
  String castQuestion(String caster, int cost) {
    return '$caster витрачає $cost ОМ';
  }

  @override
  String castQuestionStop(int cost) {
    return 'Скасувати за $cost ОМ';
  }

  @override
  String get castQuestionLet => 'Не заважати';

  @override
  String dispelOn(String spell, String name, int number) {
    return '$spell ($name), перевірка проти $number';
  }

  @override
  String dispelZone(String spell, int number) {
    return '$spell (зона), перевірка проти $number';
  }

  @override
  String get dispelSkip => 'Пропустити';

  @override
  String bloomDismiss(int points) {
    return 'За $points ОТ';
  }

  @override
  String get bloomDismissTooltip =>
      'Розвіяти заклинання за очки трюків: лише для магічних трюків, до кінця ходу';

  @override
  String bloomPoints(int points) {
    return '$points ОТ на магічні трюки до кінця ходу';
  }

  @override
  String get bloomStunts => 'Магічні трюки';

  @override
  String zoneEventCaught(String names) {
    return 'В області: $names';
  }

  @override
  String get magicalEffectAdd => 'Додати магічний ефект';

  @override
  String get magicalEffectName => 'Назва';

  @override
  String get magicalEffectResistance => 'Сила опору';

  @override
  String get magicalEffectConfirm => 'Додати';

  @override
  String get effectNoCasting => 'не може накладати заклинання';

  @override
  String get spellHealthPanelTitle => 'Заклинання і Здоров\'я';

  @override
  String spellDyingTitle(String name) {
    return '$name: Здоров\'я впало до 0';
  }

  @override
  String spellDeathTitle(String name) {
    return '$name: смерть';
  }

  @override
  String spellDeathBlast(String dice, String names) {
    return 'Вибух, шкода $dice: $names';
  }

  @override
  String spellDeathBlastNobody(int meters) {
    return 'Вибух, але в радіусі $meters м нікого немає';
  }

  @override
  String spellDeathMove(int meters, String caster) {
    return 'Переходить на іншого ворога в радіусі $meters м. Вибирає $caster';
  }

  @override
  String spellDeathSpirit(String caster, int rounds) {
    return 'З\'являється дух. На чиєму боці: $caster. Раундів: $rounds';
  }

  @override
  String spellDeathHealth(String name) {
    return '$name отримує Здоров\'я за Статуру померлого';
  }

  @override
  String spellDeathMana(String name) {
    return '$name отримує ману за Магію померлого';
  }

  @override
  String spellDeathWard(String spell) {
    return '$spell ще може вилікувати: спершу дочекайся кидка';
  }

  @override
  String get spellDeathConfirm => 'Підтвердити';

  @override
  String get spellDeathDecline => 'Відхилити';

  @override
  String spellSpiritName(String name) {
    return '$name (дух)';
  }

  @override
  String spellSparedHit(int damage) {
    return 'Звичайна зброя не шкодить духу. Шкода влучання: $damage';
  }

  @override
  String get spellSparedHitCount => 'Зарахувати шкоду';

  @override
  String spellBlastFrom(String name, String targets) {
    return 'Вибух: $name. Зачепило: $targets';
  }

  @override
  String spellMoveFrom(String name) {
    return '$name: смерть. На кого переходить заклинання?';
  }

  @override
  String get spellMoveNobody => 'Поруч немає ворога';

  @override
  String spellMoveWaiting(String name) {
    return '$name вибирає нову ціль';
  }

  @override
  String get spellReactionDrop => 'Пропустити';

  @override
  String spellWardFired(String name) {
    return '$name: лишилося мало Здоров\'я';
  }

  @override
  String spellHoldFrom(String name) {
    return '$name: зачепило вибухом';
  }

  @override
  String battleMapMarkDead(String name) {
    return '$name: позначити смерть';
  }

  @override
  String effectDamage(String bonus) {
    return '$bonus до шкоди';
  }
}
