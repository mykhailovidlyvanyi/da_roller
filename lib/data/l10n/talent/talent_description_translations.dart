//lib/data/l10n/talent/talent_description_translations.dart

const Map<String, Map<String, String>> talentDescriptionTranslations = {
  'en': {
    // Scouting
    'talent.scouting.description':
        'You are skilled in the art of advanced reconnaissance.',
    'talent.scouting.novice': 'You can use the local terrain to your advantage. If you fail a DEXTERITY (STEALTH) test, you can reroll it, but you must keep the result of the second roll.',
    'talent.scouting.expert': 'You know how to catch your enemies off guard. You can perform the Seize the Initiative stunt for 2 SP instead of the usual 4.',
    'talent.scouting.master': 'You are a skilled observer. If you fail a PERCEPTION (SEEING) test, you can reroll it, but you must keep the result of the second roll.',

    // Surgery
    'talent.surgery.description': 'You can treat wounds and illnesses.',
    'talent.surgery.novice': 'You have trained in the art of surgery, and your treatment is quick and efficient. The Heal action is a minor action for you.',
    'talent.surgery.expert': 'You have the hands of a healer. When you use the Heal action, your ally regains Health equal to twice the Dragon Die result + your Cunning.',
    'talent.surgery.master': 'Your healing ability is legendary. When you use the Heal action, your ally regains Health equal to three times the Dragon Die result + your Cunning.',

    // Command
    'talent.command.description': 'You are a natural-born leader.',
    'talent.command.novice': 'Your presence inspires your allies. If you use a major action to make a heroic gesture (raising your sword, shouting a battle cry, waving a banner, and so on), your allies receive a +1 bonus to WILLPOWER (COURAGE) tests for the rest of the encounter.',
    'talent.command.expert': 'Your allies follow your example. Any NPCs you lead receive a +1 bonus to initiative rolls.',
    'talent.command.master': 'When you stand firm, your allies stand with you. When you lead NPCs in an encounter, they do not have to make a WILLPOWER (MORALE) test until more than two-thirds of the combatants on your side are out of the fight (dead or incapacitated). If you leave the fight or fall in battle, this benefit is lost.',

    // Knowledge
    'talent.knowledge.description': 'You have an inquisitive mind that easily absorbs facts, and you have also studied extensively.',
    'talent.knowledge.novice': 'When you succeed on a CUNNING test with a knowledge focus, the GM must provide one additional piece of information about the subject. A knowledge focus is any Cunning focus containing the word "Knowledge", such as Cultural Knowledge or Historical Knowledge. The GM determines the additional information, which may or may not be relevant to the original question.',
    'talent.knowledge.expert': 'You are a skilled researcher. When you make CUNNING (RESEARCH) tests as part of an advanced test, you receive a +1 bonus to the result of each Dragon Die. Advanced tests are explained on page 203.',
    'talent.knowledge.master': 'You have two areas of expertise. Choose any two of your knowledge focuses. When making tests using those focuses, you can reroll a failed test, but you must keep the result of the second roll.',

    // Contacts
    'talent.contacts.description':
        'You know many people, sometimes in the most unlikely places.',
    'talent.contacts.novice': 'You can try to turn an NPC into a contact by succeeding on a COMMUNICATION (PERSUASION) test. The GM determines the TN based on how likely it is that you know the NPC or have mutual friends. The farther the NPC is from your homeland or social class, the harder the test becomes. A contact will be friendly toward you, but will not go out of their way to help without additional motivation. You cannot turn an NPC who already dislikes you or is your enemy into a contact.',
    'talent.contacts.expert': 'Once you have established a contact, you can try to obtain a favor by succeeding on another COMMUNICATION (PERSUASION) test. The TN depends on the nature of the favor and the risk it poses to the contact.',
    'talent.contacts.master': 'You can turn an acquaintance into an ally by demonstrating your loyalty. If you do a significant favor for a contact, they will treat you as a friend when you ask them for favors. They will go out of their way to help you and be willing to put themselves in danger for you.',

    // Rune Crafting
    'talent.rune_crafting.description': 'You are a trained enchanter, capable of inscribing runes on armor and weapons.',
    'talent.rune_crafting.novice': 'You can inscribe a novice rune on a suit of armor or a weapon. A novice-rank rune takes 2 hours to inscribe. You can create it more quickly with a successful TN 13 CUNNING (ENCHANTMENT) test. Each degree of success reduces the time by 15 minutes. For example, if the Dragon Die result is 3, you could create the rune 45 minutes faster.',
    'talent.rune_crafting.expert': 'You can inscribe an expert-rank rune on a suit of armor or a weapon. An expert-rank rune takes 3 hours to inscribe. You can create it more quickly with a successful TN 15 CUNNING (ENCHANTMENT) test. Each degree of success on the Dragon Die reduces the time by 15 minutes.',
    'talent.rune_crafting.master': 'You can inscribe a master-rank rune on a suit of armor or a weapon. A master-rank rune takes 4 hours to inscribe. You can create it more quickly with a successful TN 17 CUNNING (ENCHANTMENT) test. Each degree of success on the Dragon Die reduces the time by 15 minutes.',

    // Two-Handed Style
    'talent.two_handed_style.description':
        'You are deadly with two-handed melee weapons.',
    'talent.two_handed_style.novice': 'The size of your weapon and the force of your attacks make your enemies retreat. When you hit with a melee attack using a two-handed weapon, you can move the target 2 yards in any direction.',
    'talent.two_handed_style.expert': 'You can deliver terrifying blows with your weapon. You can perform the Mighty Blow stunt for 1 SP instead of the usual 2 when using a two-handed weapon.',
    'talent.two_handed_style.master': 'You and your weapon are one. When using a two-handed weapon, you can choose to reroll your damage, but you must keep the new result.',

    // Dual Weapon Style
    'talent.dual_weapon_style.description': 'You can fight with a weapon in your primary hand (your primary weapon) and another in your other hand (your off-hand weapon). Neither weapon can be two-handed, and the off-hand weapon has a Minimum Strength requirement 2 points higher than normal (for example, you need Strength 1 to use a shortsword as an off-hand weapon). Unless stated otherwise, your attacks are made with your primary weapon.',
    'talent.dual_weapon_style.novice': 'Using two weapons can help you attack or defend. If you take the Activate action, you can gain either a +1 bonus to your melee attack rolls or a +1 bonus to Defense against melee attacks until the end of the encounter. You can switch the bonus by taking another Activate action.',
    'talent.dual_weapon_style.expert': 'You can perform the Lightning Attack stunt for 2 SP instead of the usual 3, but the second attack must be made with your off-hand weapon.',
    'talent.dual_weapon_style.master': 'If you make a melee attack with your primary weapon and are not charging, you can make another attack with your off-hand weapon as a minor action. The second attack does not generate stunt points, and adds only half your Strength (rounded down) to the damage.',

    // Polearm Style
    'talent.polearm_style.description': 'Polearms can be awkward to use, but not in your hands. You can use this style to fight with any weapon from the polearms group or with a pike (from the spears group).',
    'talent.polearm_style.novice': 'You can use the length of your weapon to your advantage. You treat enemies up to 4 yards away as if they were adjacent to you, allowing you to make melee attacks against them (they cannot do the same unless they also have this talent). If an ally is between you and your opponent, you can still attack. In fact, this is a common tactic.',
    'talent.polearm_style.expert': 'If you have a chance to prepare, you are difficult to move. You can prepare yourself with an Activate action. Until the end of the encounter, any opponent who attempts to use the Skirmish stunt or the novice degree of the Two-Handed Style talent against you must first make an opposed attack roll. If you win, your opponent fails to move you and spends their stunt point(s). If your opponent wins, they can perform the Skirmish stunt.',
    'talent.polearm_style.master': 'You make the most of your weapon’s features. If you are wielding a military fork or a two-handed spear, you can perform the Pierce Armor stunt for 1 SP instead of the usual 2. If you are wielding a halberd or a glaive, you can perform the Knock Prone stunt for 1 SP instead of the usual 2. In addition, mounted combatants attacking you do not receive the +1 bonus for fighting an opponent on foot.',

    // Weapon and Shield Style
    'talent.weapon_and_shield_style.description': 'You have been trained to fight with a one-handed melee weapon and a shield.',
    'talent.weapon_and_shield_style.novice': 'You can use shields of all sizes. You receive the full Defense bonus when using a shield.',
    'talent.weapon_and_shield_style.expert': 'You know how to make the most of your shield. You can perform the Defensive Stance stunt for 1 SP instead of the usual 2.',
    'talent.weapon_and_shield_style.master': 'Your opponents have to work hard to get past your defenses. The shield bonus of any shield you use increases by 1.',

    // Single Weapon Style
    'talent.single_weapon_style.description':
        'You can fight effectively using only a one-handed melee weapon.',
    'talent.single_weapon_style.novice': 'Fighting with a single weapon requires extra concentration. If you take the Activate action, you receive a +1 bonus to Defense until the end of the encounter while fighting with this style.',
    'talent.single_weapon_style.expert': 'You can create a veritable web of steel around yourself with a single weapon. Your Defense bonus increases to +2 while fighting with this style.',
    'talent.single_weapon_style.master': 'You know how to fight multiple enemies at once. Opponents making melee attacks against you never receive a bonus to their attack rolls for outnumbering you.',

    // Archery Style
    'talent.archery_style.description':
        'You know how to use bows and crossbows.',
    'talent.archery_style.novice': 'Your aim is true. When you take the Aim action while using a bow or crossbow, you receive a +2 bonus to your attack roll instead of just +1.',
    'talent.archery_style.expert': 'Thanks to long hours of practice, you can reload faster than ordinary archers. You can reload a bow as a free action and a crossbow as a minor action.',
    'talent.archery_style.master': 'When firing a bow or crossbow, you can perform the Lightning Attack stunt for 2 SP instead of 3. If you are using a crossbow, you must also perform the Rapid Reload stunt to benefit from this, since you need a loaded weapon to use Lightning Attack.',

    // Thrown Weapon Style
    'talent.thrown_weapon_style.description':
        'You are skilled at throwing weapons.',
    'talent.thrown_weapon_style.novice': 'Your aim is exceptional. You receive a +1 bonus to attack rolls when throwing weapons.',
    'talent.thrown_weapon_style.expert': 'You can ready a thrown weapon in an instant. You can reload a thrown weapon as a free action instead of a minor action.',
    'talent.thrown_weapon_style.master': 'When you perform the Pierce Armor stunt, your damage is penetrating. The stunt normally halves your opponent’s Armor Rating, but penetrating damage ignores Armor Rating completely.',

    // Mounted Combat Style
    'talent.mounted_combat_style.description': 'You are trained in horsemanship and skilled at fighting while mounted.',
    'talent.mounted_combat_style.note': 'Two-handed weapons and longbows cannot be used while mounted by anyone, not just those with this talent. If you try, these weapons count as improvised weapons.',
    'talent.mounted_combat_style.novice': 'You can use your mount’s mobility to your advantage in combat. When mounted and taking a Move action, you can move part of your allowed distance, then use your major action to make a melee or ranged attack, and then move the rest of your allowed distance. The total distance traveled cannot exceed your mount’s Speed.',
    'talent.mounted_combat_style.expert': 'Your mounted attack is devastating. You can move at your mount’s full Speed when taking an Attack action, and you inflict +1 damage on a hit.',
    'talent.mounted_combat_style.master': 'You and your mount are one. The Knock Prone stunt cannot dismount you.',

    // Unarmed Style
    'talent.unarmed_style.description':
        'You know a thing or two about brawling.',
    'talent.unarmed_style.novice': 'Your hands are as hard as iron. When you attack with your fist, you inflict 1d6 damage instead of 1d3.',
    'talent.unarmed_style.expert': 'Your punches can knock down even the toughest enemy. You can perform the Knock Prone maneuver for 1 SP instead of the usual 2 when attacking with your fists or a gauntlet.',
    'talent.unarmed_style.master': 'You cannot be disarmed, but the same cannot be said of your opponents. When you perform the Disarm stunt, you gain a +2 bonus to your attack roll in the opposed test.',

    // Trap-Making
    'talent.trap_making.description': 'You have learned to create devices to injure and capture your enemies. See TRAP-MAKING in Chapter 4: Equipment for more details on using this talent.',
    'talent.trap_making.novice': 'You know how to set and disarm simple traps with up to 2d6 base damage and one additional effect (you can choose a different additional effect for each trap you set). You receive a +1 bonus to understand and disarm traps prepared by others.',
    'talent.trap_making.expert': 'You know how to set and disarm dangerous and complex traps with up to 4d6 base damage and up to two additional effects each. You receive a +2 bonus to understand and disarm traps prepared by others.',
    'talent.trap_making.master': 'You know how to set and disarm diabolical and deadly traps with up to 6d6 base damage and unlimited additional effects. You receive a +3 bonus to understand and disarm traps prepared by others.',

    // Poison-Making
    'talent.poison_making.description': 'You have survived the dangerous training required to make and use poisons and other useful but dangerous compounds. See THE ART OF POISONING in Chapter 4: Equipment for more details on using this talent.',
    'talent.poison_making.novice': 'You know how to prepare poisons and use them without endangering yourself. Choose two basic poisons that you know how to make from memory. You learn to make other basic poisons as you discover their recipes.',
    'talent.poison_making.expert': 'You have learned to prepare more effective and more dangerous poisons. You have also learned to make grenades. Choose one intermediate poison or one grenade that you know how to make from memory. You learn to make other intermediate poisons and grenades as you discover their recipes.',
    'talent.poison_making.master': 'You have learned to prepare the deadliest poisons known in Thedas. Choose one advanced poison that you know how to make from memory. You learn to make other advanced poisons as you discover their recipes.',

    // Carousing
    'talent.carousing.description': 'You take your fun seriously.',
    'talent.carousing.novice': 'You drink more than everyone else and still stay sober. When you make CONSTITUTION (DRINKING) tests as part of an advanced test, you receive a +1 bonus to the result of each Dragon Die. This allows you to reach the success threshold more quickly.',
    'talent.carousing.expert': 'The tavern is your second home. Choose one focus between Gambling and Seduction. If you fail a COMMUNICATION test using the chosen focus, you can reroll it, but must keep the result of the second roll.',
    'talent.carousing.master': 'When you are having fun, you (think you) are invincible! Choose one roleplaying stunt between Flirt and Tower of Will. You can perform that stunt for 3 SP instead of the usual 4 SP, and receive a +1 bonus to the opposed roll for that stunt. For example, if you choose Tower of Will, your bonus to opposed tests is +2 instead of +1.',

    // Thievery
    'talent.thievery.description':
        'What is yours is yours. What belongs to others is yours too.',
    'talent.thievery.novice': 'Locks are no problem for you. If you fail a DEXTERITY (LOCKPICKING) test, you can reroll it, but must accept the new result.',
    'talent.thievery.expert': 'You know many kinds of traps. If you fail a DEXTERITY (TRAPS) test, you can reroll it, but must accept the new result.',
    'talent.thievery.master': 'You know how to find what is hidden. If you fail a PERCEPTION (SEARCHING) test, you can reroll it, but must accept the new result.',

    // Riding
    'talent.riding.description': 'You are a skilled rider and know how to handle horses and pack animals with ease.',
    'talent.riding.novice': 'You can leap into the saddle quickly. Mounting is a free action for you.',
    'talent.riding.expert': 'You ride like the wind. When you ride a mount, it receives a +2 bonus to Speed.',
    'talent.riding.master': 'You were born in the saddle. Add +1 to your Defense while mounted. You can also reroll a failed DEXTERITY (RIDING) test, but must accept the result of the second roll.',

    // Intrigue
    'talent.intrigue.description': 'You are a master of secrets.',
    'talent.intrigue.novice': 'You know how to play the Game. Choose one COMMUNICATION focus between Etiquette, Deception, and Seduction. If you fail a Communication test using the chosen focus, you can reroll it, but must keep the result of the second roll.',
    'talent.intrigue.expert': 'You always get more information than you give away. You can perform the roleplaying stunt And Another Thing for 1 SP instead of the usual 2. In addition, you receive a +1 bonus to any other tests allowed by the stunt.',
    'talent.intrigue.master': 'You know how to end a conversation. You can perform the roleplaying stunt Stunned Silence for 2 SP instead of the usual 3. In addition, you have the opportunity to turn a roleplaying encounter into a combat encounter. If you do, you and one additional ally per extra stunt point you spend can act in the first round of combat. Everyone else is surprised.',

    // Linguistics
    'talent.linguistics.description': 'You learn new languages easily. Some of the listed languages are spoken in distant lands beyond Ferelden and are rarely heard here. When you learn a new language, you learn to speak and read it, with two exceptions. Ancient Tevene is rarely spoken outside Tevinter. Elven is only spoken, as its Keepers strive to keep it alive.',
    'talent.linguistics.novice': 'You learn one additional language from the following list: Dwarven, Ander, Antivan, Arcanum, Elven, Trade Tongue, Orlesian, Qunlat, Rivaini, and Ancient Tevene.',
    'talent.linguistics.expert': 'You learn to speak one additional language from the list above. You can also imitate a specific dialect with a successful COMMUNICATION (PERFORMANCE) test.',
    'talent.linguistics.master': 'You learn two additional languages from the list above. You can also choose any language you know and speak it like a native, without an accent.',

    // Creation Magic
    'talent.creation_magic.description':
        'You have delved into the secrets of Creation magic.',
    'talent.creation_magic.novice': 'You can summon an orb of light without spending mana points. The orb floats near your shoulder until dismissed, illuminating a 10-meter radius around you with the brightness of a lantern. Summoning and dismissing the orb are free actions.',
    'talent.creation_magic.expert': 'Your knowledge of Creation magic is deep. When you cast a Creation spell, its mana point cost is reduced by 1, to a minimum of 1. You also gain a new Creation spell.',
    'talent.creation_magic.master': 'Creation magic flows through you, granting you a +1 bonus to Defense. You also gain a new Creation spell.',

    // Entropy Magic
    'talent.entropy_magic.description':
        'You have delved into the secrets of Entropy magic.',
    'talent.entropy_magic.novice': 'You gain the sight of death. When someone you can see drops to 0 Health, you know how many rounds will pass before they die.',
    'talent.entropy_magic.expert': 'When you cast an Entropy spell, its mana point cost is reduced by 1, to a minimum of 1. You also gain a new Entropy spell.',
    'talent.entropy_magic.master': 'Entropy magic is so strong within you that opponents making melee attacks against you suffer a -1 penalty to Strength. You also gain a new Entropy spell.',

    // Spirit Magic
    'talent.spirit_magic.description':
        'You have delved into the secrets of Spirit magic.',
    'talent.spirit_magic.novice': 'You can sense the general emotional state of an intelligent creature (angry, confused, or happy, for example) within 6 meters as a minor action.',
    'talent.spirit_magic.expert': 'Your knowledge of Spirit magic is deep. When you cast a Spirit spell, its mana point cost is reduced by 1, to a minimum of 1. You also gain a new Spirit spell.',
    'talent.spirit_magic.master': 'Mana flows through you like a river. When you roll to recover mana points, you can reroll the result, but must accept the new result. You also gain a new Spirit spell.',

    // Primal Magic
    'talent.primal_magic.description':
        'You have delved into the secrets of Primal magic.',
    'talent.primal_magic.novice': 'You can create a small flame in your hand. The flame cannot be used in combat, but can set mundane items on fire. Creating or dismissing the flame is a free action and does not consume mana points.',
    'talent.primal_magic.expert': 'Your knowledge of Primal magic is deep. When you cast a Primal spell, its mana point cost is reduced by 1, to a minimum of 1. You also gain a new Primal spell.',
    'talent.primal_magic.master': 'You overflow with Primal magic. When you perform the Mighty Spell stunt with a Primal spell, you can inflict the stunt’s extra damage on more than one target of the spell. This costs 1 SP per additional target (so 3 SP to affect two targets, 4 SP to affect three, and so on). You also gain a new Primal spell.',

    // Music
    'talent.music.description': 'You have a natural talent for music.',
    'talent.music.novice': 'You know how to play an instrument, sing, write, and read musical scores.',
    'talent.music.expert': 'Your musical journey continues. You know how to play a number of instruments equal to your Communication.',
    'talent.music.master': 'You are a true virtuoso. You know how to play all common instruments in Thedas. If you encounter a more exotic instrument, you can learn to play it with 1d6 weeks of practice.',

    // Observation
    'talent.observation.description': 'You have a keen eye for detail.',
    'talent.observation.novice': 'You notice things others miss. Choose one focus between Empathy and Seeing. If you fail a PERCEPTION test using the chosen focus, you can reroll it, but must keep the result of the second roll.',
    'talent.observation.expert': 'Your observations lead you to understand things. You can perform the exploration stunt That Makes Me Wonder for 2 SP instead of the usual 3.',
    'talent.observation.master': 'Nothing escapes your notice. You can perform the exploration stunt That\'s Just Wrong for 2 SP instead of the usual 3. In addition, the stunt grants you a +2 bonus instead of +1.',

    // Oratory
    'talent.oratory.description':
        'You are a skilled orator who can influence others with your words.',
    'talent.oratory.novice': 'You know how to manipulate a crowd. If you fail a COMMUNICATION (PERSUASION) test when trying to convince a group, you can reroll it, but must keep the result of the second roll. You cannot reroll when trying to persuade an individual.',
    'talent.oratory.expert': 'Your words are like magic. Whenever you perform the roleplaying stunt Sway the Crowd, you affect three additional people instead of one.',
    'talent.oratory.master': 'You know how to stir up a crowd. If you succeed on a COMMUNICATION (PERSUASION) test when addressing a group and the result of your Dragon Die is 5 or 6, you incite them to action. You do not control exactly what they do, although you can do so with COMMUNICATION (LEADERSHIP) tests, but they accept your words and act',

    // Quick Reflexes
    'talent.quick_reflexes.description':
        'You react to threats quickly and instinctively.',
    'talent.quick_reflexes.novice': 'You can prepare for action in an instant. Once per round, you can take the Prepare action as a free action on your turn.',
    'talent.quick_reflexes.expert': 'You can drop to the ground or get back up in the blink of an eye. You can go prone or stand up as a free action. Normally, these actions can only be taken as part of a Move action.',
    'talent.quick_reflexes.master': 'You are very difficult to catch off guard. You can reroll your initiative at the start of a combat encounter, but must accept the result of the second roll.',

    // Armor Training
    'talent.armor_training.description': 'You have learned to fight while wearing armor. You suffer the armor penalty only to your Speed, while those without this talent suffer it to all tests and statistics based on Dexterity (including Speed).',
    'talent.armor_training.novice': 'You can wear leather armor and mail without suffering a penalty to Dexterity.',
    'talent.armor_training.expert':
        'You can wear plate armor without suffering a penalty to Dexterity.',
    'talent.armor_training.master': 'You know how to get the most out of your armor. You receive the benefit of half your Armor Rating (rounded down) when taking penetrating damage. Normally, armor does not protect against penetrating damage.',

    // Animal Training
    'talent.animal_training.description': 'You know how to train animals. Fereldans commonly train dogs, while the Avvar prefer hawks and other birds of prey.',
    'talent.animal_training.novice': 'You know the basics of animal training. With one week of training, you can teach an animal a simple one-word command, such as "heel", "follow me", or "attack". You can teach each animal a number of commands equal to your Communication.',
    'talent.animal_training.expert': 'You can train animals to follow more complex commands, such as "guard this place" or "come back to me when strangers approach". Teaching a complex command takes two weeks. In addition, the limit of commands (simple or complex) each animal can learn becomes equal to your Communication +2.',
    'talent.animal_training.master': 'Your training can turn animals into some of the finest specimens of their kind. With one month of training, the animal gains +1 to Dexterity or Strength and the WILLPOWER (MORALE) focus. An animal can receive this training only once.',
  },

  'pt': {
    // Batedor (Scouting)
    'talent.scouting.description':
        'Você é hábil na arte do reconhecimento avançado.',
    'talent.scouting.novice': 'Você pode usar a topografia do local onde está para obter vantagem. Se falhar em um teste de DESTREZA (FURTIVIDADE), pode repetir a rolagem, mas deve aceitar o resultado da segunda rolagem.',
    'talent.scouting.expert': 'Você sabe como surpreender seus inimigos. Você pode realizar a façanha Tomar a Iniciativa por 2 PF em vez dos 4 normais.',
    'talent.scouting.master': 'Você é um observador hábil. Se falhar em um teste de PERCEPÇÃO (VISÃO), pode rolar novamente, mas deve aceitar o segundo resultado.',

    // Surgery
    'talent.surgery.description': 'Você pode tratar de ferimentos e doenças.',
    'talent.surgery.novice': 'Você treinou na arte da cirurgia, e seus cuidados são rápidos e eficientes. Curar é uma ação menor para você.',
    'talent.surgery.expert': 'Você tem as mãos de um curandeiro. Quando usa a ação curar, seu aliado recupera uma quantidade de Saúde igual ao dobro do dado do dragão + Astúcia.',
    'talent.surgery.master': 'Sua habilidade de cura é lendária. Quando usa a ação curar, seu aliado recupera uma quantidade de Saúde igual ao triplo do dado do dragão + Astúcia.',

    // Command
    'talent.command.description': 'Você é um líder nato.',
    'talent.command.novice': 'Sua presença inspira seus aliados. Se usar uma ação principal para fazer um gesto heroico (erguer sua espada, emitir um grito de guerra, agitar uma bandeira etc.), seus aliados recebem um bônus de +1 em testes de VONTADE (CORAGEM) durante o resto do encontro.',
    'talent.command.expert': 'Seus aliados seguem o seu exemplo. Quaisquer PNJs que você lidera recebem um bônus de +1 ao rolar iniciativa.',
    'talent.command.master': 'Quando você se mantém firme, seus aliados ficam com você. Quando lidera PNJs em um encontro, eles não têm que fazer um teste de VONTADE (MORAL) até que mais de dois terços dos combatentes do seu lado estejam fora de combate (mortos ou incapacitados). Se deixar a luta ou cair em batalha, este benefício é perdido.',

    // Knowledge
    'talent.knowledge.description': 'Você tem uma mente inquisitiva que absorve fatos com facilidade, além de ter estudado muito.',
    'talent.knowledge.novice': 'Quando é bem-sucedido em um teste de Astúcia com um foco de conhecimento, o mestre deve fornecer uma informação adicional sobre o assunto. Um foco de conhecimento é qualquer foco de Astúcia com a palavra "conhecimento", como Conhecimento Cultural ou Conhecimento Histórico. O mestre determina a informação adicional, que pode ou não ser relevante para a pergunta principal.',
    'talent.knowledge.expert': 'Você é um bom pesquisador. Quando faz testes de ASTÚCIA (PESQUISA) como parte de um teste avançado, recebe um bônus de +1 no resultado de cada dado do dragão. Testes avançados são explicados na página 203.',
    'talent.knowledge.master': 'Você tem duas áreas de especialização. Escolha quaisquer dois dos seus focos de conhecimento. Quando fizer testes usando esses focos, pode rolar novamente um teste falho, mas deve aceitar o segundo resultado.',

    // Contacts
    'talent.contacts.description':
        'Você conhece muitas pessoas, às vezes nos locais mais improváveis.',
    'talent.contacts.novice': 'Você pode tentar tornar um PNJ um contato com um teste bem-sucedido de COMUNICAÇÃO (PERSUASÃO). O mestre irá determinar o NA com base na probabilidade de você conhecer o PNJ ou de vocês terem amigos em comum. Quanto mais distante de sua terra natal ou classe social o PNJ for, mais difícil será o teste. Um contato será amigável com você, mas não vai se esforçar para ajudá-lo sem motivação adicional. Você não pode transformar um PNJ que já não gosta de você ou que é um inimigo em um contato.',
    'talent.contacts.expert': 'Uma vez que tenha estabelecido um contato, pode tentar conseguir um favor com outro teste bem-sucedido de COMUNICAÇÃO (PERSUASÃO). O NA é baseado na natureza do favor e no risco que ele acarreta para o contato.',
    'talent.contacts.master': 'Você pode transformar um conhecido em um aliado com uma demonstração de lealdade. Se fizer um favor significativo para um contato, ele irá tratá-lo como um amigo quando lhe pedir favores. Ele irá se esforçar para ajudá-lo e estará disposto a colocar-se em perigo por você.',

    // Rune Crafting
    'talent.rune_crafting.description': 'Você é um encantador treinado, capaz de gravar runas nas armaduras e armas.',
    'talent.rune_crafting.novice': 'Você pode gravar uma runa de novato em uma armadura ou arma. Uma runa de graduação novato leva 2 horas para ser gravada. Você pode criá-la mais rapidamente com um teste bem-sucedido contra NA 13 de ASTÚCIA (ENCANTAMENTO). Cada grau de sucesso reduz o tempo em 15 minutos. Se o resultado do dado do dragão for 3, por exemplo, poderia criar a runa 45 minutos mais rápido.',
    'talent.rune_crafting.expert': 'Você consegue gravar uma runa de graduação experiente em uma armadura ou arma. Uma runa de graduação experiente leva 3 horas para ser gravada. Você pode criá-la mais rapidamente com um teste bem-sucedido contra NA 15 de ASTÚCIA (ENCANTAMENTO). Cada grau de sucesso no dado do dragão reduz o tempo em 15 minutos.',
    'talent.rune_crafting.master': 'Você pode gravar uma runa de graduação mestre em uma armadura ou uma arma. Uma runa de graduação mestre leva 4 horas para ser gravada. Você pode criá-la mais rapidamente com um teste bem-sucedido contra NA 17 de ASTÚCIA (ENCANTAMENTO). Cada grau de sucesso no dado do dragão reduz o tempo em 15 minutos.',

    // Two-Handed Style
    'talent.two_handed_style.description':
        'Você é letal com armas de corpo-a-corpo de duas mãos.',
    'talent.two_handed_style.novice': 'O tamanho da sua arma e a força de seus ataques fazem o inimigo recuar. Quando acerta um ataque corpo-a-corpo com uma arma de duas mãos, pode mover o alvo 2 metros em qualquer direção.',
    'talent.two_handed_style.expert': 'Você pode desferir golpes aterrorizantes com sua arma. Você pode realizar a façanha Golpe Poderoso por 1 PF em vez dos 2 normais quando usa uma arma de duas mãos.',
    'talent.two_handed_style.master': 'Você e sua arma são um só. Quando usa uma arma de duas mãos, pode escolher rolar novamente seu dano, mas deve aceitar o novo resultado.',

    // Dual Weapon Style
    'talent.dual_weapon_style.description': 'Você pode lutar com uma arma na sua mão principal (sua arma primária) e outra na sua outra mão (sua arma secundária). Nenhuma delas pode ser uma arma de duas mãos e a arma secundária tem Força Mínima 2 pontos maior (você precisa de Força 1 para usar uma espada curta como arma secundária, por exemplo). A menos que algo seja dito em contrário, seus ataques vêm da arma primária.',
    'talent.dual_weapon_style.novice': 'Usar duas armas pode ajudá-lo em ataque ou defesa. Se realizar a ação ativar, pode receber um bônus de +1 em suas rolagens de ataque corpo-a-corpo ou +1 de bônus de Defesa contra ataques corpo-a-corpo até o final do encontro. Você pode trocar o bônus realizando outra ação ativar.',
    'talent.dual_weapon_style.expert': 'Você pode realizar a façanha Ataque Relâmpago por 2 PF em vez dos 3 normais, mas o segundo ataque deve vir de sua arma secundária.',
    'talent.dual_weapon_style.master': 'Se fizer um ataque corpo-a-corpo com sua arma primária e não estiver fazendo uma carga, pode fazer outro ataque com sua arma secundária como uma ação menor. O segundo ataque não gera pontos de façanha, e acrescenta apenas metade da Força (arredondada para baixo) ao dano.',

    // Polearm Style
    'talent.polearm_style.description': 'Armas de haste podem ser desajeitadas, mas não nas suas mãos. Você pode usar este estilo para lutar com qualquer arma do grupo de armas de haste ou com um pique (do grupo das lanças).',
    'talent.polearm_style.novice': 'Você pode usar o comprimento da sua arma como vantagem. Trata os inimigos a até 4 metros de distância como se estivessem adjacentes a você, podendo fazer ataques corpo-a-corpo contra eles (eles não podem fazer o mesmo, a menos que também tenham este talento). Se um aliado estiver entre seu oponente e você, ainda pode atacar. De fato, esta é uma tática comum.',
    'talent.polearm_style.expert': 'Se tiver oportunidade de se preparar, é difícil movê-lo. Você pode se preparar com uma ação ativar. Até o fim do encontro, qualquer oponente que tente usar a façanha escaramuça ou o grau novato do estilo de arma de duas mãos contra você deve primeiro fazer uma rolagem de ataque oposta. Se vencer, seu oponente falha em tentar movê-lo e gasta seu(s) ponto(s) de façanha. Se seu oponente vencer, pode realizar a façanha escaramuça.',
    'talent.polearm_style.master': 'Você tira o máximo das características da sua arma. Se estiver empunhando um garfo militar ou uma lança de duas mãos, pode realizar a façanha perfurar armadura por 1 PF em vez dos 2 normais. Se estiver empunhando uma alabarda ou um glaive, pode realizar a façanha derrubar por 1 PF em vez dos 2 usuais. Além disso, combatentes montados que o ataquem não recebem o bônus de +1 por lutar contra um oponente a pé.',

    // Weapon and Shield Style
    'talent.weapon_and_shield_style.description': 'Você foi treinado para lutar com uma arma de combate corpo-a-corpo de uma mão e um escudo.',
    'talent.weapon_and_shield_style.novice': 'Você pode usar escudos de todos os tamanhos. Recebe o bônus total em Defesa quando usa um escudo.',
    'talent.weapon_and_shield_style.expert': 'Você sabe como aproveitar seu escudo ao máximo. Pode realizar a façanha postura defensiva por 1 PF em vez dos 2 normais.',
    'talent.weapon_and_shield_style.master': 'Seus oponentes precisam se esforçar muito para passar por suas defesas. O bônus de escudo de qualquer escudo que você use aumenta em 1.',

    // Single Weapon Style
    'talent.single_weapon_style.description': 'Você pode lutar com eficiência usando somente uma arma de combate corpo-a-corpo de uma mão.',
    'talent.single_weapon_style.novice': 'Lutar com uma única arma exige atenção redobrada. Se realizar a ação ativar, recebe +1 de bônus em Defesa até o final do encontro quando luta com este estilo.',
    'talent.single_weapon_style.expert': 'Você pode criar uma verdadeira teia de aço ao seu redor com uma única arma. Seu bônus em Defesa aumenta para +2 enquanto estiver lutando com este estilo.',
    'talent.single_weapon_style.master': 'Você sabe como lutar contra vários inimigos ao mesmo tempo. Oponentes que façam ataques corpo-a-corpo contra você nunca recebem bônus em suas rolagens de ataque por estarem em maior número.',

    // Archery Style
    'talent.archery_style.description': 'Você sabe usar arcos e bestas.',
    'talent.archery_style.novice': 'Sua mira é certeira. Quando realiza a ação mirar enquanto usa um arco ou besta, recebe +2 de bônus em sua rolagem de ataque, em vez de apenas +1.',
    'talent.archery_style.expert': 'Devido às longas horas de prática, você pode recarregar com mais rapidez do que arqueiros comuns. Pode recarregar um arco como uma ação livre e uma besta como uma ação menor.',
    'talent.archery_style.master': 'Quando atira com um arco ou besta, pode realizar a façanha ataque relâmpago por 2 pontos de façanha em vez de 3. Se estiver usando uma besta, também precisará realizar a façanha recarga rápida para desfrutar deste benefício, já que deve ter uma arma carregada para usar ataque relâmpago.',

    // Thrown Weapon Style
    'talent.thrown_weapon_style.description':
        'Você é hábil em arremessar armas.',
    'talent.thrown_weapon_style.novice': 'Sua mira é excepcional. Recebe +1 de bônus em rolagens de ataque quando arremessa armas.',
    'talent.thrown_weapon_style.expert': 'Você pode preparar uma arma de arremesso em um instante. Pode recarregar uma arma de arremesso como uma ação livre, em vez de uma ação menor.',
    'talent.thrown_weapon_style.master': 'Quando realiza a façanha penetrar armadura, seu dano é penetrante. A façanha normalmente diminui pela metade o valor de armadura do oponente, mas o dano penetrante ignora o valor de armadura por completo.',

    // Mounted Combat Style
    'talent.mounted_combat_style.description':
        'Você é treinado em cavalaria e hábil em lutar cavalgando.',
    'talent.mounted_combat_style.note': 'Armas de duas mãos e arcos longos não podem ser usados em montaria por ninguém, não apenas por aqueles com este talento. Se tentar, essas armas contam como armas improvisadas.',
    'talent.mounted_combat_style.novice': 'Você pode usar a mobilidade de sua montaria para sua vantagem em combate. Quando estiver montado e fizer uma ação de movimento, pode percorrer parte da distância permitida e então usar sua ação principal para fazer um ataque corpo-a-corpo ou à distância, movendo-se depois pelo restante da distância permitida. A distância total percorrida não pode ser maior do que a Velocidade de sua montaria.',
    'talent.mounted_combat_style.expert': 'Seu ataque montado é espantoso. Pode mover-se à Velocidade total da sua montaria quando fizer uma ação de ataque e causa +1 ponto de dano em caso de acerto.',
    'talent.mounted_combat_style.master': 'Você e sua montaria são um só. A façanha derrubar não consegue desmontá-lo.',

    // Unarmed Style
    'talent.unarmed_style.description':
        'Você sabe umas coisinhas sobre como brigar.',
    'talent.unarmed_style.novice': 'Suas mãos são duras como ferro. Quando ataca com seu punho, causa 1d6 pontos de dano, em vez de 1d3.',
    'talent.unarmed_style.expert': 'Seus socos podem derrubar o inimigo mais resistente. Você pode realizar a manobra derrubar por 1 PF em vez dos 2 normais quando ataca com seus punhos ou com uma manopla.',
    'talent.unarmed_style.master': 'Você não pode ser desarmado, mas o mesmo não pode ser dito de seus oponentes. Quando realiza a façanha desarmar, ganha um bônus de +2 para sua rolagem de ataque no teste oposto.',

    // Trap-Making
    'talent.trap_making.description': 'Você aprendeu a criar dispositivos para ferir e capturar seus inimigos. Veja A TÉCNICA DAS ARMADILHAS no CAPÍTULO 4: EQUIPAMENTO para mais detalhes sobre como usar este talento.',
    'talent.trap_making.novice': 'Você sabe armar e desarmar armadilhas simples com até 2d6 de dano básico e até um efeito adicional (pode escolher um efeito adicional diferente para cada armadilha que instalar). Tem um bônus de +1 para compreender e desarmar armadilhas preparadas por outros.',
    'talent.trap_making.expert': 'Você sabe armar e desarmar armadilhas perigosas e complexas, com até 4d6 de dano básico e até dois efeitos adicionais cada. Tem um bônus de +2 para compreender e desarmar armadilhas preparadas por outros.',
    'talent.trap_making.master': 'Você sabe armar e desarmar armadilhas diabólicas e letais, com até 6d6 de dano básico e efeitos adicionais ilimitados. Tem um bônus de +3 para compreender e desarmar armadilhas preparadas por outros.',

    // Poison-Making
    'talent.poison_making.description': 'Você conseguiu sobreviver ao perigoso treinamento necessário para fazer e usar venenos e outros compostos úteis, porém perigosos. Veja A ARTE DE ENVENENAR no CAPÍTULO 4: EQUIPAMENTO para mais detalhes sobre como usar este talento.',
    'talent.poison_making.novice': 'Você sabe preparar venenos e usá-los sem arriscar a si mesmo. Escolha dois venenos iniciais que sabe fazer de memória. Aprende a fazer outros venenos iniciais à medida que descobrir suas receitas.',
    'talent.poison_making.expert': 'Você aprendeu a preparar venenos mais eficientes e mais perigosos. Também aprendeu a fazer granadas. Escolha um veneno intermediário ou uma granada que sabe fazer de memória. Aprende a fazer outros venenos intermediários e granadas à medida que descobrir suas receitas.',
    'talent.poison_making.master': 'Você aprendeu a preparar os venenos mais mortais conhecidos em Thedas. Escolha um veneno avançado que sabe fazer de memória. Aprende a fazer outros venenos avançados à medida que descobrir suas receitas.',

    // Carousing
    'talent.carousing.description': 'Você leva sua diversão a sério.',
    'talent.carousing.novice': 'Você bebe mais do que todo mundo e ainda fica sóbrio. Quando faz testes de CONSTITUIÇÃO (BEBER) como parte de um teste avançado, recebe um bônus de +1 no resultado de cada dado do dragão. Isso faz com que alcance o limiar de sucesso mais rapidamente.',
    'talent.carousing.expert': 'A taverna é a sua segunda casa. Escolha um foco entre Jogatina e Sedução. Se falhar em um teste de Comunicação com o foco escolhido, pode rolar novamente, mas deve manter o resultado da segunda rolagem.',
    'talent.carousing.master': 'Quando está se divertindo, você (acha que) é invencível! Escolha uma façanha de interpretação entre Flertar e Torre da Vontade. Pode realizar essa façanha por 3 PF em vez dos 4 PF normais e recebe um bônus de +1 na rolagem oposta para essa façanha. Assim, se escolher Torre da Vontade, seu bônus nos testes opostos é +2 em vez de +1.',

    // Thievery
    'talent.thievery.description':
        'O que é seu é seu. O que é dos outros também é seu.',
    'talent.thievery.novice': 'Trancas não são problema para você. Se falhar em um teste de DESTREZA (ARROMBAMENTO), pode rolar novamente, mas deve aceitar o novo resultado.',
    'talent.thievery.expert': 'Você conhece muitos tipos de armadilhas. Se falhar em um teste de DESTREZA (ARMADILHAS), pode rolar novamente, mas deve aceitar o novo resultado.',
    'talent.thievery.master': 'Você sabe encontrar o que está escondido. Se falhar em um teste de PERCEPÇÃO (PROCURAR), pode rolar novamente, mas deve aceitar o novo resultado.',

    // Riding
    'talent.riding.description': 'Você é um cavaleiro hábil e sabe lidar com cavalos e animais de carga com facilidade.',
    'talent.riding.novice': 'Você pode pular na sela rapidamente. Montar é uma ação livre para você.',
    'talent.riding.expert': 'Você cavalga como o vento. Quando cavalga uma montaria, ela recebe +2 de bônus em Velocidade.',
    'talent.riding.master': 'Você nasceu na sela. Acrescente +1 à sua Defesa quando estiver montado. Também pode rolar novamente um teste falho de DESTREZA (CAVALGAR), mas deve aceitar a segunda rolagem.',

    // Intrigue
    'talent.intrigue.description': 'Você é um mestre dos segredos.',
    'talent.intrigue.novice': 'Você sabe como jogar o Jogo. Escolha um dos focos de Comunicação entre Etiqueta, Enganação e Sedução. Se falhar em um teste de Comunicação com o foco escolhido, pode rolar novamente, mas deve manter o resultado da segunda rolagem.',
    'talent.intrigue.expert': 'Você sempre obtém mais informação do que passa. Pode realizar a façanha de interpretação E Mais Uma Coisa por 1 PF em vez dos 2 normais. Além disso, recebe um bônus de +1 em quaisquer outros testes que a façanha permitir.',
    'talent.intrigue.master': 'Você sabe como terminar uma conversa. Pode realizar a façanha de interpretação Silêncio Estupefato por 2 PF em vez dos 3 normais. Além disso, tem a oportunidade de transformar um encontro de interpretação em um encontro de combate. Se o fizer, você e mais um aliado por ponto extra de façanha que gastar podem agir na primeira rodada de combate. Todos os outros ficam surpresos.',

    // Linguistics
    'talent.linguistics.description': 'Você aprende novos idiomas com facilidade. Alguns dos idiomas listados são falados em terras distantes de Ferelden e não costumam ser ouvidos aqui. Quando aprende um novo idioma, aprende a falá-lo e lê-lo, com duas exceções. Tevene antigo é raramente falado fora de Tevinter. O élfico é apenas falado, porque seus Mantenedores o mantêm vivo.',
    'talent.linguistics.novice': 'Você aprende um idioma adicional da seguinte lista: anão, ander, antivano, arcano, élfico, língua do comércio, orlesiano, qunlat, rivani e tevene antigo.',
    'talent.linguistics.expert': 'Você aprende a falar um idioma adicional da lista acima. Também pode imitar um dialeto específico com um teste bem-sucedido de COMUNICAÇÃO (PERFORMANCE).',
    'talent.linguistics.master': 'Você aprende dois idiomas adicionais da lista acima. Também pode escolher um idioma qualquer que conhece e falá-lo como um nativo, ou seja, sem sotaque.',

    // Creation Magic
    'talent.creation_magic.description':
        'Você mergulhou nos segredos da magia de Criação.',
    'talent.creation_magic.novice': 'Você pode invocar uma esfera de luz sem gastar pontos de mana. A esfera flutua perto do seu ombro até que seja dispensada, iluminando um raio de 10 metros ao seu redor com o brilho de um lampião. Invocar e dispensar a esfera são ações livres.',
    'talent.creation_magic.expert': 'Seu conhecimento de magia de Criação é profundo. Quando lança um feitiço de Criação, o custo em pontos de mana é reduzido em 1, até um mínimo de 1. Também recebe um novo feitiço de Criação.',
    'talent.creation_magic.master': 'A magia de Criação flui através de você, concedendo-lhe um bônus de +1 em Defesa. Também recebe um novo feitiço de Criação.',

    // Entropy Magic
    'talent.entropy_magic.description':
        'Você mergulhou nos segredos da magia de Entropia.',
    'talent.entropy_magic.novice': 'Você recebe a visão da morte. Quando alguém que está enxergando cai para Saúde 0, sabe quantas rodadas irão se passar até que morra.',
    'talent.entropy_magic.expert': 'Quando lança um feitiço de Entropia, o custo em pontos de mana é reduzido em 1, até um mínimo de 1. Também recebe um novo feitiço de Entropia.',
    'talent.entropy_magic.master': 'A magia de Entropia é tão forte em você que oponentes que fazem ataques corpo-a-corpo contra você sofrem uma penalidade de -1 em Força. Também recebe um novo feitiço de Entropia.',

    // Spirit Magic
    'talent.spirit_magic.description':
        'Você mergulhou nos segredos da magia de Espírito.',
    'talent.spirit_magic.novice': 'Você pode sentir o estado emocional geral de uma criatura inteligente (irritada, confusa ou feliz, por exemplo) a até 6 metros, como uma ação menor.',
    'talent.spirit_magic.expert': 'Seu conhecimento de magia de Espírito é profundo. Quando lança um feitiço de Espírito, o custo em pontos de mana é reduzido em 1, até um mínimo de 1. Também recebe um novo feitiço de Espírito.',
    'talent.spirit_magic.master': 'A mana flui através de você como um rio. Quando rola para recuperar pontos de mana, pode rolar novamente, mas deve aceitar o novo resultado. Também recebe um novo feitiço de Espírito.',

    // Primal Magic
    'talent.primal_magic.description':
        'Você mergulhou nos segredos da magia Primal.',
    'talent.primal_magic.novice': 'Você pode criar uma pequena chama em sua mão. A chama não pode ser usada em combate, mas pode incendiar itens mundanos. Criar ou dispensar a chama é uma ação livre e não consome pontos de magia.',
    'talent.primal_magic.expert': 'Seu conhecimento de magia Primal é profundo. Quando lança um feitiço Primal, o custo em pontos de mana é reduzido em 1, até um mínimo de 1. Também recebe um novo feitiço Primal.',
    'talent.primal_magic.master': 'Você transborda de magia Primal. Quando realiza a façanha Feitiço Poderoso com um feitiço Primal, pode causar o dano extra da façanha em mais de um alvo do feitiço. Isso custa 1 ponto de façanha por alvo adicional (assim, 3 PF para afetar dois alvos, 4 PF para três etc.). Também recebe um novo feitiço Primal.',

    // Music
    'talent.music.description': 'Você tem um talento natural para a música.',
    'talent.music.novice': 'Você sabe tocar um instrumento, cantar, escrever e ler partituras musicais.',
    'talent.music.expert': 'Sua jornada musical continua. Você sabe tocar um número de instrumentos igual à sua Comunicação.',
    'talent.music.master': 'Você é um verdadeiro virtuoso. Sabe tocar todos os instrumentos comuns em Thedas. Se encontrar um instrumento mais exótico, pode aprender a tocá-lo com 1d6 semanas de prática.',

    // Observation
    'talent.observation.description': 'Você tem um bom olho para detalhes.',
    'talent.observation.novice': 'Você nota coisas que os outros não percebem. Escolha um foco entre Empatia e Visão. Se falhar em um teste de Percepção com o foco escolhido, pode rolar novamente, mas deve manter o resultado da segunda rolagem.',
    'talent.observation.expert': 'A análise da sua observação leva-o a compreender algo. Pode realizar a façanha de exploração Isto Não me Cheira Bem por 2 PF em vez dos 3 normais.',
    'talent.observation.master': 'Nada escapa da sua observação. Pode realizar a façanha de exploração Prestar Atenção por 2 PF em vez dos 3 normais. Além disso, a façanha concede-lhe um bônus de +2 em vez de +1.',

    // Oratory
    'talent.oratory.description': 'Você é um orador hábil que consegue influenciar os outros com suas palavras.',
    'talent.oratory.novice': 'Você sabe como manipular uma multidão. Se falhar em um teste de COMUNICAÇÃO (PERSUASÃO) quando tenta convencer um grupo, pode rolar novamente, mas deve manter o resultado da segunda rolagem. Não pode refazer a rolagem quando tenta persuadir um indivíduo.',
    'talent.oratory.expert': 'Suas palavras são como mágica. Sempre que realiza a façanha de interpretação Agitar a Multidão, afeta três pessoas adicionais em vez de uma.',
    'talent.oratory.master': 'Você consegue agitar uma multidão. Se fizer um teste bem-sucedido de COMUNICAÇÃO (PERSUASÃO) quando se dirige a um grupo e o resultado do seu dado do dragão for 5 ou 6, incita-os à ação. Você não controla exatamente o que fazem, embora possa fazê-lo com testes de COMUNICAÇÃO (LIDERANÇA), mas eles aceitam suas palavras e agem',

    // Quick Reflexes
    'talent.quick_reflexes.description':
        'Você reage a ameaças de forma rápida e instintiva.',
    'talent.quick_reflexes.novice': 'Você pode se preparar para a ação em um instante. Uma vez por rodada, pode realizar a ação preparar como uma ação livre no seu turno.',
    'talent.quick_reflexes.expert': 'Você pode se erguer ou se jogar no chão com a velocidade de um relâmpago. Pode se jogar no chão ou se levantar como uma ação livre. Normalmente estas ações podem ser feitas apenas como parte de uma ação de movimento.',
    'talent.quick_reflexes.master': 'É muito difícil pegá-lo desprevenido. Pode rolar novamente sua iniciativa no começo de um encontro de combate, mas deve aceitar o segundo resultado.',

    // Armor Training
    'talent.armor_training.description': 'Você aprendeu a lutar usando armaduras. Você sofre a penalidade da armadura apenas em sua Velocidade, enquanto aqueles que não possuem este talento sofrem-na em todos os testes e estatísticas baseados em Destreza (incluindo Velocidade).',
    'talent.armor_training.novice': 'Você pode usar armaduras de couro e cota de malha sem sofrer penalidade em Destreza.',
    'talent.armor_training.expert':
        'Você pode usar armaduras de placas sem sofrer penalidade em Destreza.',
    'talent.armor_training.master': 'Você consegue tirar o máximo de sua armadura. Recebe o benefício de metade de seu valor de armadura (arredondado para baixo) quando sofre dano penetrante. Normalmente, armaduras não defendem contra dano penetrante.',

    // Animal Training
    'talent.animal_training.description': 'Você sabe como treinar animais. Os fereldenianos costumam treinar cães, enquanto os avvarianos preferem falcões e outras aves de rapina.',
    'talent.animal_training.novice': 'Você conhece as bases sobre adestrar animais. Com uma semana de treinamento, pode ensinar um animal uma ordem simples de uma palavra, como "junto", "siga-me" ou "ataque". Pode ensinar a cada animal um número de ordens igual à sua Comunicação.',
    'talent.animal_training.expert': 'Você pode treinar animais para cumprir ordens mais complexas, como "guarde este lugar" ou "volte para mim quando estranhos se aproximarem". Ensinar uma ordem complexa exige duas semanas. Além disso, o limite de ordens (sejam elas simples ou complexas) que cada animal pode aprender torna-se igual à sua Comunicação +2.',
    'talent.animal_training.master': 'Seu treinamento pode transformar animais em alguns dos melhores exemplares de sua raça. Com um mês de treinamento, o animal recebe +1 em Destreza ou Força e o foco VONTADE (MORAL). Um animal pode receber este treinamento apenas uma vez.',
  },

  'uk': {
    // Scouting
    'talent.scouting.description': 'Ви вмієте орієнтуватися на місцевості та знаходити шлях у дикій природі.',
    'talent.scouting.novice': 'Ви добре орієнтуєтеся в природі. Якщо провалите перевірку СПРИТНОСТІ (ОРІЄНТУВАННЯ), можете кинути кубики ще раз, але мусите залишити новий результат.',
    'talent.scouting.expert': 'Ви вмієте знаходити найкращий шлях навіть у складній місцевості. Ваша група рухається зі звичайною швидкістю під час подорожі дикою природою, навіть якщо місцевість складна.',
    'talent.scouting.master': 'Ви майстерно прокладаєте маршрути. Ви та ваша група не можете заблукати в дикій природі, якщо тільки магія або надприродні обставини не втручаються.',

    // Surgery
    'talent.surgery.description':
        'Ви знаєте, як лікувати поранення та проводити хірургічні операції.',
    'talent.surgery.novice': 'Ви вмієте надавати невідкладну допомогу. Якщо провалите перевірку МАГІЇ (ЛІКУВАННЯ), щоб стабілізувати вмираючого персонажа, можете кинути кубики ще раз, але мусите залишити новий результат.',
    'talent.surgery.expert': 'Ви вмієте лікувати серйозні поранення. Коли використовуєте набір цілителя, відновлюєте додаткову кількість здоров’я, рівну вашому фокусу МАГІЯ (ЛІКУВАННЯ).',
    'talent.surgery.master': 'Ви досвідчений хірург. Коли лікуєте пораненого персонажа, можете додатково зняти з нього один стан або негативний ефект, якщо це дозволяє ситуація.',

    // Command
    'talent.command.description':
        'Ви вмієте керувати іншими та віддавати накази в бою.',
    'talent.command.novice': 'Ваші накази чіткі та зрозумілі. Ви можете використати дію активації, щоб надати союзнику бонус +1 до його наступної перевірки атаки.',
    'talent.command.expert': 'Ви вмієте надихати союзників. Коли використовуєте дію активації, можете надати бонус +1 до атаки або захисту всім союзникам, які вас чують, до початку вашого наступного ходу.',
    'talent.command.master': 'Ви природжений командир. Ваші союзники отримують бонус +1 до перевірок атаки, коли виконують накази, віддані вами за допомогою цього таланту.',

    // Knowledge
    'talent.knowledge.description':
        'Ви здобули широкі знання в різних галузях.',
    'talent.knowledge.novice': 'Ви маєте ґрунтовні знання. Оберіть один фокус із таких: ІСТОРІЯ, РЕЛІГІЯ або ДОСЛІДЖЕННЯ. Якщо провалите перевірку ІНТЕЛЕКТУ з обраним фокусом, можете кинути кубики ще раз, але мусите залишити новий результат.',
    'talent.knowledge.expert': 'Ваші знання вражають. Ви можете зробити перевірку ІНТЕЛЕКТУ (ДОСЛІДЖЕННЯ), щоб пригадати корисну інформацію про певну тему. Складність визначає Майстер.',
    'talent.knowledge.master': 'Ви справжній ерудит. Ви можете зробити перевірку ІНТЕЛЕКТУ (ДОСЛІДЖЕННЯ), щоб пригадати навіть дуже рідкісну інформацію. Майстер може зменшити складність такої перевірки.',

    // Contacts
    'talent.contacts.description':
        'Ви маєте корисні знайомства та вмієте знаходити потрібних людей.',
    'talent.contacts.novice': 'Ви знаєте людей у різних місцях. Коли прибуваєте до поселення, можете спробувати знайти контакт за допомогою перевірки СПІЛКУВАННЯ (ЗВ’ЯЗКИ).',
    'talent.contacts.expert': 'Ваші зв’язки досить широкі. Ви можете знайти контакт навіть у незнайомому поселенні, якщо воно достатньо велике.',
    'talent.contacts.master': 'Ви знаєте людей, які знають інших людей. Ваші контакти можуть допомогти вам отримати доступ до впливових осіб або важливої інформації.',

    // Rune Crafting
    'talent.rune_crafting.description':
        'Ви навчилися створювати руни та наносити їх на спорядження.',
    'talent.rune_crafting.novice': 'Ви можете створювати прості руни. Для цього потрібні відповідні матеріали, інструменти та час.',
    'talent.rune_crafting.expert':
        'Ви можете створювати складніші руни та наносити їх на спорядження.',
    'talent.rune_crafting.master': 'Ви майстер руноробства. Ви можете створювати найскладніші руни, доступні у вашій кампанії.',

    // Two-Handed Style
    'talent.two_handed_style.description':
        'Ви навчилися ефективно битися дворучною зброєю.',
    'talent.two_handed_style.novice': 'Ви вмієте використовувати вагу своєї зброї, щоб відтісняти супротивників. Коли влучаєте атакою дворучною зброєю, можете перемістити ціль на 2 метри.',
    'talent.two_handed_style.expert': 'Ви вмієте завдавати нищівних ударів. Коли використовуєте дворучну зброю, можете виконати бойовий прийом, витративши на 1 очко подвигу менше.',
    'talent.two_handed_style.master': 'Ви справжній майстер дворучної зброї. Ваші атаки дворучною зброєю завдають додаткової шкоди.',

    // Dual Weapon Style
    'talent.dual_weapon_style.description':
        'Ви навчилися битися двома зброями одночасно.',
    'talent.dual_weapon_style.novice': 'Ви можете використовувати дві одноручні зброї. Отримуєте бонус +1 до захисту, коли б’єтеся з двома зброями.',
    'talent.dual_weapon_style.expert': 'Ви вмієте атакувати обома зброями. Коли виконуєте атаку двома зброями, можете завдати додаткової шкоди.',
    'talent.dual_weapon_style.master': 'Ви майстер бою двома зброями. Ваші атаки двома зброями стають особливо небезпечними.',

    // Polearm Style
    'talent.polearm_style.description': 'Держакова зброя може бути незручною, але не у ваших руках. Ви можете використовувати цей стиль із будь-якою зброєю з групи держакової зброї або з пікою (з групи списів).',
    'talent.polearm_style.novice': 'Ви вмієте використовувати довжину своєї зброї як перевагу. Ви можете атакувати в ближньому бою ворогів на відстані до 4 метрів так, ніби вони перебувають поруч із вами. Вони не можуть робити те саме, якщо також не мають цього таланту. Союзник між вами та ціллю не заважає вам атакувати.',
    'talent.polearm_style.expert': 'Якщо ви встигли зайняти позицію, вас важко зрушити з місця. Ви можете підготуватися, використавши дію активації. До кінця сутички будь-який супротивник, який намагається застосувати бойовий прийом «Відштовхнути» або талант «Дворучний стиль» рівня новачка проти вас, спершу повинен пройти протиставлену перевірку атаки. Якщо ви перемагаєте, супротивник не може вас зрушити з місця та витрачає очки подвигу. Якщо перемагає супротивник, він може виконати прийом «Відштовхнути».',
    'talent.polearm_style.master': 'Ви вмієте максимально використовувати особливості своєї зброї. Якщо тримаєте бойові вила або дворучний спис, можете виконати подвиг «Пробити броню» за 1 очко подвигу замість звичайних 2. Якщо тримаєте алебарду або глефу, можете виконати подвиг «Збити з ніг» за 1 очко замість звичайних 2. Крім того, супротивники верхи, які атакують вас, не отримують бонусу +1 за те, що б\'ються з пішим ворогом.',

    // Weapon and Shield Style
    'talent.weapon_and_shield_style.description':
        'Ви навчені битися одноручною зброєю ближнього бою та щитом.',
    'talent.weapon_and_shield_style.novice': 'Ви можете використовувати щити будь-якого розміру та отримуєте повний бонус до Захисту від щита.',
    'talent.weapon_and_shield_style.expert': 'Ви вмієте максимально використовувати свій щит. Можете виконати подвиг «Оборонна стійка» за 1 очко подвигу замість звичайних 2.',
    'talent.weapon_and_shield_style.master': 'Вашим супротивникам доводиться докладати значних зусиль, щоб пробити ваш захист. Бонус до Захисту від будь-якого щита, який ви використовуєте, збільшується на 1.',

    // Single Weapon Style
    'talent.single_weapon_style.description':
        'Ви вмієте ефективно битися однією одноручною зброєю ближнього бою.',
    'talent.single_weapon_style.novice': 'Бій з однією зброєю вимагає особливої концентрації. Якщо ви використовуєте дію активації, отримуєте бонус +1 до Захисту до кінця сутички, поки б’єтеся в цьому стилі.',
    'talent.single_weapon_style.expert': 'Ви можете створити навколо себе справжню сталеву стіну, використовуючи лише одну зброю. Ваш бонус до Захисту під час бою в цьому стилі збільшується до +2.',
    'talent.single_weapon_style.master': 'Ви знаєте, як битися одночасно з кількома ворогами. Супротивники, які атакують вас у ближньому бою, ніколи не отримують бонусу до атаки за чисельну перевагу.',

    // Archery Style
    'talent.archery_style.description':
        'Ви вмієте користуватися луками та арбалетами.',
    'talent.archery_style.novice': 'Ви маєте надзвичайно влучне око. Коли використовуєте дію «Прицілитися» з луком або арбалетом, отримуєте бонус +2 до перевірки атаки замість звичайного +1.',
    'talent.archery_style.expert': 'Завдяки тривалим тренуванням ви перезаряджаєте зброю швидше за звичайних стрільців. Ви можете перезарядити лук вільною дією, а арбалет - малою дією.',
    'talent.archery_style.master': 'Коли стріляєте з лука або арбалета, можете виконати подвиг «Блискавична атака» за 2 очки подвигу замість 3. Якщо використовуєте арбалет, для цього також потрібно виконати подвиг «Швидка перезарядка», адже для «Блискавичної атаки» зброя має бути заряджена.',

    // Thrown Weapon Style
    'talent.thrown_weapon_style.description':
        'Ви вправно володієте метальною зброєю.',
    'talent.thrown_weapon_style.novice': 'Ви маєте винятково влучне око. Отримуєте бонус +1 до перевірок атаки, коли кидаєте зброю.',
    'talent.thrown_weapon_style.expert': 'Ви можете миттєво підготувати метальну зброю. Перезаряджання метальної зброї для вас є вільною дією замість малої дії.',
    'talent.thrown_weapon_style.master': 'Коли виконуєте подвиг «Пробити броню», ваша шкода стає проникаючою. Зазвичай цей подвиг лише зменшує значення броні супротивника вдвічі, але проникаюча шкода повністю ігнорує значення броні.',

    // Mounted Combat Style
    'talent.mounted_combat_style.description':
        'Ви навчені кавалерійського бою та вмієте ефективно битися верхи.',
    'talent.mounted_combat_style.note': 'Дворучну зброю та довгі луки не можна використовувати верхи нікому, а не лише персонажам із цим талантом. Якщо спробувати це зробити, така зброя вважається імпровізованою.',
    'talent.mounted_combat_style.novice': 'Ви вмієте використовувати рухливість своєї тварини в бою. Коли ви верхи та виконуєте дію руху, можете подолати частину дозволеної відстані, потім використати основну дію для атаки в ближньому або дальньому бою, а після цього продовжити рух. Загальна відстань не може перевищувати Швидкість вашої тварини.',
    'talent.mounted_combat_style.expert': 'Ваша атака верхи вражає. Коли виконуєте дію атаки, можете переміститися на повну відстань, визначену Швидкістю вашої тварини. Якщо атака влучає, завдаєте додатково 1 пункт шкоди.',
    'talent.mounted_combat_style.master': 'Ви та ваша тварина дієте як єдине ціле. Подвиг «Збити з ніг» не може скинути вас із сідла.',

    // Unarmed Style
    'talent.unarmed_style.description':
        'Ви дещо знаєте про те, як битися голими руками.',
    'talent.unarmed_style.novice': 'Ваші кулаки тверді, мов залізо. Коли атакуєте кулаком, завдаєте 1к6 шкоди замість 1к3.',
    'talent.unarmed_style.expert': 'Ваші удари можуть повалити навіть найміцнішого супротивника. Коли атакуєте кулаками або в кастетах, можете виконати маневр «Збити з ніг» за 1 очко подвигу замість звичайних 2.',
    'talent.unarmed_style.master': 'Вас неможливо обеззброїти, хоча цього не можна сказати про ваших супротивників. Коли виконуєте подвиг «Обеззброїти», отримуєте бонус +2 до своєї перевірки атаки в протиставленому тесті.',

    // Trap-Making
    'talent.trap_making.description': 'Ви навчилися створювати пристрої для поранення та захоплення ворогів. Докладніше про цей талант дивіться в розділі «Мистецтво пасток» у розділі 4 «Спорядження».',
    'talent.trap_making.novice': 'Ви вмієте встановлювати та знешкоджувати прості пастки з базовою шкодою до 2к6 та одним додатковим ефектом. Для кожної пастки, яку ви встановлюєте, можете обрати інший додатковий ефект. Ви отримуєте бонус +1 до перевірок, щоб зрозуміти принцип дії та знешкодити пастки, встановлені іншими.',
    'talent.trap_making.expert': 'Ви вмієте встановлювати та знешкоджувати небезпечні й складні пастки з базовою шкодою до 4к6 та двома додатковими ефектами кожна. Ви отримуєте бонус +2 до перевірок, щоб зрозуміти принцип дії та знешкодити пастки, встановлені іншими.',
    'talent.trap_making.master': 'Ви вмієте встановлювати та знешкоджувати підступні й смертельно небезпечні пастки з базовою шкодою до 6к6 та необмеженою кількістю додаткових ефектів. Ви отримуєте бонус +3 до перевірок, щоб зрозуміти принцип дії та знешкодити пастки, встановлені іншими.',

    // Poison-Making
    'talent.poison_making.description': 'Ви пройшли небезпечне навчання, необхідне для виготовлення та використання отрут та інших корисних, але небезпечних сумішей. Докладніше про цей талант дивіться в розділі «Мистецтво отруєння» глави 4 «Спорядження».',
    'talent.poison_making.novice': 'Ви вмієте готувати отрути та використовувати їх без ризику для себе. Оберіть дві прості отрути, рецепти яких знаєте напам’ять. Ви зможете навчитися готувати інші прості отрути, коли знайдете їхні рецепти.',
    'talent.poison_making.expert': 'Ви навчилися готувати ефективніші та небезпечніші отрути. Також ви вмієте виготовляти гранати. Оберіть одну отруту середнього рівня або одну гранату, рецепт якої знаєте напам’ять. Ви зможете навчитися готувати інші отрути середнього рівня та гранати, коли знайдете їхні рецепти.',
    'talent.poison_making.master': 'Ви навчилися готувати найсмертоносніші отрути, відомі у Тедасі. Оберіть одну просунуту отруту, рецепт якої знаєте напам’ять. Ви зможете навчитися готувати інші просунуті отрути, коли знайдете їхні рецепти.',

    // Carousing
    'talent.carousing.description': 'Ви ставитеся до розваг дуже серйозно.',
    'talent.carousing.novice': 'Ви можете випити більше за будь-кого й залишитися тверезим. Коли проходите перевірку СТІЙКОСТІ (ВИПИВКА) як частину складної перевірки, отримуєте бонус +1 до результату кожного кидка кубика дракона. Завдяки цьому ви швидше досягаєте порогу успіху.',
    'talent.carousing.expert': 'Таверна для вас - друга домівка. Оберіть один фокус: АЗАРТНІ ІГРИ або СПОКУСА. Якщо провалите перевірку СПІЛКУВАННЯ з обраним фокусом, можете кинути кубики ще раз, але мусите залишити результат другого кидка.',
    'talent.carousing.master': 'Коли ви розважаєтеся, то (принаймні вам так здається) непереможні! Оберіть один із рольових подвигів: ФЛІРТ або ВОЛЯ. Ви можете виконувати обраний подвиг за 3 очки подвигу замість звичайних 4 та отримуєте бонус +1 до протиставленої перевірки для цього подвигу. Наприклад, якщо оберете ВОЛЮ, ваш бонус до протиставлених перевірок становитиме +2 замість +1.',

    // Thievery
    'talent.thievery.description':
        'Що ваше - те ваше. А те, що належить іншим, теж може стати вашим.',
    'talent.thievery.novice': 'Замки для вас не проблема. Якщо провалите перевірку СПРИТНОСТІ (ЗЛАМУВАННЯ ЗАМКІВ), можете кинути кубики ще раз, але мусите залишити новий результат.',
    'talent.thievery.expert': 'Ви знаєтеся на різних пастках. Якщо провалите перевірку СПРИТНОСТІ (ПАСТКИ), можете кинути кубики ще раз, але мусите залишити новий результат.',
    'talent.thievery.master': 'Ви вмієте знаходити приховані речі. Якщо провалите перевірку СПРИЙНЯТТЯ (ПОШУК), можете кинути кубики ще раз, але мусите залишити новий результат.',

    // Riding
    'talent.riding.description':
        'Ви вправний вершник і легко даєте раду коням та в’ючним тваринам.',
    'talent.riding.novice':
        'Ви можете швидко скочити в сідло. Для вас сісти верхи - вільна дія.',
    'talent.riding.expert': 'Ви мчите верхи, мов вітер. Коли їдете на скакуні, його Швидкість збільшується на 2.',
    'talent.riding.master': 'Ви народилися в сідлі. Коли ви верхи, отримуєте бонус +1 до Захисту. Також можете повторно кинути кубики після невдалої перевірки СПРИТНОСТІ (ВЕРХОВА ЇЗДА), але мусите залишити результат другого кидка.',

    // Intrigue
    'talent.intrigue.description': 'Ви майстер таємниць.',
    'talent.intrigue.novice': 'Ви знаєте правила Великої Гри. Оберіть один фокус СПІЛКУВАННЯ: ЕТИКЕТ, ОБМАН або СПОКУСА. Якщо провалите перевірку СПІЛКУВАННЯ з обраним фокусом, можете кинути кубики ще раз, але мусите залишити результат другого кидка.',
    'talent.intrigue.expert': 'Ви завжди дізнаєтеся більше, ніж розповідаєте. Ви можете виконати рольовий подвиг «І ще одне» за 1 очко подвигу замість звичайних 2. Крім того, отримуєте бонус +1 до будь-яких інших перевірок, які дозволяє цей подвиг.',
    'talent.intrigue.master': 'Ви знаєте, як завершити розмову. Ви можете виконати рольовий подвиг «Приголомшлива тиша» за 2 очки подвигу замість звичайних 3. Крім того, ви можете перетворити рольову сутичку на бойову. Якщо зробите це, ви та один союзник за кожне додатково витрачене очко подвигу можете діяти в першому раунді бою. Усі інші будуть заскочені зненацька.',

    // Linguistics
    'talent.linguistics.description': 'Ви легко вивчаєте нові мови. Деякими з мов у наведеному списку розмовляють у далеких краях Ферелдену, тому тут їх рідко можна почути. Вивчаючи нову мову, ви вчитеся говорити й читати нею, за двома винятками. Стародавньою тевінтерською рідко розмовляють за межами Тевінтеру. Ельфійською лише говорять, адже саме Хранителі зберігають її живою.',
    'talent.linguistics.novice': 'Ви вивчаєте одну додаткову мову з такого списку: гном’яча, андерська, антиванська, арканська, ельфійська, торговельна, орлезіанська, кунлат і стародавня тевінтерська.',
    'talent.linguistics.expert': 'Ви вивчаєте ще одну мову з наведеного вище списку. Також можете імітувати конкретний діалект, успішно пройшовши перевірку СПІЛКУВАННЯ (ВИСТУП).',
    'talent.linguistics.master': 'Ви вивчаєте ще дві мови з наведеного вище списку. Також можете обрати будь-яку відому вам мову та розмовляти нею як носій, без акценту.',

    // Creation Magic
    'talent.creation_magic.description': 'Ви осягнули таємниці магії Творення.',
    'talent.creation_magic.novice': 'Ви можете викликати сферу світла, не витрачаючи ману. Сфера ширяє біля вашого плеча, доки ви її не розвієте, і освітлює простір навколо вас у радіусі 10 метрів, як ліхтар. Викликати та розвіяти сферу можна вільною дією.',
    'talent.creation_magic.expert': 'Ваші знання магії Творення глибокі. Коли накладаєте закляття Творення, витрати мани зменшуються на 1, але не можуть бути меншими за 1. Також ви отримуєте одне нове закляття Творення.',
    'talent.creation_magic.master': 'Магія Творення тече крізь вас, надаючи бонус +1 до Захисту. Також ви отримуєте одне нове закляття Творення.',

    // Entropy Magic
    'talent.entropy_magic.description': 'Ви осягнули таємниці магії Ентропії.',
    'talent.entropy_magic.novice': 'Ви отримуєте здатність бачити смерть. Коли істота, яку ви бачите, опускається до 0 Здоров’я, ви знаєте, скільки раундів залишилося до її смерті.',
    'talent.entropy_magic.expert': 'Коли накладаєте закляття Ентропії, витрати мани зменшуються на 1, але не можуть бути меншими за 1. Також ви отримуєте одне нове закляття Ентропії.',
    'talent.entropy_magic.master': 'Магія Ентропії настільки сильна у вас, що супротивники, які атакують вас у ближньому бою, отримують штраф -1 до Сили. Також ви отримуєте одне нове закляття Ентропії.',

    // Spirit Magic
    'talent.spirit_magic.description': 'Ви осягнули таємниці магії Духу.',
    'talent.spirit_magic.novice': 'Ви можете відчувати загальний емоційний стан розумної істоти (наприклад, роздратування, розгубленість або радість) на відстані до 6 метрів. Для цього потрібна мала дія.',
    'talent.spirit_magic.expert': 'Ваші знання магії Духу глибокі. Коли накладаєте закляття Духу, витрати мани зменшуються на 1, але не можуть бути меншими за 1. Також ви отримуєте одне нове закляття Духу.',
    'talent.spirit_magic.master': 'Мана тече крізь вас, мов річка. Коли кидаєте кубики для відновлення мани, можете кинути їх ще раз, але мусите залишити новий результат. Також ви отримуєте одне нове закляття Духу.',

    // Primal Magic
    'talent.primal_magic.description': 'Ви осягнули таємниці Первісної магії.',
    'talent.primal_magic.novice': 'Ви можете створити невелике полум’я на долоні. Його не можна використовувати в бою, але ним можна підпалювати звичайні предмети. Створення та згасання полум’я є вільними діями й не потребують витрат мани.',
    'talent.primal_magic.expert': 'Ваші знання Первісної магії глибокі. Коли накладаєте первісне закляття, витрати мани зменшуються на 1, але не можуть бути меншими за 1. Також ви отримуєте одне нове первісне закляття.',
    'talent.primal_magic.master': 'Ви переповнені Первісною магією. Коли виконуєте подвиг «Потужне закляття» з первісним закляттям, можете завдати додаткової шкоди від цього подвигу кільком цілям закляття. Це коштує 1 очко подвигу за кожну додаткову ціль: 3 очки для двох цілей, 4 для трьох тощо. Також ви отримуєте одне нове первісне закляття.',

    // Music
    'talent.music.description': 'Ви маєте природний музичний талант.',
    'talent.music.novice': 'Ви вмієте грати на одному музичному інструменті, співати, писати й читати ноти.',
    'talent.music.expert': 'Ваша музична подорож триває. Ви вмієте грати на кількості інструментів, що дорівнює вашому Спілкуванню.',
    'talent.music.master': 'Ви справжній віртуоз. Ви вмієте грати на всіх поширених у Тедасі музичних інструментах. Якщо знайдете екзотичний інструмент, можете навчитися грати на ньому за 1к6 тижнів практики.',

    // Observation
    'talent.observation.description':
        'Ви маєте гостре око й помічаєте дрібниці.',
    'talent.observation.novice': 'Ви помічаєте те, що вислизає від уваги інших. Оберіть один фокус: ЕМПАТІЯ або ЗІР. Якщо провалите перевірку СПРИЙНЯТТЯ з обраним фокусом, можете кинути кубики ще раз, але мусите залишити результат другого кидка.',
    'talent.observation.expert': 'Завдяки уважному спостереженню ви можете зробити важливі висновки. Ви можете виконати дослідницький подвиг «Щось тут не так» за 2 очки подвигу замість звичайних 3.',
    'talent.observation.master': 'Від вашої уваги ніщо не вислизає. Ви можете виконати дослідницький подвиг «Будьте уважні» за 2 очки подвигу замість звичайних 3. Крім того, цей подвиг надає вам бонус +2 замість +1.',

    // Oratory
    'talent.oratory.description':
        'Ви вправний промовець і вмієте впливати на інших своїми словами.',
    'talent.oratory.novice': 'Ви знаєте, як впливати на натовп. Якщо провалите перевірку СПІЛКУВАННЯ (ПЕРЕКОНАННЯ), намагаючись переконати групу, можете кинути кубики ще раз, але мусите залишити результат другого кидка. Ця перевага не діє, коли ви намагаєтеся переконати одну особу.',
    'talent.oratory.expert': 'Ваші слова - наче магія. Щоразу, коли виконуєте рольовий подвиг «Підбурити натовп», він впливає на трьох додаткових людей замість однієї.',
    'talent.oratory.master': 'Ви вмієте підбурювати натовп. Якщо успішно пройдете перевірку СПІЛКУВАННЯ (ПЕРЕКОНАННЯ), звертаючись до групи, і результат вашого кубика дракона становитиме 5 або 6, ви спонукаєте її до дії. Ви не контролюєте, що саме зроблять люди, хоча можете впливати на це перевірками СПІЛКУВАННЯ (ЛІДЕРСТВО), але вони приймають ваші слова та діють',

    // Quick Reflexes
    'talent.quick_reflexes.description':
        'Ви миттєво й інстинктивно реагуєте на загрози.',
    'talent.quick_reflexes.novice': 'Ви можете підготуватися до дії миттєво. Один раз за раунд можете виконати дію «Підготуватися» як вільну дію у свій хід.',
    'talent.quick_reflexes.expert': 'Ви можете блискавично впасти або підвестися. Для вас ці дії є вільними. Зазвичай їх можна виконувати лише як частину дії руху.',
    'talent.quick_reflexes.master': 'Вас дуже важко застати зненацька. На початку бойової сутички можете кинути кубики для визначення ініціативи ще раз, але мусите залишити новий результат.',

    // Armor Training
    'talent.armor_training.description': 'Ви навчилися битися в обладунках. Штраф від обладунків впливає лише на вашу Швидкість, тоді як персонажі без цього таланту отримують цей штраф до всіх перевірок і характеристик, що залежать від Спритності, зокрема до Швидкості.',
    'talent.armor_training.novice': 'Ви можете носити шкіряні обладунки та кольчуги без штрафу до Спритності.',
    'talent.armor_training.expert':
        'Ви можете носити пластинчасті обладунки без штрафу до Спритності.',
    'talent.armor_training.master': 'Ви вмієте максимально використовувати свої обладунки. Коли отримуєте проникаючу шкоду, ваші обладунки захищають вас на величину, що дорівнює половині їхнього показника броні (округлюється вниз). Зазвичай обладунки не захищають від проникаючої шкоди.',

    // Animal Training
    'talent.animal_training.description': 'Ви вмієте дресирувати тварин. Ферелденці зазвичай дресирують собак, тоді як аввари віддають перевагу соколам та іншим хижим птахам.',
    'talent.animal_training.novice': 'Ви знаєте основи дресирування тварин. За тиждень тренувань можете навчити тварину простій команді з одного слова, наприклад «поруч», «за мною» або «атакуй». Кожна тварина може знати кількість команд, що дорівнює вашому Спілкуванню.',
    'talent.animal_training.expert': 'Ви можете навчати тварин складніших команд, наприклад «охороняй це місце» або «повернися до мене, коли наблизяться незнайомці». Навчання однієї складної команди потребує двох тижнів. Крім того, максимальна кількість команд, простих або складних, для кожної тварини збільшується до вашого Спілкування +2.',
    'talent.animal_training.master': 'Ваше дресирування може перетворити тварину на одного з найкращих представників її виду. За місяць тренувань тварина отримує +1 до Спритності або Сили та фокус ВОЛЯ (МОРАЛЬ). Кожна тварина може пройти таке навчання лише один раз.',
  },
};

String getTalentDescription(String descriptionId, String languageCode) {
  return talentDescriptionTranslations[languageCode]?[descriptionId] ??
      talentDescriptionTranslations['en']?[descriptionId] ??
      descriptionId;
}
