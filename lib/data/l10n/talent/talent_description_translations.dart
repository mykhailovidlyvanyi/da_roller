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
    'talent.scouting.description': "Ви вправні в мистецтві розвідки.",
    'talent.scouting.novice': "Ви вмієте обертати місцевість собі на користь. Якщо ви провалили перевірку СПРИТНОСТІ (СКРИТНІСТЬ), можете перекинути її, але мусите залишити результат другого кидка.",
    'talent.scouting.expert': "Ви вмієте заскочити ворогів зненацька. Ви можете виконати подвиг «Перехопити ініціативу» за 2 очки подвигу замість звичайних 4.",
    'talent.scouting.master': "Ви уважний спостерігач. Якщо ви провалили перевірку СПРИЙНЯТТЯ (ЗІР), можете перекинути її, але мусите залишити результат другого кидка.",

    // Surgery
    'talent.surgery.description': "Ви вмієте лікувати рани й хвороби.",
    'talent.surgery.novice': "Ви навчалися хірургії, і ваше лікування швидке та дієве. Дія лікування для вас - мала дія.",
    'talent.surgery.expert': "У вас руки цілителя. Коли ви використовуєте дію лікування, союзник відновлює Здоров'я, що дорівнює подвоєному результату кубика дракона + ваша Хитрість.",
    'talent.surgery.master': "Ваше вміння зцілювати легендарне. Коли ви використовуєте дію лікування, союзник відновлює Здоров'я, що дорівнює потроєному результату кубика дракона + ваша Хитрість.",

    // Command
    'talent.command.description': "Ви природжений ватажок.",
    'talent.command.novice': "Ваша присутність надихає союзників. Якщо ви використаєте основну дію для героїчного жесту (здіймете меч, вигукнете бойовий клич, змахнете прапором тощо), ваші союзники отримують бонус +1 до перевірок СИЛИ ВОЛІ (ВІДВАГА) до кінця сутички.",
    'talent.command.expert': "Союзники беруть з вас приклад. Будь-які неігрові персонажі під вашим проводом отримують бонус +1 до кидків ініціативи.",
    'talent.command.master': "Коли ви стоїте твердо, союзники стоять разом з вами. Коли ви ведете неігрових персонажів у сутичці, їм не потрібно проходити перевірку СИЛИ ВОЛІ (МОРАЛЬНИЙ ДУХ), доки більше ніж дві третини бійців вашого боку не вийдуть з бою (загинуть або втратять боєздатність). Якщо ви покинете бій або впадете, ця перевага зникає.",

    // Knowledge
    'talent.knowledge.description':
        "У вас допитливий розум, що легко вбирає факти, і ви багато навчалися.",
    'talent.knowledge.novice': "Коли ви успішно проходите перевірку ХИТРОСТІ з фокусом знань, Майстер гри мусить повідомити вам ще одну річ про предмет розпитувань. Фокус знань - це будь-який фокус Хитрості зі словом «знання» в назві, наприклад Культурні знання чи Історичні знання. Додаткову інформацію визначає Майстер гри, і вона не обов'язково стосується початкового питання.",
    'talent.knowledge.expert': "Ви вправний дослідник. Коли ви проходите перевірки ХИТРОСТІ (ДОСЛІДЖЕННЯ) як частину складної перевірки, отримуєте бонус +1 до результату кожного кубика дракона. Складні перевірки описані на сторінці 203.",
    'talent.knowledge.master': "Ви знавець у двох галузях. Оберіть будь-які два свої фокуси знань. Якщо ви провалили перевірку з одним із цих фокусів, можете перекинути її, але мусите залишити результат другого кидка.",

    // Contacts
    'talent.contacts.description':
        "Ви знаєте багатьох людей, часом у найнесподіваніших місцях.",
    'talent.contacts.novice': "Ви можете спробувати зробити неігрового персонажа своїм знайомим, успішно пройшовши перевірку СПІЛКУВАННЯ (ПЕРЕКОНАННЯ). Майстер гри визначає складність залежно від того, наскільки ймовірно, що ви знаєте цього персонажа або маєте спільних друзів. Що далі персонаж від вашої батьківщини чи суспільного стану, то складніша перевірка. Знайомий ставитиметься до вас приязно, але без додаткової причини не докладатиме зусиль, щоб допомогти. Неігрового персонажа, який уже вас не любить або є вашим ворогом, знайомим зробити не можна.",
    'talent.contacts.expert': "Коли знайомство вже зав'язане, ви можете спробувати попросити про послугу, успішно пройшовши ще одну перевірку СПІЛКУВАННЯ (ПЕРЕКОНАННЯ). Складність залежить від суті послуги та ризику для знайомого.",
    'talent.contacts.master': "Ви можете перетворити знайомого на союзника, довівши свою вірність. Якщо ви зробите знайомому значну послугу, він ставитиметься до вас як до друга, коли ви проситимете про послуги. Він докладатиме зусиль, щоб допомогти, і буде готовий заради вас наражатися на небезпеку.",

    // Rune Crafting
    'talent.rune_crafting.description':
        "Ви навчений зачаровувач і вмієте наносити руни на обладунки та зброю.",
    'talent.rune_crafting.novice': "Ви можете нанести руну рівня новачка на обладунок або зброю. Нанесення такої руни триває 2 години. Ви можете впоратися швидше, успішно пройшовши перевірку ХИТРОСТІ (ЗАЧАРУВАННЯ) складності 13. Кожен ступінь успіху скорочує час на 15 хвилин. Наприклад, якщо на кубику дракона випало 3, ви створите руну на 45 хвилин швидше.",
    'talent.rune_crafting.expert': "Ви можете нанести руну рівня експерта на обладунок або зброю. Нанесення такої руни триває 3 години. Ви можете впоратися швидше, успішно пройшовши перевірку ХИТРОСТІ (ЗАЧАРУВАННЯ) складності 15. Кожен ступінь успіху на кубику дракона скорочує час на 15 хвилин.",
    'talent.rune_crafting.master': "Ви можете нанести руну рівня майстра на обладунок або зброю. Нанесення такої руни триває 4 години. Ви можете впоратися швидше, успішно пройшовши перевірку ХИТРОСТІ (ЗАЧАРУВАННЯ) складності 17. Кожен ступінь успіху на кубику дракона скорочує час на 15 хвилин.",

    // Two-Handed Style
    'talent.two_handed_style.description':
        "Ви смертоносні з дворучною зброєю ближнього бою.",
    'talent.two_handed_style.novice': "Розмір вашої зброї та сила ударів змушують ворогів відступати. Коли ви влучаєте атакою ближнього бою дворучною зброєю, можете відкинути ціль на 2 метри в будь-якому напрямку.",
    'talent.two_handed_style.expert': "Ваші удари наводять жах. З дворучною зброєю ви можете виконати подвиг «Могутній удар» за 1 очко подвигу замість звичайних 2.",
    'talent.two_handed_style.master': "Ви і ваша зброя - одне ціле. Б'ючись дворучною зброєю, ви можете перекинути кидок шкоди, але мусите залишити новий результат.",

    // Dual Weapon Style
    'talent.dual_weapon_style.description': "Ви вмієте битися зброєю в основній руці (основна зброя) та ще однією в іншій руці (додаткова зброя). Жодна з них не може бути дворучною, а мінімальна Сила для додаткової зброї на 2 більша за звичайну (наприклад, щоб тримати короткий меч як додаткову зброю, потрібна Сила 1). Якщо не сказано інакше, ви атакуєте основною зброєю.",
    'talent.dual_weapon_style.novice': "Дві зброї допомагають атакувати або захищатися. Використавши дію активації, ви отримуєте до кінця сутички або бонус +1 до кидків атаки ближнього бою, або бонус +1 до Захисту від атак ближнього бою. Змінити бонус можна ще однією дією активації.",
    'talent.dual_weapon_style.expert': "Ви можете виконати подвиг «Блискавична атака» за 2 очки подвигу замість звичайних 3, але другу атаку слід робити додатковою зброєю.",
    'talent.dual_weapon_style.master': "Якщо ви атакуєте основною зброєю в ближньому бою і не робите ривок, то можете малою дією атакувати ще раз додатковою зброєю. Друга атака не дає очок подвигу, і до її шкоди додається лише половина вашої Сили (з округленням донизу).",

    // Polearm Style
    'talent.polearm_style.description': "Древкова зброя буває незграбною, але не у ваших руках. Цей стиль діє для будь-якої зброї з групи древкової зброї, а також для піки (з групи списів).",
    'talent.polearm_style.novice': "Ви обертаєте довжину зброї собі на користь. Ворогів на відстані до 4 метрів ви вважаєте суміжними й можете атакувати їх у ближньому бою (вони так не можуть, якщо не мають цього таланту). Ви можете атакувати, навіть якщо між вами й супротивником стоїть союзник. Насправді це поширена тактика.",
    'talent.polearm_style.expert': "Якщо ви встигли приготуватися, зрушити вас важко. Ви можете приготуватися дією активації. До кінця сутички будь-який супротивник, що намагається застосувати проти вас подвиг «Маневрування» або рівень новачка таланту Стиль дворучної зброї, спершу мусить пройти протиставлений кидок атаки. Якщо переможете ви, супротивник не зрушить вас, а його очки подвигу витрачено. Якщо переможе супротивник, він може виконати подвиг «Маневрування».",
    'talent.polearm_style.master': "Ви повністю використовуєте можливості своєї зброї. З військовими вилами чи дворучним списом ви можете виконати подвиг «Пробити обладунок» за 1 очко подвигу замість звичайних 2. З алебардою чи глефою ви можете виконати подвиг «Збити з ніг» за 1 очко подвигу замість звичайних 2. Крім того, вершники, що атакують вас, не отримують бонусу +1 за бій проти пішого супротивника.",

    // Weapon and Shield Style
    'talent.weapon_and_shield_style.description':
        "Вас навчили битися одноручною зброєю ближнього бою та щитом.",
    'talent.weapon_and_shield_style.novice': "Ви можете користуватися щитами будь-якого розміру й отримуєте повний бонус щита до Захисту.",
    'talent.weapon_and_shield_style.expert': "Ви вмієте якнайкраще використовувати щит. Ви можете виконати подвиг «Захисна стійка» за 1 очко подвигу замість звичайних 2.",
    'talent.weapon_and_shield_style.master': "Супротивникам доводиться добре попотіти, щоб пробити ваш захист. Бонус будь-якого вашого щита зростає на 1.",

    // Single Weapon Style
    'talent.single_weapon_style.description':
        "Ви вмієте ефективно битися лише одноручною зброєю ближнього бою.",
    'talent.single_weapon_style.novice': "Бій однією зброєю вимагає особливого зосередження. Використавши дію активації, ви отримуєте бонус +1 до Захисту до кінця сутички, поки б'єтеся в цьому стилі.",
    'talent.single_weapon_style.expert': "Однією зброєю ви сплітаєте навколо себе справжню сталеву мережу. Поки ви б'єтеся в цьому стилі, бонус до Захисту зростає до +2.",
    'talent.single_weapon_style.master': "Ви вмієте битися з кількома ворогами одночасно. Супротивники, що атакують вас у ближньому бою, ніколи не отримують бонусу до кидків атаки за чисельну перевагу.",

    // Archery Style
    'talent.archery_style.description':
        "Ви вмієте стріляти з луків і арбалетів.",
    'talent.archery_style.novice': "Ваша рука влучна. Коли ви використовуєте дію прицілювання з луком чи арбалетом, отримуєте бонус +2 до кидка атаки замість +1.",
    'talent.archery_style.expert': "Завдяки довгим тренуванням ви перезаряджаєте швидше за звичайних стрільців. Лук ви перезаряджаєте вільною дією, а арбалет - малою дією.",
    'talent.archery_style.master': "Стріляючи з лука чи арбалета, ви можете виконати подвиг «Блискавична атака» за 2 очки подвигу замість 3. З арбалетом, щоб скористатися цим, ви мусите також виконати подвиг «Швидке перезаряджання», бо для «Блискавичної атаки» потрібна заряджена зброя.",

    // Thrown Weapon Style
    'talent.thrown_weapon_style.description': "Ви вправно метаєте зброю.",
    'talent.thrown_weapon_style.novice': "Ваша влучність надзвичайна. Ви отримуєте бонус +1 до кидків атаки метальною зброєю.",
    'talent.thrown_weapon_style.expert': "Ви миттєво готуєте метальну зброю. Ви перезаряджаєте метальну зброю вільною дією замість малої.",
    'talent.thrown_weapon_style.master': "Коли ви виконуєте подвиг «Пробити обладунок», ваша шкода стає проникною. Зазвичай цей подвиг удвічі зменшує Рейтинг обладунку супротивника, а проникна шкода повністю його ігнорує.",

    // Mounted Combat Style
    'talent.mounted_combat_style.description':
        "Ви навчені верхової їзди й вправно б'єтеся верхи.",
    'talent.mounted_combat_style.note': "Дворучною зброєю та довгими луками не може користуватися верхи ніхто, не лише власники цього таланту. Якщо спробувати, ця зброя вважається імпровізованою.",
    'talent.mounted_combat_style.novice': "Ви обертаєте рухливість свого скакуна собі на користь у бою. Коли ви верхи й використовуєте дію руху, можете пройти частину дозволеної відстані, потім основною дією атакувати в ближньому бою чи на відстані, а тоді пройти решту відстані. Загальна відстань не може перевищувати Швидкість скакуна.",
    'talent.mounted_combat_style.expert': "Ваша атака верхи нищівна. Використовуючи дію атаки, ви можете рухатися з повною Швидкістю скакуна, а в разі влучання завдаєте +1 шкоди.",
    'talent.mounted_combat_style.master': "Ви і ваш скакун - одне ціле. Подвиг «Збити з ніг» не може скинути вас із сідла.",

    // Unarmed Style
    'talent.unarmed_style.description': "Ви дещо тямите в кулачних бійках.",
    'talent.unarmed_style.novice': "Ваші руки тверді, мов залізо. Атакуючи кулаком, ви завдаєте 1d6 шкоди замість 1d3.",
    'talent.unarmed_style.expert': "Ваші удари збивають з ніг навіть найміцнішого ворога. Атакуючи кулаками чи латною рукавицею, ви можете виконати подвиг «Збити з ніг» за 1 очко подвигу замість звичайних 2.",
    'talent.unarmed_style.master': "Вас неможливо обеззброїти, чого не скажеш про ваших супротивників. Коли ви виконуєте подвиг «Обеззброєння», отримуєте бонус +2 до кидка атаки в протиставленій перевірці.",

    // Trap-Making
    'talent.trap_making.description': "Ви навчилися виготовляти пристрої, щоб ранити й ловити ворогів. Докладніше про використання цього таланту - у розділі ВИГОТОВЛЕННЯ ПАСТОК у Розділі 4: Спорядження.",
    'talent.trap_making.novice': "Ви вмієте ставити й знешкоджувати прості пастки з базовою шкодою до 2d6 і одним додатковим ефектом (для кожної пастки можна обрати інший ефект). Ви отримуєте бонус +1, щоб розібратися в пастках, поставлених іншими, і знешкодити їх.",
    'talent.trap_making.expert': "Ви вмієте ставити й знешкоджувати небезпечні та складні пастки з базовою шкодою до 4d6 і до двох додаткових ефектів кожна. Ви отримуєте бонус +2, щоб розібратися в пастках, поставлених іншими, і знешкодити їх.",
    'talent.trap_making.master': "Ви вмієте ставити й знешкоджувати диявольські та смертельні пастки з базовою шкодою до 6d6 і будь-якою кількістю додаткових ефектів. Ви отримуєте бонус +3, щоб розібратися в пастках, поставлених іншими, і знешкодити їх.",

    // Poison-Making
    'talent.poison_making.description': "Ви пережили небезпечне навчання, потрібне, щоб виготовляти й застосовувати отрути та інші корисні, але небезпечні суміші. Докладніше про використання цього таланту - у розділі МИСТЕЦТВО ОТРУЄННЯ у Розділі 4: Спорядження.",
    'talent.poison_making.novice': "Ви вмієте готувати отрути й користуватися ними, не наражаючи себе на небезпеку. Оберіть дві базові отрути, які вмієте виготовляти напам'ять. Інші базові отрути ви навчитеся робити, коли знайдете їхні рецепти.",
    'talent.poison_making.expert': "Ви навчилися готувати дієвіші та небезпечніші отрути, а також виготовляти гранати. Оберіть одну отруту середнього рівня або одну гранату, яку вмієте виготовляти напам'ять. Інші отрути середнього рівня та гранати ви навчитеся робити, коли знайдете їхні рецепти.",
    'talent.poison_making.master': "Ви навчилися готувати найсмертоносніші отрути, відомі в Тедасі. Оберіть одну складну отруту, яку вмієте виготовляти напам'ять. Інші складні отрути ви навчитеся робити, коли знайдете їхні рецепти.",

    // Carousing
    'talent.carousing.description': "Ви ставитеся до розваг серйозно.",
    'talent.carousing.novice': "Ви п'єте більше за всіх і все одно лишаєтеся тверезим. Коли ви проходите перевірки СТАТУРИ (ВЖИВАННЯ АЛКОГОЛЮ) як частину складної перевірки, отримуєте бонус +1 до результату кожного кубика дракона. Так ви швидше досягаєте порогу успіху.",
    'talent.carousing.expert': "Таверна - ваш другий дім. Оберіть один фокус: Азартні ігри або Зваблення. Якщо ви провалили перевірку СПІЛКУВАННЯ з обраним фокусом, можете перекинути її, але мусите залишити результат другого кидка.",
    'talent.carousing.master': "Коли ви розважаєтеся, то (як вам здається) непереможні! Оберіть один рольовий подвиг: «Флірт» або «Вежа волі». Ви можете виконувати обраний подвиг за 3 очки подвигу замість звичайних 4 і отримуєте бонус +1 до протиставленого кидка для цього подвигу. Наприклад, якщо оберете «Вежу волі», ваш бонус до протиставлених перевірок становитиме +2 замість +1.",

    // Thievery
    'talent.thievery.description': "Що ваше - то ваше. І що чуже - теж ваше.",
    'talent.thievery.novice': "Замки для вас не проблема. Якщо ви провалили перевірку СПРИТНОСТІ (ЗЛАМУВАННЯ ЗАМКІВ), можете перекинути її, але мусите прийняти новий результат.",
    'talent.thievery.expert': "Ви знаєте багато видів пасток. Якщо ви провалили перевірку СПРИТНОСТІ (ПАСТКИ), можете перекинути її, але мусите прийняти новий результат.",
    'talent.thievery.master': "Ви вмієте знаходити приховане. Якщо ви провалили перевірку СПРИЙНЯТТЯ (ПОШУК), можете перекинути її, але мусите прийняти новий результат.",

    // Riding
    'talent.riding.description':
        "Ви вправний вершник і легко даєте раду коням та в'ючним тваринам.",
    'talent.riding.novice':
        "Ви швидко злітаєте в сідло. Сісти верхи для вас - вільна дія.",
    'talent.riding.expert': "Ви мчите, мов вітер. Коли ви верхи, ваш скакун отримує бонус +2 до Швидкості.",
    'talent.riding.master': "Ви народилися в сідлі. Поки ви верхи, додайте +1 до свого Захисту. Також ви можете перекинути провалену перевірку СПРИТНОСТІ (ВЕРХОВА ЇЗДА), але мусите прийняти результат другого кидка.",

    // Intrigue
    'talent.intrigue.description': "Ви майстер таємниць.",
    'talent.intrigue.novice': "Ви знаєте правила Гри. Оберіть один фокус СПІЛКУВАННЯ: Етикет, Обман або Зваблення. Якщо ви провалили перевірку Спілкування з обраним фокусом, можете перекинути її, але мусите залишити результат другого кидка.",
    'talent.intrigue.expert': "Ви завжди дізнаєтеся більше, ніж розповідаєте. Ви можете виконати рольовий подвиг «І ще одне» за 1 очко подвигу замість звичайних 2. Крім того, отримуєте бонус +1 до будь-яких інших перевірок, які дозволяє цей подвиг.",
    'talent.intrigue.master': "Ви вмієте завершити розмову. Ви можете виконати рольовий подвиг «Приголомшена тиша» за 2 очки подвигу замість звичайних 3. Крім того, ви можете перетворити рольову сутичку на бойову. Тоді в першому раунді бою можуть діяти ви та по одному союзнику за кожне додатково витрачене очко подвигу. Усіх інших заскочено зненацька.",

    // Linguistics
    'talent.linguistics.description': "Ви легко вивчаєте нові мови. Деякими з наведених мов говорять у далеких краях за межами Ферелдену, і тут їх рідко почуєш. Вивчаючи нову мову, ви вчитеся нею говорити й читати, з двома винятками. Давньотевінтерською рідко говорять поза Тевінтером. Ельфійською лише говорять - її Хранителі намагаються зберегти її живою.",
    'talent.linguistics.novice': "Ви вивчаєте одну додаткову мову з такого переліку: гномська, андерська, антиванська, арканум, ельфійська, торгова мова, орлейська, кунлат, рівейнська та давньотевінтерська.",
    'talent.linguistics.expert': "Ви вчитеся говорити ще однією мовою з переліку вище. Також ви можете наслідувати певний діалект, успішно пройшовши перевірку СПІЛКУВАННЯ (ВИСТУП).",
    'talent.linguistics.master': "Ви вивчаєте дві додаткові мови з переліку вище. Також можете обрати будь-яку мову, яку знаєте, і говорити нею як рідною, без акценту.",

    // Creation Magic
    'talent.creation_magic.description': "Ви осягнули таємниці магії творення.",
    'talent.creation_magic.novice': "Ви можете викликати світлову кулю, не витрачаючи мани. Куля пливе біля вашого плеча, доки ви її не відпустите, і освітлює все навколо в радіусі 10 метрів, як ліхтар. Викликати й відпустити кулю - вільні дії.",
    'talent.creation_magic.expert': "Ви глибоко знаєте магію творення. Коли ви творите закляття творення, його вартість зменшується на 1 очко мани (щонайменше до 1). Також ви отримуєте нове закляття творення.",
    'talent.creation_magic.master': "Магія творення тече крізь вас і дає бонус +1 до Захисту. Також ви отримуєте нове закляття творення.",

    // Entropy Magic
    'talent.entropy_magic.description': "Ви осягнули таємниці магії ентропії.",
    'talent.entropy_magic.novice': "Ви бачите смерть. Коли хтось, кого ви бачите, падає до 0 Здоров'я, ви знаєте, скільки раундів мине до його смерті.",
    'talent.entropy_magic.expert': "Коли ви творите закляття ентропії, його вартість зменшується на 1 очко мани (щонайменше до 1). Також ви отримуєте нове закляття ентропії.",
    'talent.entropy_magic.master': "Магія ентропії у вас така сильна, що супротивники, які атакують вас у ближньому бою, отримують штраф -1 до Сили. Також ви отримуєте нове закляття ентропії.",

    // Spirit Magic
    'talent.spirit_magic.description': "Ви осягнули таємниці магії духу.",
    'talent.spirit_magic.novice': "Малою дією ви можете відчути загальний емоційний стан розумної істоти в межах 6 метрів (наприклад, гнів, розгубленість чи радість).",
    'talent.spirit_magic.expert': "Ви глибоко знаєте магію духу. Коли ви творите закляття духу, його вартість зменшується на 1 очко мани (щонайменше до 1). Також ви отримуєте нове закляття духу.",
    'talent.spirit_magic.master': "Мана тече крізь вас, мов річка. Коли ви кидаєте кубики, щоб відновити ману, можете перекинути результат, але мусите прийняти новий. Також ви отримуєте нове закляття духу.",

    // Primal Magic
    'talent.primal_magic.description': "Ви осягнули таємниці первісної магії.",
    'talent.primal_magic.novice': "Ви можете створити в долоні невеликий вогник. У бою він непридатний, але може підпалити звичайні речі. Створити чи загасити вогник - вільна дія, що не витрачає мани.",
    'talent.primal_magic.expert': "Ви глибоко знаєте первісну магію. Коли ви творите первісне закляття, його вартість зменшується на 1 очко мани (щонайменше до 1). Також ви отримуєте нове первісне закляття.",
    'talent.primal_magic.master': "Первісна магія аж переповнює вас. Коли ви виконуєте подвиг «Могутнє закляття» з первісним закляттям, додаткову шкоду подвигу можна завдати кільком цілям закляття. Це коштує 1 очко подвигу за кожну додаткову ціль (тобто 3 очки подвигу на дві цілі, 4 - на три і так далі). Також ви отримуєте нове первісне закляття.",

    // Music
    'talent.music.description': "У вас природний хист до музики.",
    'talent.music.novice':
        "Ви вмієте грати на інструменті, співати, писати й читати ноти.",
    'talent.music.expert': "Ваш музичний шлях триває. Ви вмієте грати на стількох інструментах, скільки становить ваше Спілкування.",
    'talent.music.master': "Ви справжній віртуоз. Ви вмієте грати на всіх поширених у Тедасі інструментах. Натрапивши на екзотичніший інструмент, ви навчитеся на ньому грати за 1d6 тижнів практики.",

    // Observation
    'talent.observation.description': "Ви маєте гостре око на дрібниці.",
    'talent.observation.novice': "Ви помічаєте те, що інші пропускають. Оберіть один фокус: Емпатія або Зір. Якщо ви провалили перевірку СПРИЙНЯТТЯ з обраним фокусом, можете перекинути її, але мусите залишити результат другого кидка.",
    'talent.observation.expert': "Спостереження допомагають вам розуміти суть речей. Ви можете виконати подвиг дослідження «Це наштовхує на думку» за 2 очки подвигу замість звичайних 3.",
    'talent.observation.master': "Ніщо не сховається від вашого погляду. Ви можете виконати подвиг дослідження «Тут щось не так» за 2 очки подвигу замість звичайних 3. Крім того, цей подвиг дає вам бонус +2 замість +1.",

    // Oratory
    'talent.oratory.description':
        "Ви вправний промовець і вмієте впливати на інших словом.",
    'talent.oratory.novice': "Ви вмієте керувати натовпом. Якщо ви провалили перевірку СПІЛКУВАННЯ (ПЕРЕКОНАННЯ), намагаючись переконати групу людей, можете перекинути її, але мусите залишити результат другого кидка. Перекидати не можна, якщо ви переконуєте одну людину.",
    'talent.oratory.expert': "Ваші слова діють, мов чари. Щоразу, коли ви виконуєте рольовий подвиг «Схилити натовп», ви впливаєте на трьох додаткових людей замість одного.",
    'talent.oratory.master': "Ви вмієте розпалити натовп. Якщо ви успішно пройшли перевірку СПІЛКУВАННЯ (ПЕРЕКОНАННЯ), звертаючись до групи людей, і на кубику дракона випало 5 або 6, ви спонукаєте їх до дії. Ви не керуєте тим, що саме вони роблять (хоча можете робити це перевірками СПІЛКУВАННЯ (ЛІДЕРСТВО)), але вони приймають ваші слова й діють.",

    // Quick Reflexes
    'talent.quick_reflexes.description':
        "Ви реагуєте на загрози швидко й інстинктивно.",
    'talent.quick_reflexes.novice': "Ви миттєво готуєтеся до дії. Раз на раунд ви можете використати дію підготовки як вільну дію у свій хід.",
    'talent.quick_reflexes.expert': "Ви кидаєтеся на землю чи підводитеся оком не змигнувши. Лягти або встати для вас - вільна дія. Зазвичай це можна зробити лише в межах дії руху.",
    'talent.quick_reflexes.master': "Вас дуже важко заскочити зненацька. На початку бойової сутички ви можете перекинути ініціативу, але мусите прийняти результат другого кидка.",

    // Armor Training
    'talent.armor_training.description': "Ви навчилися битися в обладунках. Штраф за обладунок ви отримуєте лише до Швидкості, тоді як ті, хто не має цього таланту, отримують його до всіх перевірок і показників, що залежать від Спритності (зокрема до Швидкості).",
    'talent.armor_training.novice': "Ви можете носити шкіряні та кольчужні обладунки без штрафу до Спритності.",
    'talent.armor_training.expert':
        "Ви можете носити латні обладунки без штрафу до Спритності.",
    'talent.armor_training.master': "Ви вмієте якнайкраще використовувати обладунки. Від проникної шкоди вас захищає половина вашого Рейтингу обладунку (з округленням донизу). Зазвичай обладунки від проникної шкоди не захищають.",

    // Animal Training
    'talent.animal_training.description': "Ви вмієте дресирувати тварин. Ферелденці зазвичай навчають собак, а аввари віддають перевагу яструбам та іншим хижим птахам.",
    'talent.animal_training.novice': "Ви знаєте основи дресирування. За тиждень навчання ви можете навчити тварину простої команди з одного слова, як-от «поруч», «за мною» чи «фас». Кожну тварину можна навчити стількох команд, скільки становить ваше Спілкування.",
    'talent.animal_training.expert': "Ви можете навчити тварин складніших команд, як-от «стережи це місце» чи «повертайся до мене, коли підходять чужі». Навчання складної команди триває два тижні. Крім того, ліміт команд (простих чи складних), яких може навчитися кожна тварина, стає Спілкування +2.",
    'talent.animal_training.master': "Ваше дресирування може зробити тварину одним із найкращих представників її виду. За місяць навчання тварина отримує +1 до Спритності або Сили та фокус СИЛА ВОЛІ (МОРАЛЬНИЙ ДУХ). Кожну тварину можна навчити так лише один раз.",
  },
};

String getTalentDescription(String descriptionId, String languageCode) {
  return talentDescriptionTranslations[languageCode]?[descriptionId] ??
      talentDescriptionTranslations['en']?[descriptionId] ??
      descriptionId;
}
