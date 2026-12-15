//lib/data/l10n/stunt/stunt_translations.dart

import 'package:da_roller/models/stunts/stunt.dart';

// Names and descriptions of stunts, keyed by Stunt.nameId and
// Stunt.descriptionId.
const Map<String, Map<String, String>> stuntTranslations = {
  'en': {
    'stunt.skirmish.name': 'Skirmish',
    'stunt.skirmish.description':
        'You can move yourself or the target of your attack 2 meters in any '
        'direction for each stunt point you spend.',
    'stunt.rapid_reload.name': 'Rapid Reload',
    'stunt.rapid_reload.description':
        'You can immediately reload a missile weapon.',
    'stunt.stay_aware.name': 'Stay Aware',
    'stunt.stay_aware.description':
        'You take a moment to make sure you are mindful of everything going '
        'on around you. Make a TN 11 Perception test with the focus of your '
        'choice. If you succeed, the GM may tell you about something on the '
        'battlefield you had not noticed, or give you +1 on your next test. '
        'This bonus never stacks with any other test bonus except a focus, '
        'and must be used on your next test (even as the defender in an '
        'opposed test). It expires at the end of your next turn if unused.',
    'stunt.knock_prone.name': 'Knock Prone',
    'stunt.knock_prone.description':
        'You knock your enemy to the ground. Melee attacks against a prone '
        'enemy get +1 on the attack roll. Prone characters cannot run and '
        'must use a move action to stand up.',
    'stunt.defensive_stance.name': 'Defensive Stance',
    'stunt.defensive_stance.description':
        'Your attack sets you up for defense. You get +2 to your Defense '
        'until the start of your next turn.',
    'stunt.disarm.name': 'Disarm',
    'stunt.disarm.description':
        'You and your opponent make an opposed attack roll. These rolls do '
        'not generate stunt points. If you win, you knock your opponent\'s '
        'weapon away 1d6 + Strength meters in the direction of your choice.',
    'stunt.mighty_blow.name': 'Mighty Blow',
    'stunt.mighty_blow.description': 'You inflict an extra 1d6 damage.',
    'stunt.pierce_armor.name': 'Pierce Armor',
    'stunt.pierce_armor.description':
        'You find a chink in your opponent\'s armor. Their armor rating is '
        'halved (rounded down) against this attack.',
    'stunt.taunt.name': 'Taunt',
    'stunt.taunt.description':
        'You insult or distract an opponent of your choice within 10 meters. '
        'Make an opposed Communication (Deception) vs. Willpower '
        '(Self-Discipline) test. If you win, the target gets -1 on attack '
        'rolls and spellcasting rolls on their next turn.',
    'stunt.threaten.name': 'Threaten',
    'stunt.threaten.description':
        'You strike a threatening pose, challenging an opponent of your '
        'choice within 10 meters. Make an opposed Strength (Intimidation) '
        'vs. Willpower (Self-Discipline) test. If you win, they must attack '
        'you in some way (melee, missile, spell, etc.) on their next turn.',
    'stunt.lightning_attack.name': 'Lightning Attack',
    'stunt.lightning_attack.description':
        'You make a second attack against any enemy. A ranged attack needs a '
        'loaded missile weapon. If you roll doubles on this attack, you do '
        'not get any more stunt points.',
    'stunt.dual_strike.name': 'Dual Strike',
    'stunt.dual_strike.description':
        'Your attack is so strong it affects two targets. Choose a secondary '
        'target adjacent to you with a melee weapon, or within 6 meters of '
        'the primary target with a missile weapon. Apply your original '
        'attack roll to the secondary target. If you hit, you inflict your '
        'normal damage on it.',
    'stunt.seize_the_initiative.name': 'Seize the Initiative',
    'stunt.seize_the_initiative.description':
        'Your attack changes the tempo of the battle. You move to the top of '
        'the initiative order, so you may get another turn before some '
        'combatants act again. You stay at the top until someone else uses '
        'this stunt.',
    'stunt.lethal_blow.name': 'Lethal Blow',
    'stunt.lethal_blow.description': 'You inflict an extra 2d6 damage.',
    'stunt.powerful_casting.name': 'Powerful Casting',
    'stunt.powerful_casting.description':
        'Increase the spellpower of the spell by 1 for each stunt point you '
        'spend, up to a maximum of 3.',
    'stunt.skillful_casting.name': 'Skillful Casting',
    'stunt.skillful_casting.description':
        'Reduce the mana cost of the spell by 1. This can reduce the cost '
        'to 0.',
    'stunt.mighty_spell.name': 'Mighty Spell',
    'stunt.mighty_spell.description':
        'If the spell does damage, one target of the spell of your choice '
        'takes an extra 1d6 damage.',
    'stunt.mana_shield.name': 'Mana Shield',
    'stunt.mana_shield.description':
        'You use the residual mana of the spell to raise a protective '
        'shield. You get +2 to your Defense until the start of your next '
        'turn.',
    'stunt.fast_casting.name': 'Fast Casting',
    'stunt.fast_casting.description':
        'After you resolve this spell, you can immediately cast another '
        'spell. The second spell must have a casting time of a major action '
        'or less. If you roll doubles on the second casting roll, you do '
        'not get any more stunt points.',
    'stunt.imposing_spell.name': 'Imposing Spell',
    'stunt.imposing_spell.description':
        'The effects of the spell are more dramatic than usual. Until the '
        'start of your next turn, anyone trying to make a melee attack '
        'against you must succeed at a Willpower (Courage) test with a TN '
        'of 10 + your Magic. Those who fail must take a move or defend '
        'action instead.',
    'stunt.puncture.name': 'Puncture',
    'stunt.puncture.description':
        'Only if you have just backstabbed an opponent. You make a second '
        'Backstab attack against the same opponent. This attack does not '
        'generate stunt points.',
    'stunt.spell_lance.name': 'Spell Lance',
    'stunt.spell_lance.description':
        'After you hit an enemy with an Arcane Lance, you can cast a spell '
        'that costs no more than 3 mana points. You make the spell roll as '
        'normal.',
  },
  'uk': {
    'stunt.skirmish.name': 'Маневр',
    'stunt.skirmish.description':
        'За кожне витрачене очко трюку ви можете пересунути себе або ціль '
        'своєї атаки на 2 метри в будь-якому напрямку.',
    'stunt.rapid_reload.name': 'Швидке перезаряджання',
    'stunt.rapid_reload.description':
        'Ви можете негайно перезарядити стрілецьку зброю.',
    'stunt.stay_aware.name': 'Пильність',
    'stunt.stay_aware.description':
        'Ви на мить перевіряєте, що помічаєте все довкола. Пройдіть '
        'перевірку Сприйняття проти цільового числа 11 з фокусом на ваш вибір. У разі '
        'успіху майстер може підказати те, чого ви не помітили на полі бою, '
        'або дати +1 до вашої наступної перевірки. Цей бонус не складається '
        'з іншими бонусами, крім фокуса, і має бути використаний у наступній '
        'перевірці (навіть якщо ви захищаєтеся в протиставленій перевірці). '
        'Невикористаний бонус зникає наприкінці вашого наступного ходу.',
    'stunt.knock_prone.name': 'Збити з ніг',
    'stunt.knock_prone.description':
        'Ви збиваєте ворога з ніг. Атаки ближнього бою проти поваленого '
        'ворога отримують +1 до кидка атаки. Повалені персонажі не можуть '
        'бігти і мають витратити дію руху, щоб підвестися.',
    'stunt.defensive_stance.name': 'Оборонна стійка',
    'stunt.defensive_stance.description':
        'Атака готує вас до захисту. Ви отримуєте +2 до Захисту до початку '
        'вашого наступного ходу.',
    'stunt.disarm.name': 'Обеззброєння',
    'stunt.disarm.description':
        'Ви з супротивником робите протиставлені кидки атаки. Ці кидки не '
        'дають очок трюків. Якщо ви перемагаєте, то вибиваєте зброю '
        'супротивника і відкидаєте її на 1d6 + Сила метрів у будь-якому '
        'напрямку.',
    'stunt.mighty_blow.name': 'Могутній удар',
    'stunt.mighty_blow.description': 'Ви завдаєте додатково 1d6 шкоди.',
    'stunt.pierce_armor.name': 'Пробити обладунок',
    'stunt.pierce_armor.description':
        'Ви знаходите слабке місце в обладунку супротивника. Проти цієї '
        'атаки його рейтинг обладунку зменшується вдвічі (з округленням '
        'донизу).',
    'stunt.taunt.name': 'Насмішка',
    'stunt.taunt.description':
        'Ви ображаєте або відволікаєте супротивника на ваш вибір у межах 10 '
        'метрів. Пройдіть протиставлену перевірку Спілкування (Обман) проти '
        'Сили волі (Самодисципліна). Якщо ви перемагаєте, ціль отримує -1 до '
        'кидків атаки і чаклування у свій наступний хід.',
    'stunt.threaten.name': 'Погроза',
    'stunt.threaten.description':
        'Ви приймаєте загрозливу позу і кидаєте виклик супротивнику на ваш '
        'вибір у межах 10 метрів. Пройдіть протиставлену перевірку Сили '
        '(Залякування) проти Сили волі (Самодисципліна). Якщо ви '
        'перемагаєте, у свій наступний хід він має атакувати саме вас '
        '(ближнім боєм, пострілом, закляттям тощо).',
    'stunt.lightning_attack.name': 'Блискавична атака',
    'stunt.lightning_attack.description':
        'Ви робите ще одну атаку проти будь-якого ворога. Для дистанційної '
        'атаки зброя має бути заряджена. Якщо на цьому кидку атаки випадає '
        'дубль, нових очок трюків ви не отримуєте.',
    'stunt.dual_strike.name': 'Подвійний удар',
    'stunt.dual_strike.description':
        'Атака настільки сильна, що зачіпає дві цілі. Оберіть другу ціль: '
        'поруч із вами для зброї ближнього бою або в межах 6 метрів від '
        'першої цілі для стрілецької зброї. Застосуйте до другої цілі '
        'результат початкового кидка атаки. Якщо ви влучаєте, то завдаєте їй '
        'звичайної шкоди.',
    'stunt.seize_the_initiative.name': 'Перехопити ініціативу',
    'stunt.seize_the_initiative.description':
        'Атака змінює ритм бою. Ви переміщуєтеся на початок черги '
        'ініціативи, тож можете отримати ще один хід раніше за інших '
        'учасників. Ви лишаєтеся першим, доки хтось інший не використає цей '
        'трюк.',
    'stunt.lethal_blow.name': 'Смертельний удар',
    'stunt.lethal_blow.description': 'Ви завдаєте додатково 2d6 шкоди.',
    'stunt.powerful_casting.name': 'Потужне чаклування',
    'stunt.powerful_casting.description':
        'За кожне витрачене очко трюку сила заклинання зростає на 1, але не '
        'більше ніж на 3.',
    'stunt.skillful_casting.name': 'Вправне чаклування',
    'stunt.skillful_casting.description':
        'Вартість заклинання в мані зменшується на 1. Так вартість може '
        'знизитися до 0.',
    'stunt.mighty_spell.name': 'Могутнє заклинання',
    'stunt.mighty_spell.description':
        'Якщо заклинання завдає шкоди, одна ціль заклинання на ваш вибір '
        'отримує додатково 1d6 шкоди.',
    'stunt.mana_shield.name': 'Щит мани',
    'stunt.mana_shield.description':
        'Залишками мани заклинання ви здіймаєте захисний щит. Ви отримуєте '
        '+2 до Захисту до початку вашого наступного ходу.',
    'stunt.fast_casting.name': 'Швидке чаклування',
    'stunt.fast_casting.description':
        'Після того як заклинання подіє, ви можете негайно сотворити ще '
        'одне. Час сотворення другого заклинання - не більше за основну '
        'дію. Якщо на кидку чаклування другого заклинання випадає дубль, '
        'нових очок трюків ви не отримуєте.',
    'stunt.imposing_spell.name': 'Грізне заклинання',
    'stunt.imposing_spell.description':
        'Заклинання діє ефектніше, ніж зазвичай. До початку вашого '
        'наступного ходу кожен, хто хоче атакувати вас у ближньому бою, має '
        'пройти перевірку Сили волі (Відвага) проти цільового числа '
        '10 + ваша Магія. Хто її провалює, мусить відмовитися від атаки і '
        'натомість виконати дію руху або захисту.',
    'stunt.puncture.name': 'Пронизування',
    'stunt.puncture.description':
        'Лише якщо ви щойно вдарили супротивника в спину. Ви здійснюєте '
        'другу атаку Ударом у спину по тому самому супротивнику. Ця атака '
        'не дає очок трюків.',
    'stunt.spell_lance.name': 'Магічний спис',
    'stunt.spell_lance.description':
        'Влучивши у ворога Містичним списом, ви можете сотворити '
        'заклинання, що коштує не більше ніж 3 очки мани. Кидок чаклування '
        'ви робите як звичайно.',
  },
};

String getStuntText(String textId, String languageCode) {
  return stuntTranslations[languageCode]?[textId] ??
      stuntTranslations['en']?[textId] ??
      textId;
}

// The name of a stunt in the language of the app: its own name for a custom
// stunt.
String getStuntName(Stunt stunt, String languageCode) =>
    stunt.customName ?? getStuntText(stunt.nameId, languageCode);

// The description of a stunt; a custom stunt has its own.
String getStuntDescription(Stunt stunt, String languageCode) =>
    stunt.customDescription ?? getStuntText(stunt.descriptionId, languageCode);
