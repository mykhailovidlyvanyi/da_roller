//lib/data/l10n/class_power/class_power_translations.dart

const Map<String, Map<String, String>> classPowerNameTranslations = {
  'en': {
    'warrior_initial_talents': 'Warrior Initial Talents',
    'armor_training': 'Armor Training',
    'backstab': 'Backstab',
    'rogue_armor': 'Rogue Armor',
    'rogue_initial_talent': 'Rogue Initial Talent',
    'arcane_lance': 'Arcane Lance',
    'mana_points': 'Mana Points',
    'mage_initial_talent': 'Mage Initial Talent',
    'magic_training': 'Magic Training',
  },
  'uk': {
    'warrior_initial_talents': 'Початкові таланти воїна',
    'armor_training': 'Володіння обладунками',
    'backstab': 'Удар у спину',
    'rogue_armor': 'Обладунки пройдисвіта',
    'rogue_initial_talent': 'Початковий талант пройдисвіта',
    'arcane_lance': 'Містичний спис',
    'mana_points': 'Очки мани',
    'mage_initial_talent': 'Початковий талант мага',
    'magic_training': 'Магічна підготовка',
  },
};

const Map<String, Map<String, String>> classPowerDescriptionTranslations = {
  'en': {
    'warrior_initial_talents':
        'You become a Novice in two of the following talents.',
    'armor_training': 'You become a Novice in Armor Training.',
    'backstab': "When you attack a target from an unexpected direction or catch them off guard, you can attempt a Backstab. First, use a Move Action to approach your target. Make an opposed Dexterity (Stealth) test against the target's Perception (Seeing). If you win, you can use a Major Action to backstab the target, gaining +2 on your attack roll and +1d6 damage. You cannot Backstab an enemy that was already adjacent to you at the beginning of your turn. The Feint ability becomes available at level 4.",
    'rogue_armor': 'You are comfortable wearing leather armor. Leather armor does not reduce your Speed or Dexterity.',
    'rogue_initial_talent':
        'You become a Novice in one of the following talents.',
    'arcane_lance': 'While holding a staff, you can make a special ranged attack called Arcane Lance. Resolve it like a normal ranged attack, including the possibility of Stunts. The attack uses Magic (Arcane Lance), has a range of 16 metres, and deals 1d6 + Magic damage. It has no mana cost.',
    'mana_points': 'You start with 10 + Magic + 1d6 Mana Points. Each time you gain a level, you gain an additional 1d6 + Magic Mana Points. Mana can be recovered through rest and meditation.',
    'mage_initial_talent':
        'You become a Novice in one of the following talents.',
    'magic_training': 'You gain three starting spells. You can learn additional spells through talents and class powers.',
  },
  'uk': {
    'warrior_initial_talents':
        'Ви стаєте Новачком у двох із наведених нижче талантів.',
    'armor_training': 'Ви стаєте Новачком у таланті Володіння обладунками.',
    'backstab': 'Коли ви атакуєте ціль з несподіваного боку або заскочивши її зненацька, можете спробувати завдати Удару в спину. Спершу використайте дію руху, щоб наблизитися до цілі. Пройдіть протиставлену перевірку Спритності (Скритність) проти Сприйняття (Зір) цілі. Якщо переможете, можете використати основну дію, щоб ударити ціль у спину, отримавши +2 до кидка атаки та +1d6 до шкоди. Не можна завдати Удару в спину ворогові, який уже був поруч із вами на початку вашого ходу. На 4-му рівні стає доступним уміння «Фінт».',
    'rogue_armor': 'Вам зручно в шкіряних обладунках. Шкіряні обладунки не зменшують вашу Швидкість і Спритність.',
    'rogue_initial_talent':
        'Ви стаєте Новачком в одному з наведених нижче талантів.',
    'arcane_lance': 'Тримаючи посох, ви можете здійснити особливу дистанційну атаку - Містичний спис. Вона розігрується як звичайна дистанційна атака, зокрема з можливістю подвигів. Атака використовує Магію (Містичний спис), має дальність 16 метрів і завдає 1d6 + Магія шкоди. Вона не потребує мани.',
    'mana_points': 'На початку у вас 10 + Магія + 1d6 очок мани. З кожним новим рівнем ви отримуєте ще 1d6 + Магія очок мани. Ману можна відновити відпочинком і медитацією.',
    'mage_initial_talent':
        'Ви стаєте Новачком в одному з наведених нижче талантів.',
    'magic_training': 'Ви отримуєте три початкові закляття. Додаткові закляття можна вивчити завдяки талантам і здібностям класу.',
  },
};

String getClassPowerName(String powerId, String languageCode) {
  return classPowerNameTranslations[languageCode]?[powerId] ??
      classPowerNameTranslations['en']?[powerId] ??
      powerId;
}

String getClassPowerDescription(String powerId, String languageCode) {
  return classPowerDescriptionTranslations[languageCode]?[powerId] ??
      classPowerDescriptionTranslations['en']?[powerId] ??
      '';
}
