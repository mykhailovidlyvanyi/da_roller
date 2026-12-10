//lib/data/l10n/stunt/stunt_translations.dart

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
  },
  'pt': {
    'stunt.skirmish.name': 'Escaramuça',
    'stunt.skirmish.description':
        'Você pode se mover ou mover o alvo do seu ataque 2 metros em '
        'qualquer direção para cada PF que gastar.',
    'stunt.rapid_reload.name': 'Recarga Rápida',
    'stunt.rapid_reload.description':
        'Você pode recarregar uma arma de projétil imediatamente.',
    'stunt.stay_aware.name': 'Ficar Alerta',
    'stunt.stay_aware.description':
        'Você gasta um momento para se certificar de que está atento a tudo '
        'ao seu redor. Faça um teste de Percepção contra NA 11 com o foco de '
        'sua escolha. Se tiver sucesso, o mestre pode avisá-lo de algo que '
        'você não notou no campo de batalha, ou dar-lhe +1 no próximo teste. '
        'Este bônus não se acumula com outros bônus, exceto um foco, e deve '
        'ser usado no próximo teste (mesmo como defensor em um teste '
        'oposto). Ele expira no fim do seu próximo turno se não for usado.',
    'stunt.knock_prone.name': 'Derrubar',
    'stunt.knock_prone.description':
        'Você derruba seu inimigo no chão. Ataques corpo-a-corpo contra um '
        'inimigo derrubado recebem +1 na rolagem de ataque. Personagens '
        'derrubados não podem correr e devem usar uma ação de movimento para '
        'ficar em pé.',
    'stunt.defensive_stance.name': 'Postura Defensiva',
    'stunt.defensive_stance.description':
        'Seu ataque deixa-o preparado para a defesa. Você recebe +2 em sua '
        'Defesa até o início do seu próximo turno.',
    'stunt.disarm.name': 'Desarmar',
    'stunt.disarm.description':
        'Você e seu oponente fazem uma rolagem de ataque oposta. Essas '
        'rolagens não geram pontos de façanha. Se você vencer, arranca a '
        'arma do oponente e joga-a a 1d6 + Força metros, na direção que '
        'quiser.',
    'stunt.mighty_blow.name': 'Golpe Poderoso',
    'stunt.mighty_blow.description': 'Você causa +1d6 de dano.',
    'stunt.pierce_armor.name': 'Penetrar Armadura',
    'stunt.pierce_armor.description':
        'Você encontra uma falha na armadura do oponente. O valor de '
        'armadura dele é dividido pela metade (arredondado para baixo) '
        'contra este ataque.',
    'stunt.taunt.name': 'Insultar',
    'stunt.taunt.description':
        'Você insulta ou distrai um oponente à sua escolha a até 10 metros. '
        'Faça um teste oposto de Comunicação (Enganação) contra Vontade '
        '(Disciplina). Se vencer, o alvo sofre -1 em rolagens de ataque e de '
        'lançamento de feitiços no próximo turno dele.',
    'stunt.threaten.name': 'Ameaçar',
    'stunt.threaten.description':
        'Você assume uma postura ameaçadora, desafiando um oponente à sua '
        'escolha a até 10 metros. Faça um teste oposto de Força '
        '(Intimidação) contra Vontade (Disciplina). Se vencer, ele deve '
        'atacá-lo de alguma forma (corpo-a-corpo, projétil, feitiço etc.) no '
        'próximo turno dele.',
    'stunt.lightning_attack.name': 'Ataque Relâmpago',
    'stunt.lightning_attack.description':
        'Você faz um ataque contra um inimigo qualquer. Para um ataque à '
        'distância, precisa de um projétil carregado. Se obtiver um número '
        'duplo nesta rolagem, não recebe mais pontos de façanha.',
    'stunt.dual_strike.name': 'Golpe Duplo',
    'stunt.dual_strike.description':
        'Seu ataque é tão forte que afeta dois alvos. Escolha um alvo '
        'secundário adjacente a você, com arma corpo-a-corpo, ou a até 6 '
        'metros do alvo primário, com arma de projétil. Aplique a rolagem de '
        'ataque original ao alvo secundário. Se acertá-lo, causa seu dano '
        'normal contra ele.',
    'stunt.seize_the_initiative.name': 'Tomar a Iniciativa',
    'stunt.seize_the_initiative.description':
        'Seu ataque muda o ritmo da batalha. Você passa para o topo da ordem '
        'de iniciativa, podendo ter outro turno antes que alguns combatentes '
        'ajam de novo. Você permanece no topo até que outra pessoa use esta '
        'façanha.',
    'stunt.lethal_blow.name': 'Golpe Letal',
    'stunt.lethal_blow.description': 'Você causa +2d6 de dano extra.',
  },
};

String getStuntText(String textId, String languageCode) {
  return stuntTranslations[languageCode]?[textId] ??
      stuntTranslations['en']?[textId] ??
      textId;
}
