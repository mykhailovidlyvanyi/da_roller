//lib/data/l10n/action/action_translations.dart

// Names and descriptions of actions, by GameAction.id. Actions of class
// powers are in class_power_translations.dart. An action that a talent gives
// may have no description of its own: the talent rank describes it.
const Map<String, Map<String, String>> actionTranslations = {
  'en': {
    'action.melee_attack.name': 'Melee Attack',
    'action.melee_attack.description':
        'You attack an adjacent enemy, up to 2 yards away.',
    'action.improvised_attack.name': 'Improvised Attack',
    'action.improvised_attack.description': 'You hit an adjacent enemy with whatever is at hand: a chair, a bottle or the bow you are holding.',
    'action.ranged_attack.name': 'Ranged Attack',
    'action.ranged_attack.description':
        'You shoot or throw a weapon at a visible enemy within range.',
    'action.put_away_ranged_attack.name': 'Ranged Attack',
    'action.put_away_ranged_attack.description':
        'You shoot or throw a weapon at a visible enemy within range.',
    'action.all_out_attack.name': 'All-Out Attack',
    'action.all_out_attack.description': 'You attack an adjacent enemy in melee with all your might: +1 damage on a hit. Hit or miss, you take -1 Defence until your next turn.',
    'action.charge.name': 'Charge',
    'action.charge.description': 'You move up to half your Speed and attack an adjacent enemy in melee with +1 to the attack roll. You must move toward the enemy first, so you cannot charge one who is already adjacent.',
    'action.run.name': 'Run',
    'action.run.description': 'You move up to double your Speed.',
    'action.defend.name': 'Defend',
    'action.defend.description':
        'You get +2 Defence until the start of your next turn.',
    'action.heal.name': 'Heal',
    'action.heal.description': 'You give first aid to an adjacent ally, with bandages ready. On a success they regain Health equal to the dragon die + your Cunning. They cannot benefit from another Heal action until they take more damage.',
    'action.heroic_gesture.name': 'Heroic Gesture',
    'action.aim.name': 'Aim',
    'action.aim.description': 'If your next action is a melee or ranged attack, you get +1 to its attack roll.',
    'action.move.name': 'Move',
    'action.move.description': 'You move up to your Speed. Dropping prone, standing up, mounting, dismounting or entering a vehicle is a part of this action and takes half your Speed: the number shows what is left to move.',
    'action.off_hand_attack.name': 'Off-Hand Attack',
    'action.off_hand_stunt_attack.name': 'Off-Hand Attack (Stunt)',
    'action.off_hand_stunt_attack.description': 'You attack with your off-hand weapon when a stunt such as Lightning Attack gives you a second attack. It generates no stunt points.',
    'action.lightning_attack.name': 'Lightning Attack (Haste)',
    'action.lightning_attack.description': 'You make the second attack the Lightning Attack stunt gives you. While Haste lasts you can buy it several times a round. It generates no stunt points.',
    'action.reload.name': 'Reload',
    'action.reload.description':
        'You load your ranged weapon or ready the next one to throw.',
    'action.put_away_reload.name': 'Reload',
    'action.put_away_reload.description':
        'You load your ranged weapon or ready the next one to throw.',
    'action.single_weapon_stance.name': 'Activate: Single Weapon Style',
    'action.dual_weapon_stance.name': 'Activate: Dual Weapon Style',
    'action.polearm_stance.name': 'Activate: Polearm Style',
    'action.activate.name': 'Activate',
    'action.activate.description': 'You use an item or a power that needs activating, such as drinking a potion.',
    'action.guard_up.name': 'Guard Up',
    'action.guard_up.description': 'You get +1 or +2 Defence, as you choose, until the end of the round, and take the same penalty to all your tests, opposed ones too. Choose it before any major action this turn.',
    'action.stand_firm.name': 'Stand Firm',
    'action.stand_firm.description': 'Until the start of your next turn, an enemy who uses the Skirmish or Knock Prone stunt on you must first win an opposed test: their Strength (Might) against your Strength (Might) or Dexterity (Acrobatics). If you win, their stunt points are spent for nothing.',
    'action.press_the_attack.name': 'Press the Attack',
    'action.press_the_attack.description': 'Choose an adjacent enemy you are fighting in melee this turn. If they move away before the start of your next turn, you can follow them at once, up to your Speed, at no cost in actions.',
    'action.prepare.name': 'Prepare',
    'action.prepare.description': 'You choose a major action and end your turn. Until your next turn you can interrupt another character to take it, otherwise it is lost. You cannot prepare after a major action.',
    'action.draw.name': 'Draw',
    'action.draw.description': 'You draw a weapon, take out a potion or ready another stowed item. You can put away what you were holding.',
    'action.draw_bow.name': 'Draw the Bow or Crossbow',
    'action.draw_bow.description': 'You take the bow or crossbow in both hands and put away your other weapons and the shield. The shield and the styles of the weapons put away do not work until you draw them again.',
    'action.put_bow_away.name': 'Put the Bow or Crossbow Away',
    'action.put_bow_away.description': 'You put the bow or crossbow on your back and take up everything you have for your hands: the weapon, the shield or the second weapon.',
    'action.sense_emotions.name': 'Sense Emotions',
    'action.drop_prone.name': 'Drop Prone',
    'action.drop_prone.description': 'You drop to the ground. While prone you cannot run, and melee attacks against you get +1 to the attack roll.',
    'action.stand_up.name': 'Stand Up',
    'action.stand_up.description': 'You get back on your feet.',
    'action.mount.name': 'Mount',
    'action.mount.description':
        'You mount a horse or another animal next to you.',
    'action.dismount.name': 'Dismount',
    'action.dismount.description':
        'You get off your mount and are on foot again.',
    'action.light_orb.name': 'Orb of Light',
    'action.small_flame.name': 'Small Flame',
  },
  'uk': {
    'action.melee_attack.name': 'Атака в ближньому бою',
    'action.melee_attack.description':
        'Ви атакуєте суміжного ворога - не далі ніж за 2 метри.',
    'action.improvised_attack.name': 'Атака імпровізованою зброєю',
    'action.improvised_attack.description': 'Ви б\'єте суміжного ворога тим, що є під рукою: стільцем, пляшкою чи луком, який тримаєте.',
    'action.ranged_attack.name': 'Атака на відстані',
    'action.ranged_attack.description':
        'Ви стріляєте або кидаєте зброю у видимого ворога в межах дальності.',
    'action.put_away_ranged_attack.name': 'Атака на відстані',
    'action.put_away_ranged_attack.description':
        'Ви стріляєте або кидаєте зброю у видимого ворога в межах дальності.',
    'action.all_out_attack.name': 'Тотальна атака',
    'action.all_out_attack.description': 'Ви щосили атакуєте суміжного ворога в ближньому бою: +1 до шкоди при влучанні. Навіть якщо схибите, отримуєте -1 до Захисту до свого наступного ходу.',
    'action.charge.name': 'Натиск',
    'action.charge.description': 'Ви рухаєтеся на відстань до половини Швидкості й атакуєте суміжного ворога в ближньому бою з +1 до кидка атаки. Спершу треба рухатися до ворога, тож на того, хто вже стоїть поруч, Натиском напасти не можна.',
    'action.run.name': 'Біг',
    'action.run.description':
        'Ви рухаєтеся на відстань до подвоєної Швидкості.',
    'action.defend.name': 'Оборона',
    'action.defend.description':
        'Ви отримуєте +2 до Захисту до початку свого наступного ходу.',
    'action.heal.name': 'Лікування',
    'action.heal.description': "Ви надаєте першу допомогу суміжному союзнику, маючи напоготові бинти. При успіху він відновлює Здоров'я, що дорівнює кубику дракона + ваша Хитрість. Наступна дія лікування допоможе йому лише після нової шкоди.",
    'action.heroic_gesture.name': 'Героїчний жест',
    'action.aim.name': 'Прицілювання',
    'action.aim.description': 'Якщо ваша наступна дія - атака в ближньому бою чи на відстані, ви отримуєте +1 до кидка атаки.',
    'action.move.name': 'Рух',
    'action.move.description': 'Ви рухаєтеся на відстань до своєї Швидкості. Лягти, встати, сісти верхи, спішитися чи сісти в транспорт - частина цієї дії, яка забирає половину Швидкості: число показує, скільки ще можна пройти.',
    'action.off_hand_attack.name': 'Атака додатковою зброєю',
    'action.off_hand_stunt_attack.name': 'Атака додатковою зброєю (трюк)',
    'action.off_hand_stunt_attack.description': 'Ви атакуєте додатковою зброєю, коли трюк, наприклад «Блискавична атака», дає вам другу атаку. Вона не дає очок трюків.',
    'action.lightning_attack.name': 'Блискавична атака (Прискорення)',
    'action.lightning_attack.description': 'Ви робите другу атаку, яку дає трюк «Блискавична атака». Поки діє Прискорення, його можна купувати кілька разів за раунд. Ця атака не дає очок трюків.',
    'action.reload.name': 'Перезаряджання',
    'action.reload.description':
        'Ви заряджаєте зброю дальнього бою або готуєте наступну метальну.',
    'action.put_away_reload.name': 'Перезаряджання',
    'action.put_away_reload.description':
        'Ви заряджаєте зброю дальнього бою або готуєте наступну метальну.',
    'action.single_weapon_stance.name': 'Активація: Стиль однієї зброї',
    'action.dual_weapon_stance.name': 'Активація: Стиль парної зброї',
    'action.polearm_stance.name': 'Активація: Стиль древкової зброї',
    'action.activate.name': 'Активація',
    'action.activate.description': 'Ви використовуєте предмет або вміння, що потребує активації, наприклад випиваєте зілля.',
    'action.guard_up.name': 'Підняти захист',
    'action.guard_up.description': 'Ви отримуєте +1 або +2 до Захисту, на ваш вибір, до кінця раунду і такий самий штраф до всіх перевірок, зокрема протилежних. Оберіть цю дію до будь-якої основної дії в цьому ході.',
    'action.stand_firm.name': 'Стояти твердо',
    'action.stand_firm.description': "До початку вашого наступного ходу ворог, що застосовує проти вас трюк «Маневр» або «Збити з ніг», спершу має виграти протилежну перевірку: його Сила (Міць) проти вашої Сили (Міць) або Спритності (Акробатика). Якщо виграєте ви, його очки трюків витрачено марно.",
    'action.press_the_attack.name': 'Тиснути на ворога',
    'action.press_the_attack.description': 'Оберіть суміжного ворога, з яким б\'єтеся в ближньому бою в цьому ході. Якщо він відійде до початку вашого наступного ходу, ви можете одразу рушити за ним на відстань до своєї Швидкості, не витрачаючи дій.',
    'action.prepare.name': 'Підготовка',
    'action.prepare.description': 'Ви обираєте основну дію і завершуєте хід. До свого наступного ходу ви можете перервати іншого персонажа й виконати її, інакше її втрачено. Підготуватися після основної дії не можна.',
    'action.draw.name': 'Дістати',
    'action.draw.description': 'Ви дістаєте зброю, зілля чи інший схований предмет. Водночас можна сховати те, що було в руці.',
    'action.draw_bow.name': 'Дістати лук чи арбалет',
    'action.draw_bow.description': 'Ви берете лук чи арбалет в обидві руки й ховаєте іншу зброю та щит. Щит і стилі схованої зброї не діють, доки ви не дістанете їх знову.',
    'action.put_bow_away.name': 'Сховати лук чи арбалет',
    'action.put_bow_away.description': 'Ви вішаєте лук чи арбалет за спину й берете все, що маєте для рук: зброю, щит або другу зброю.',
    'action.sense_emotions.name': 'Відчути емоції',
    'action.drop_prone.name': 'Лягти',
    'action.drop_prone.description': 'Ви падаєте на землю. Лежачи ви не можете бігти, а атаки ближнього бою проти вас отримують +1 до кидка атаки.',
    'action.stand_up.name': 'Встати',
    'action.stand_up.description': 'Ви знову стоїте на ногах.',
    'action.mount.name': 'Сісти верхи',
    'action.mount.description':
        'Ви сідаєте на коня чи іншу тварину поруч із вами.',
    'action.dismount.name': 'Спішитися',
    'action.dismount.description':
        'Ви злазите зі скакуна й далі рухаєтеся пішки.',
    'action.light_orb.name': 'Світлова куля',
    'action.small_flame.name': 'Вогник у долоні',
  },
};

String getActionName(String actionId, String languageCode) =>
    _text('action.$actionId.name', languageCode) ?? actionId;

// Null when only the talent rank describes the action.
String? getActionDescription(String actionId, String languageCode) =>
    _text('action.$actionId.description', languageCode);

String? _text(String textId, String languageCode) =>
    actionTranslations[languageCode]?[textId] ??
    actionTranslations['en']?[textId];
