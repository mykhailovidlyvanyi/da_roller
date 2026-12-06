//lib/data/l10n/talent/talent_name_translations.dart

import 'package:da_roller/models/talents/talent_level.dart';

const Map<String, Map<String, String>> talentNameTranslations = {
  'en': {
    'talent.scouting.name': 'Scouting',
    'talent.surgery.name': 'Surgery',
    'talent.command.name': 'Command',
    'talent.knowledge.name': 'Knowledge',
    'talent.contacts.name': 'Contacts',
    'talent.rune_crafting.name': 'Rune Crafting',
    'talent.two_handed_style.name': 'Two-Handed Style',
    'talent.dual_weapon_style.name': 'Dual Weapon Style',
    'talent.polearm_style.name': 'Polearm Style',
    'talent.weapon_and_shield_style.name': 'Weapon and Shield Style',
    'talent.single_weapon_style.name': 'Single Weapon Style',
    'talent.archery_style.name': 'Archery Style',
    'talent.thrown_weapon_style.name': 'Thrown Weapon Style',
    'talent.mounted_combat_style.name': 'Mounted Combat Style',
    'talent.unarmed_style.name': 'Unarmed Style',
    'talent.trap_making.name': 'Trap-Making',
    'talent.poison_making.name': 'Poison-Making',
    'talent.carousing.name': 'Carousing',
    'talent.thievery.name': 'Thievery',
    'talent.riding.name': 'Riding',
    'talent.intrigue.name': 'Intrigue',
    'talent.linguistics.name': 'Linguistics',
    'talent.creation_magic.name': 'Creation Magic',
    'talent.entropy_magic.name': 'Entropy Magic',
    'talent.spirit_magic.name': 'Spirit Magic',
    'talent.primal_magic.name': 'Primal Magic',
    'talent.music.name': 'Music',
    'talent.observation.name': 'Observation',
    'talent.oratory.name': 'Oratory',
    'talent.quick_reflexes.name': 'Quick Reflexes',
    'talent.armor_training.name': 'Armor Training',
    'talent.animal_training.name': 'Animal Training',
  },
  'uk': {
    'talent.scouting.name': 'Розвідка',
    'talent.surgery.name': 'Хірургія',
    'talent.command.name': 'Командування',
    'talent.knowledge.name': 'Знання',
    'talent.contacts.name': "Зв'язки",
    'talent.rune_crafting.name': 'Створення рун',
    'talent.two_handed_style.name': 'Стиль дворучної зброї',
    'talent.dual_weapon_style.name': 'Стиль парної зброї',
    'talent.polearm_style.name': 'Стиль древкової зброї',
    'talent.weapon_and_shield_style.name': 'Стиль зброї та щита',
    'talent.single_weapon_style.name': 'Стиль однієї зброї',
    'talent.archery_style.name': 'Стиль стрільби',
    'talent.thrown_weapon_style.name': 'Стиль метальної зброї',
    'talent.mounted_combat_style.name': 'Стиль кінного бою',
    'talent.unarmed_style.name': 'Стиль бою без зброї',
    'talent.trap_making.name': 'Виготовлення пасток',
    'talent.poison_making.name': 'Виготовлення отрут',
    'talent.carousing.name': 'Гульбища',
    'talent.thievery.name': 'Злодійство',
    'talent.riding.name': 'Верхова їзда',
    'talent.intrigue.name': 'Інтриги',
    'talent.linguistics.name': 'Мовознавство',
    'talent.creation_magic.name': 'Магія творення',
    'talent.entropy_magic.name': 'Магія ентропії',
    'talent.spirit_magic.name': 'Магія духу',
    'talent.primal_magic.name': 'Первісна магія',
    'talent.music.name': 'Музика',
    'talent.observation.name': 'Спостережливість',
    'talent.oratory.name': 'Красномовство',
    'talent.quick_reflexes.name': 'Швидка реакція',
    'talent.armor_training.name': 'Володіння обладунками',
    'talent.animal_training.name': 'Дресирування тварин',
  },
};

const Map<String, Map<TalentLevel, String>> talentLevelNameTranslations = {
  'en': {
    TalentLevel.novice: 'Novice',
    TalentLevel.expert: 'Expert',
    TalentLevel.master: 'Master',
  },
  'uk': {
    TalentLevel.novice: 'Новачок',
    TalentLevel.expert: 'Експерт',
    TalentLevel.master: 'Майстер',
  },
};

String getTalentName(String nameId, String languageCode) {
  return talentNameTranslations[languageCode]?[nameId] ??
      talentNameTranslations['en']?[nameId] ??
      nameId;
}

String getTalentLevelName(TalentLevel level, String languageCode) {
  return talentLevelNameTranslations[languageCode]?[level] ??
      talentLevelNameTranslations['en']![level]!;
}
