//lib/data/l10n/spell/spell_translations.dart

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/table/target_test.dart';

// Texts for spells, keyed by Spell.nameId and Spell.descriptionId, plus the
// names of schools, spell types, casting times and the specializations that
// spells require.
const Map<String, Map<String, String>> spellTranslations = {
  'en': {
    'spell_school.creation': 'Creation',
    'spell_school.entropy': 'Entropy',
    'spell_school.spirit': 'Spirit',
    'spell_school.primal': 'Primal',
    'spell_type.attack': 'Attack',
    'spell_type.defense': 'Defense',
    'spell_type.enhancement': 'Enhancement',
    'spell_type.utility': 'Utility',
    'spell_casting_time.major_action': 'Major action',
    'spell_casting_time.one_minute': '1 minute',
    'spell_casting_time.five_minutes': '5 minutes',
    'spell_casting_time.one_hour': '1 hour',
    'spell_specialization.arcane_warrior': 'Arcane Warrior',
    'spell_specialization.spirit_healer': 'Spirit Healer',
    'spell.stones_embrace.name': "Stone's Embrace",
    'spell.stones_embrace.description':
        'The earth swallows and traps the feet of a number of enemies up to '
        'your Magic within 30 yards, unless they succeed on a Strength '
        '(Might) test against your spellpower. A trapped enemy can spend a '
        'minor action on their turn to retry the test.',
    'spell.shelter.name': 'Shelter',
    'spell.shelter.description':
        'This spell creates a shimmering dome up to 6 yards across and 3 '
        'yards high at the center. Inside the dome it is cool, dry and '
        'comfortable, whatever the weather outside. The dome keeps out '
        'precipitation and small debris, but not attacks. You control the '
        'light inside, from dim (slightly darker than outside) to lantern '
        'light. The shelter lasts up to 12 hours, or until you dismiss it. '
        'You can keep only one shelter at a time.',
    'spell.hallucination.name': 'Hallucination',
    'spell.hallucination.description':
        'You conjure a visual, auditory or olfactory hallucination in the '
        'mind of a target within 30 yards, with a height and width of up to '
        'your Magic in yards. You can add more targets for 5 MP each. '
        'Targets must succeed on a Perception (Hearing, Seeing or Smelling) '
        'test against your spellpower to see through the illusion. '
        '"Touching" the hallucination reveals the trick automatically. The '
        'hallucination lasts as long as you spend free actions to '
        'concentrate on it.',
    'spell.haste.name': 'Haste',
    'spell.haste.description':
        'This spell turns the mage or an ally within 30 yards into a blur on the battlefield, '
        'moving and attacking with blinding speed. The target gets +10 '
        'Speed. In addition, the Lightning Attack stunt costs them 2 SP, and '
        'they can buy it several times in a round (these extra attacks do '
        'not generate stunt points). The spell lasts one round, but you can '
        'extend it by spending 10 MP per extra round, paid as a free action '
        'at the start of each turn.',
    'spell.rock_armor.name': 'Rock Armor',
    'spell.rock_armor.description':
        'Your skin becomes hard as stone. Rock armor has an armor rating '
        'equal to your Magic. The spell lasts 1 hour, but you can extend it: '
        'for each MP spent beyond the first 3, the rock armor lasts one more '
        'hour, up to 6 hours in total. A mage wearing armor gets no benefit '
        'from this spell. You can cast this spell only on yourself.',
    'spell.frost_weapons.name': 'Frost Weapons',
    'spell.frost_weapons.description':
        'The readied melee weapons of you and all allies within 10 yards of you '
        'give off freezing cold and deal +2 penetrating damage. The cold '
        'lasts one minute. You can extend the spell when you cast it by '
        'spending 3 MP per extra minute. The spell does not damage the '
        'weapons and can be cast on flaming and telekinetic weapons. Only '
        'the extra damage is penetrating.',
    'spell.flaming_weapons.name': 'Flaming Weapons',
    'spell.flaming_weapons.description':
        'As Frost Weapons, but the weapons burst into flame and deal +1d6 '
        'damage.',
    'spell.telekinetic_weapons.name': 'Telekinetic Weapons',
    'spell.telekinetic_weapons.description':
        'As Frost Weapons, but the weapons pulse with arcane force and get a '
        'damage bonus equal to your Magic. Any attack made with an affected '
        'weapon can use the Pierce Armor stunt for 1 SP less than normal '
        '(this can be combined with other effects, such as the level 2 rogue '
        'stunt bonuses, to reduce the stunt cost to 0 SP).',
    'spell.daze.name': 'Daze',
    'spell.daze.description':
        'You bewitch a visible target within 10 yards. If they succeed on a '
        'Willpower (Self-Discipline) test against your spellpower, they are '
        'slightly confused and take a -1 penalty to all ability tests until '
        'the start of your next turn. If they fail, they take the same '
        'penalty and cannot take any actions on their next turn.',
    'spell.aura_of_might.name': 'Aura of Might',
    'spell.aura_of_might.description':
        'Magic flows through you, giving you +2 damage on melee attacks for '
        'one minute.',
    'spell.heroic_aura.name': 'Heroic Aura',
    'spell.heroic_aura.description':
        'This spell surrounds a target within 30 yards with an aura that '
        'deflects attacks. The target gets +2 Defense for the rest of the '
        'encounter. It does not stack with spells that set Defense from your '
        'spellpower, such as Arcane Shield and Fade Shield.',
    'spell.fireball.name': 'Fireball',
    'spell.fireball.description':
        'You throw a spark up to 50 yards, which bursts into a ball of fire '
        'with a 4 yard radius. Anyone caught in the blast takes 3d6 + Magic '
        'damage and must succeed on a Dexterity (Acrobatics) test against '
        'your spellpower or be knocked prone.',
    'spell.walking_bomb.name': 'Walking Bomb',
    'spell.walking_bomb.description':
        "You fill an opponent's blood within 10 yards with corrosive "
        'poison. When you cast the spell, it deals 1d6+1 penetrating damage. '
        'At the start of each of their turns, the victim makes a '
        'Constitution (Stamina) test against your spellpower. On a success, '
        'the spell ends. On a failure, they take another 1d6+1 penetrating '
        "damage. If the spell's damage reduces the target's Health to 0, "
        'they explode in a shower of blood, flesh and bone. Anyone within 4 '
        'yards of the victim takes 2d6 damage.',
    'spell.virulent_walking_bomb.name': 'Virulent Walking Bomb',
    'spell.virulent_walking_bomb.description':
        'As Walking Bomb, but the initial damage is 2d6 + Magic (the damage '
        'each turn is still 1d6+1). In addition, if the victim dies while '
        'Virulent Walking Bomb is in effect, they explode in a shower of '
        'blood, dealing 2d6 damage to everyone within 4 yards. Victims '
        'caught in this blast must succeed on a Constitution (Stamina) test '
        'against your spellpower -2 or become secondary targets of the '
        'spell, taking 1d6 + Magic penetrating damage each turn until they '
        'pass the test. Secondary targets do not infect further targets.',
    'spell.force_field.name': 'Force Field',
    'spell.force_field.description':
        'You surround a target within 25 yards with a protective field. The '
        'target is immune to damage, but cannot move (the force field does '
        'not move), attack, or give or receive any items. Spells and other '
        'effects that do not deal direct damage, such as Daze, Mana Drain or '
        'Vulnerability Hex, still affect the target normally. Spells can '
        'leave the force field normally. The spell lasts one round, but you '
        'can extend it when you cast it by spending 5 MP per extra round.',
    'spell.repulsion_field.name': 'Repulsion Field',
    'spell.repulsion_field.description':
        'This spell surrounds you with an energy field that pushes enemies '
        'away. At the end of your turn, and at the end of each of the next '
        'two turns, a wave of energy bursts from you. Enemies within 6 '
        'yards must succeed on a Strength (Might) test against your '
        'spellpower or be pushed 4 yards away from you and knocked prone. '
        'To keep the spell going, you must spend 1 MP at the start of each '
        'of your turns, even in rounds with no wave. You cannot cast this '
        'spell twice to get a wave every round.',
    'spell.shock.name': 'Shock',
    'spell.shock.description':
        'Electricity arcs from your hands or staff, striking an area with a 3 '
        'yard radius centered anywhere you can see. Enemies in the area take '
        '1d6 + Magic penetrating damage. Targets who succeed on a Constitution (Stamina) test against your '
        'spellpower take only 1d6 penetrating damage.',
    'spell.mana_clash.name': 'Mana Clash',
    'spell.mana_clash.description':
        "You sacrifice your own magical reserves to wipe out an enemy's mana "
        'within 30 yards. The victim takes 1d6 + Magic penetrating damage. '
        'In addition, for every 2 MP you spend beyond the base cost, the '
        'target takes 1 more penetrating damage and loses 2 MP. If the '
        'target succeeds on a Magic (Spirit) test against your spellpower, '
        'they take no extra damage, but still take 1d6 + Magic penetrating '
        'damage and lose the mana you paid to wipe out. The spell has no '
        'effect on targets without mana.',
    'spell.cone_of_cold.name': 'Cone of Cold',
    'spell.cone_of_cold.description':
        'You fire a blast of cold air 8 yards long and 2 yards wide. '
        'Anyone caught in the blast takes 2d6 + Magic penetrating damage and '
        'a -10 Speed penalty for a number of rounds equal to half your '
        'Magic. Targets who succeed on a Constitution (Stamina) test against '
        'your spellpower reduce the damage to 1d6 + Magic and the Speed '
        'penalty to -5.',
    'spell.summon_beast.name': 'Summon Beast',
    'spell.summon_beast.description':
        'You summon a wild animal from the local area, which follows you '
        'until sunrise or sunset, whichever comes first. The animal '
        'understands your orders and obeys them as best it can. Although you '
        'can name a kind of animal, the GM decides which kinds are around to '
        'answer. A summoned animal does not fight to the death and will '
        'probably flee if it loses more than half its Health (as the GM '
        'decides) unless it succeeds on a Willpower (Morale) test, or you '
        'succeed on a Communication (Leadership) test. The target number of '
        'these tests depends on the situation, but is rarely lower than '
        'TN 13.',
    'spell.chain_lightning.name': 'Chain Lightning',
    'spell.chain_lightning.description':
        'Lightning strikes a target of your choice within 30 yards, then '
        'arcs to up to 5 secondary targets of your choice within 10 yards '
        'of the primary target. You pay 3 MP for each target after the '
        'first. The primary target takes 3d6 + Magic penetrating damage, and '
        'secondary targets take 2d6 + Magic. A target who succeeds on a '
        'Constitution (Stamina) test against your spellpower reduces their '
        'damage by one die.',
    'spell.heal.name': 'Heal',
    'spell.heal.description':
        'Your touch closes wounds and restores vigor. The target regains 1d6 '
        'Health per mana point spent (up to 3d6 for 3 MP). You can cast this '
        'spell on yourself.',
    'spell.group_heal.name': 'Group Heal',
    'spell.group_heal.description':
        'A number of targets equal to twice your Magic within 10 yards of '
        'you regain 1d6 Health for every 3 MP spent (up to 3d6 for 9 MP).',
    'spell.decompose.name': 'Decompose',
    'spell.decompose.description':
        'You draw glyphs on a target made of non-living organic material and '
        'speed up its natural decay. Once the spell is cast, every second '
        'that passes counts as a day for the target. So in a minute it '
        'decays as if two months had passed, and in an hour, almost ten '
        'years! This goes on until the object turns to dust. Decompose '
        'cannot be dispelled, but you can stop the decay with a Glyph of '
        'Preservation.',
    'spell.heroic_defense.name': 'Heroic Defense',
    'spell.heroic_defense.description':
        'You surround a target within 30 yards with bands of protective '
        'force. The target gets +5 Defense and +2 Armor for a number of '
        'rounds equal to half your Magic. You can extend the duration for 4 '
        'MP per extra round, paid at the start of your following turns as a '
        'free action. It does not stack with spells that set Defense from '
        'your spellpower, such as Arcane Shield and Fade Shield.',
    'spell.dispel_magic.name': 'Dispel Magic',
    'spell.dispel_magic.description':
        'You try to remove the spells affecting a visible target within 25 '
        'yards. Make a Magic (Spirit) test against the spellpower of each '
        'spell affecting the target. On a success, you remove that spell. '
        'The GM may decide that magical effects that do not come from spells '
        'can be dispelled too. In that case, the effect gets a spellpower '
        'that stands for its resistance.',
    'spell.elemental_mastery.name': 'Elemental Mastery',
    'spell.elemental_mastery.description':
        'You strengthen your bond with the forces of the elements. Your '
        'primal attack spells deal +2 damage (this includes indirect damage, '
        'such as from Frost Weapons). The spell lasts one minute, but you '
        'can extend it when you cast it by spending 4 MP per extra minute.',
    'spell.sleep.name': 'Sleep',
    'spell.sleep.description':
        'Enemies within 10 yards of a point up to 30 yards away fall '
        'asleep unless they succeed on a Willpower (Self-Discipline) test '
        'against your spellpower. Affected targets can retry the test each '
        'turn until they wake up. A sleeping target has Defense 10, but is '
        'not subject to coup de grace, and wakes up if it takes any damage.',
    'spell.mana_drain.name': 'Mana Drain',
    'spell.mana_drain.description':
        'You create a parasitic link with a visible spellcaster within 30 '
        'yards, unless the target succeeds on a Magic (Spirit) test against '
        'your spellpower. Until the end of the encounter, an affected target '
        'must spend 1 extra mana point each time they cast a spell. Each '
        'time this happens, you gain 1 mana point.',
    'spell.drain_life.name': 'Drain Life',
    'spell.drain_life.description':
        'You drain the life energy of a visible target within 10 yards. The '
        'target takes 1d6 + Magic penetrating damage, and you regain the '
        'same amount of Health. This only heals damage you have taken; it '
        'does not raise your Health above normal. If the target succeeds on '
        'a Constitution (Stamina) test against your spellpower, the damage '
        'is only 1d6.',
    'spell.dream_sending.name': 'Dream Sending',
    'spell.dream_sending.description':
        'You send a dream through the Fade to a specific target you must '
        'know. The next time the target dreams, it will be the dream you '
        'sent. You can set a general outline of the dream, including things '
        'like conversations (using the dream to pass on messages), but you '
        "cannot predict the target's reactions and are not really "
        'interacting with them. The dream can last no more than an hour. '
        "Although the dream can sway the target's decisions (with omens or "
        'important information, for example), it has no direct power over '
        'their mind. Dream Sending does not work on targets who do not dream, '
        'such as dwarves or the Tranquil.',
    'spell.stinging_swarm.name': 'Stinging Swarm',
    'spell.stinging_swarm.description':
        'A swarm of insects appears around an enemy within 30 yards. At '
        'the start of each turn the target takes 2d6 + Magic penetrating '
        'damage and must succeed on a Constitution (Stamina) test against '
        'your spellpower or take a -2 penalty to attacks and spellcasting '
        'tests. The swarm lasts a number of rounds equal to half your Magic. '
        'If the target dies before the swarm fades, the swarm moves to '
        'another enemy within 20 yards.',
    'spell.arcane_shield.name': 'Arcane Shield',
    'spell.arcane_shield.description':
        'You conjure an arcane aura that deflects attacks. Your Defense '
        'becomes equal to your spellpower (10 + Magic + focus). The spell '
        'lasts one round, but you can extend it when you cast it by spending '
        '1 MP per extra round.',
    'spell.spell_shield.name': 'Spell Shield',
    'spell.spell_shield.description':
        'You use your magical power to protect yourself from spells. The '
        'spell shield lasts a number of rounds equal to your Magic. During '
        'this time, whenever you are targeted by a spell, helpful or '
        'harmful, you must spend mana points equal to its base cost (not '
        'counting reductions from talents or spell stunts). If you do, the '
        'spell does not affect you. If the spell affects several targets, '
        'you are not affected, but the others are. If you do not have '
        'enough MP, the spell shield ends and the spell affects you '
        'normally.',
    'spell_specialization.shapeshifter': 'Shapeshifter',
    'spell_specialization.keeper': 'Keeper',
    'spell_specialization.necromancer': 'Necromancer',
    'spell.fade_shield.name': 'Fade Shield',
    'spell.fade_shield.description':
        'Stepping partly into the Fade, you improve your defenses. For one '
        'round, your spellpower goes up by +2 and your Defense becomes equal '
        'to your spellpower. You can extend the spell when you cast it by '
        'spending 2 MP per extra round.',
    'spell.anti_magic_burst.name': 'Anti-Magic Burst',
    'spell.anti_magic_burst.description':
        'You try to remove all spells, harmful and helpful alike, within a '
        '20 yard radius. Make a Magic (Spirit) test and compare the result '
        'with the spellpower of every spell in the area. On a success, you '
        'remove that spell. The GM may decide that magical effects that do '
        'not come from spells can be affected by Anti-Magic Burst too. In '
        'that case, the effect gets a spellpower that stands for its '
        'resistance.',
    'spell.mind_blast.name': 'Mind Blast',
    'spell.mind_blast.description':
        'You create a burst of force with a 2 yard radius centered anywhere '
        'you can see within 50 yards. Creatures in the area are knocked '
        'prone and cannot take a major action on their next turn. Targets '
        'who succeed on a Strength (Might) test against your spellpower are '
        'only knocked prone. Either way, any prepared actions are lost.',
    'spell.telekinetic_burst.name': 'Telekinetic Burst',
    'spell.telekinetic_burst.description':
        'You create a burst of force with a 4 yard radius centered anywhere '
        'you can see within 20 yards. Creatures in the area make a Strength '
        '(Might) test against your spellpower. On a failure, they are thrown '
        'to the nearest edge of the burst and knocked prone. Creatures can '
        'take damage if they hit an obstacle or fall into a hole or onto a '
        'dangerous surface. A burst that throws enemies against a wall, for '
        'example, deals 1d6 damage if the wall is wooden, or 2d6 damage if '
        'it is stone. The GM decides whether any damage applies, and how '
        'much. Targets who pass the test do not move, but are still knocked '
        'prone.',
    'spell.spring.name': 'Spring',
    'spell.spring.description':
        'By tracing glyphs on natural earth or stone and then striking them '
        'with your hand or staff, you make a fountain spring up. It pours '
        'out a number of liters of water per minute equal to four times your '
        'Magic. The water is fresh, clean, drinkable and mundane - it spills '
        'and evaporates naturally. If the fountain forms in a hole, it fills '
        'it and becomes a pool. The fountain lasts a number of hours equal '
        'to your Magic, but you can stop its flow at any time.',
    'spell.spellbloom.name': 'Spellbloom',
    'spell.spellbloom.description':
        'You conjure a font of magical energy with a 4 yard radius, '
        'centered anywhere you can see within 50 yards, that lasts a number '
        'of rounds equal to your Magic. Every mage, ally or enemy, inside '
        'the spellbloom at the start of their turn regains 1d6 MP. As a free '
        'action on your turn, you can dismiss the spell to gain stunt points '
        'equal to the rounds it had left. These SP must be spent on spell '
        'stunts in the same round you gain them. Any unspent points are lost '
        'at the end of your turn.',
    'spell.spell_might.name': 'Spell Might',
    'spell.spell_might.description':
        'You channel reserves of magical energy, giving yourself +2 '
        'spellpower and +2 SP whenever you gain stunt points until the end '
        'of the encounter. While under this spell, every spell you cast '
        'costs 2 more MP. You can cancel this spell as a free action at the '
        'start of your turn.',
    'spell.large_animal_form.name': 'Large Animal Form',
    'spell.large_animal_form.description':
        'As Small Animal Form, but you turn into a large animal, such as a '
        'mabari war hound, a black bear or a bronto. Extending Large Animal '
        'Form costs 3 MP per extra round.',
    'spell.small_animal_form.name': 'Small Animal Form',
    'spell.small_animal_form.description':
        'You turn into a small animal, such as a falcon or a giant rat. You '
        'keep your Cunning, Magic and Willpower, but your other stats are '
        "the animal's. The spell lasts one round, but you can extend it by "
        'spending 1 MP per extra round, paid as a free action at the start '
        'of each turn.',
    'spell.vicious_beast_form.name': 'Vicious Beast Form',
    'spell.vicious_beast_form.description':
        'As Small Animal Form, but you turn into a fearsome creature, such '
        'as a giant spider or a dragonling (but not a high dragon or a '
        'varterral). In addition, the spell lasts a number of minutes equal '
        'to your Magic (instead of rounds), and extending it costs 10 MP per '
        'extra minute.',
    'spell.pit.name': 'Pit',
    'spell.pit.description':
        'You open a hole in earth or stone up to 30 yards away. It is up to '
        '4 yards wide, long and deep. Targets standing on the affected ground must succeed on a '
        'Dexterity (Acrobatics) test against your spellpower or fall into '
        'the hole. Climbing out of the hole takes a minor action.',
    'spell.weakness.name': 'Weakness',
    'spell.weakness.description':
        'Your magic drains the energy of a visible enemy within 20 yards, '
        'making them weaker and slower. The target takes a -1 penalty to '
        'Strength and Dexterity and a -5 penalty to Speed for a number of '
        'rounds equal to the Dragon Die of your casting roll. If the target '
        'succeeds on a Magic (Spirit) test against your spellpower, they '
        'take only the Speed penalty.',
    'spell.wrath_of_the_elvhen.name': 'Wrath of the Elvhen',
    'spell.wrath_of_the_elvhen.description':
        'Earth, plant, wood and stone lash out at your enemies. While this '
        'spell is active, any enemy who starts their turn within 4 yards of '
        'you must succeed on a Constitution (Stamina) test against your '
        'spellpower or take penetrating damage equal to half your Magic. '
        'Spend 2 MP as a free action at the start of your turn each round to '
        'keep the spell going.',
    'spell.winters_grasp.name': "Winter's Grasp",
    'spell.winters_grasp.description':
        'You wrap a visible target within 20 yards in a cloud of cold, '
        'dealing 1d6 penetrating damage. At the start of each of their '
        'turns, the target makes a Constitution (Stamina) test against your '
        'spellpower. On a failure, they take another 1d6 penetrating damage '
        'and a cumulative -2 Speed penalty. On a success, the spell ends. '
        'The spell lasts at most a number of rounds equal to your Magic. '
        "Those killed by Winter's Grasp are left frozen.",
    'spell.glyph_of_neutralization.name': 'Glyph of Neutralization',
    'spell.glyph_of_neutralization.description':
        "The bane of mages, this glyph draws mana out of its target and "
        'keeps them from casting spells. You draw it on the ground within 2 '
        'yards of you. The first enemy to come within 2 '
        'yards of the glyph triggers it. When that happens, everyone within '
        '10 yards loses 3d6 + Magic MP and must make a Magic (Creation) '
        'test against your spellpower. On a failure, they lose the ability '
        'to cast spells for 1d3 rounds. You can keep a number of glyphs of '
        'neutralization equal to your Magic. Each glyph works only once.',
    'spell.glyph_of_preservation.name': 'Glyph of Preservation',
    'spell.glyph_of_preservation.description':
        'You draw a faint glyph on a target made of dead organic material. '
        'The spell halts the decay of the material, keeping it fresh for a '
        'month. A glyph of preservation can be renewed while it lasts, '
        'extending its effect by another month. When the glyph expires, the '
        'decay picks up where it left off. This spell is used to preserve '
        'food and corpses or to protect valuable items made of wood, paper '
        'or leather.',
    'spell.glyph_of_paralysis.name': 'Glyph of Paralysis',
    'spell.glyph_of_paralysis.description':
        'You draw an invisible glyph on the ground within 2 yards of you. '
        'The first enemy to come '
        'within 2 yards of the glyph triggers it. When the glyph triggers, '
        'the target must succeed on a Constitution (Stamina) test against '
        'your spellpower or be paralyzed for 1d3 rounds. A paralyzed '
        'character cannot take actions and has Defense 7. You can keep a '
        'number of glyphs of paralysis equal to your Magic. Each glyph works '
        'only once.',
    'spell.glyph_of_repulsion.name': 'Glyph of Repulsion',
    'spell.glyph_of_repulsion.description':
        'You quickly trace an arcane symbol on the ground in front of you '
        'and strike it with all your power, sending out a wave of force that '
        'throws back enemies within 10 yards. These enemies are pushed 10 '
        'yards and must succeed on a Constitution (Stamina) or Dexterity '
        '(Acrobatics) test against your spellpower or fall to the ground.',
    'spell.glyph_of_sealing.name': 'Glyph of Sealing',
    'spell.glyph_of_sealing.description':
        'You touch any object that can close, from a chest to a gate, '
        'drawing a faint glyph that joins its two surfaces. Once the glyph '
        'of sealing is complete, the object stays closed, and only you or '
        'someone you named when casting the spell can open it. For everyone '
        'else, the only way to break the seal is to break the object - for '
        'example, by smashing a jar or knocking down a door. The glyph lasts '
        'until the object is opened. After that it must be cast again to '
        'seal the object once more.',
    'spell.glyph_of_warding.name': 'Glyph of Warding',
    'spell.glyph_of_warding.description':
        'You trace a glyph on the ground within 2 yards of you. Allies '
        'within 3 yards of the '
        'glyph of warding get +2 on Willpower tests and to Defense against '
        'ranged attacks as long as they stay inside the area of the glyph. '
        'The glyph lasts until the end of the encounter. You can keep a '
        'number of glyphs of warding equal to your Magic (although the '
        'effects of several glyphs do not stack on the same target).',
    'spell.grease.name': 'Grease',
    'spell.grease.description':
        'You create a pool of slippery grease covering an area up to 10 '
        'yards across anywhere within 30 yards of you. Anyone inside the '
        'area when the spell is cast, who enters it or who moves within it '
        'must succeed on a Dexterity (Acrobatics) test against your '
        'spellpower or fall to the ground. The grease is flammable: contact '
        'with fire ignites it, dealing 1d6 penetrating damage to everyone in '
        'the area. This fire burns for a number of rounds equal to your '
        'Magic (consuming the grease). Characters inside the area take 1d6 '
        'penetrating damage on their turn each round until they leave. '
        'Unburned grease stays indefinitely, clearing only with rain or if '
        'washed away.',
    'spell.horror.name': 'Horror',
    'spell.horror.description':
        'You overwhelm a visible target within 20 yards with a wave of '
        'utter terror. The target makes a Willpower (Self-Discipline or '
        'Courage) test against your spellpower. On a failure, they can do '
        'nothing but cower in fear. A target who fails can try again at the '
        'start of each of their turns.',
    'spell.inferno.name': 'Inferno',
    'spell.inferno.description':
        'Calling on the pure elements of creation, you set ablaze a column '
        'of air with a 6 yard radius and 12 yards high anywhere within 50 '
        'yards. Any ally or enemy who enters the inferno or starts their '
        'turn in it takes 3d6 + Magic damage. Targets who succeed on a '
        'Dexterity (Acrobatics) test against your spellpower take only 2d6 '
        'damage, but fall prone. In addition, any target who leaves the '
        'column of fire keeps burning, taking 1d6 damage at the start of '
        'their turn until they succeed on a Dexterity (Acrobatics) test '
        'against your spellpower to put out the flames. The column lasts one '
        'round, but you can extend it for a second round by spending 10 MP '
        'at the start of your next turn as a free action.',
    'spell.levitate.name': 'Levitate',
    'spell.levitate.description':
        'You use telekinetic force to move an inanimate object. When you '
        'cast Levitate, split your Magic as you like between the effective '
        'Dexterity and Strength the object has while you handle it (neither '
        'can be lower than 0). The spell lasts one round. You can spend 1 MP '
        'at the start of your turn to keep it for another round. Once the '
        'spell is cast, moving the object is a minor action, unless you do '
        'something like attack with a levitated weapon (a major action). '
        'Attack rolls use the Strength or Dexterity you assigned when '
        'casting (depending on the kind of weapon or object), but you use '
        'your Spirit focus instead of the relevant weapon focus. Most '
        'objects deal damage as improvised weapons. Weapons deal their '
        'normal damage if you have their weapon group, otherwise they deal '
        'damage as improvised weapons. You must be able to see the object to '
        'handle it; the spell ends if it leaves your line of sight. A '
        'levitated object has Speed equal to your Magic x 3. If you try to '
        "pull an object out of someone's hands, the holder can resist with "
        'an opposed test of Strength (Might) against Magic (Spirit). If they '
        'win, the spell ends.',
    'spell.spell_wisp.name': 'Spell Wisp',
    'spell.spell_wisp.description':
        'You summon a small insubstantial sphere that floats near you for an '
        'hour, boosting the power of your spells. While the wisp helps you, '
        'you get +1 spellpower. The wisp is intangible and cannot be '
        'attacked or touched.',
    'spell.death_magic.name': 'Death Magic',
    'spell.death_magic.description':
        'You use the lingering life force of dying creatures to restore your '
        'own. Any living creature that dies within 6 yards of you restores '
        "Health to you equal to the creature's Constitution (minimum 1). You "
        'cannot go above your maximum Health. The spell lasts a number of '
        'rounds equal to your Magic. This spell and Death Syphon cannot be '
        'kept up at the same time (casting one cancels the other).',
    'spell.affliction_hex.name': 'Affliction Hex',
    'spell.affliction_hex.description':
        'You curse a visible target within 30 yards and every other enemy '
        'within 10 yards of the target. Until the end of the encounter, '
        'those affected by Affliction Hex take a -2 penalty to all tests '
        'against spellpower. A primary target who succeeds on a Magic '
        '(Entropy) test against your spellpower takes only a -1 penalty and '
        'cancels the effects on the secondary targets. Secondary targets can '
        'also make Magic (Entropy) tests, but their success or failure only '
        'affects themselves.',
    'spell.misdirection_hex.name': 'Misdirection Hex',
    'spell.misdirection_hex.description':
        'An enemy within 30 yards is struck by terrible luck that makes '
        'their attacks fruitless. The victim takes a -2 penalty to attack '
        'rolls and cannot generate stunt points. The target can make a Magic '
        '(Entropy) or Willpower (Courage) test against your spellpower as a '
        'free action on each of their turns to cancel the spell. Otherwise, '
        'the spell ends after a number of rounds equal to your Magic.',
    'spell.curse_of_mortality.name': 'Curse of Mortality',
    'spell.curse_of_mortality.description':
        'This spell brings a single enemy within 30 yards closer to '
        'inevitable death. The target takes 2d6 + Magic penetrating damage when the spell is cast, '
        'plus 1d6 + Magic penetrating damage at the start of each of their '
        'turns. In addition, they cannot regain Health in any way. The curse '
        'lasts a number of rounds equal to your Magic. If the target '
        'succeeds on a Constitution (Stamina) test against your spellpower '
        'when the spell is cast, they can regain Health normally.',
    'spell.death_hex.name': 'Death Hex',
    'spell.death_hex.description':
        'You curse an enemy within 30 yards to feel the full force of every '
        'blow they take. All attacks against '
        'the target get +3, deal +3 damage and automatically generate +2 SP '
        'on a hit, even if no doubles are rolled. The target can make a '
        'Magic (Entropy) or Willpower (Morale) test against your spellpower '
        'as a free action each turn to cancel the spell. Otherwise, the '
        'spell ends after a number of rounds equal to your Magic.',
    'spell.vulnerability_hex.name': 'Vulnerability Hex',
    'spell.vulnerability_hex.description':
        'You curse a visible target within 20 yards, making them more '
        'vulnerable to attacks and spells. Until the end of the encounter, '
        'they take a -1 penalty to Defense and a -2 penalty to ability tests '
        'against spellpower. A target who succeeds on a Magic (Entropy) test '
        'against your spellpower takes only the Defense penalty. A character '
        'can suffer only one Vulnerability Hex at a time.',
    'spell.spirit_mark.name': 'Spirit Mark',
    'spell.spirit_mark.description':
        'You mark an enemy within 30 yards for spirits to attack. Until the '
        'end of the encounter, they take 1d6 + Willpower penetrating damage '
        'each turn. The target can make a Magic (Entropy) or Willpower '
        '(Morale) test against your spellpower to resist the spell. '
        'Otherwise, the spell lasts a number of rounds equal to your Magic. '
        'If a target dies while marked, their spirit rises to fight for the '
        "caster for a number of turns equal to the mage's Willpower. The "
        'spirit has the stats of the dead, but ignores terrain effects, and '
        'only spells and enchanted weapons can harm it.',
    'spell.lasting_mark.name': 'Lasting Mark',
    'spell.lasting_mark.description':
        'As Spirit Mark, but it marks an enemy within 40 yards, and the '
        'target takes 2d6 + Willpower penetrating damage each turn. In '
        'addition, if the target dies while marked, the spirit is much '
        'stronger and fights for the caster for much longer. The spirit gets '
        '+2 to attack and damage and fights for the caster for a number of '
        "rounds equal to twice the mage's Willpower before it departs.",
    'spell_specialization.force_mage': 'Force Mage',
    'spell.memory.name': 'Memory',
    'spell.memory.description':
        'You touch a target and make them forget or remember a specific '
        'memory. You can remove the memory of an event that happened at most '
        'a number of hours ago equal to your Magic, but you can restore a '
        'memory from any time, as long as it is of an event the target '
        'really witnessed. The target gets a Willpower (Self-Discipline) '
        'test against your spellpower to avoid losing a memory. The GM '
        'decides how big the affected memory is. In general, it should be a '
        'single incident or experience lasting at most your Magic in hours.',
    'spell.miasma.name': 'Miasma',
    'spell.miasma.description':
        'A sickly green mist rises from your feet and spreads in a 10 yard '
        'radius around you. All enemies who enter the miasma or start their '
        'turn in it must make a Constitution (Stamina) test against your '
        'spellpower or take a -2 penalty to attacks and Defense until the '
        'start of their next turn, even once they have left the mist. The '
        'spell '
        'lasts one round, but you can extend it by spending 2 MP as a free '
        'action at the start of your following turns.',
    'spell.weather_weaving.name': 'Weather Weaving',
    'spell.weather_weaving.description':
        'You command the weather in an area with a radius equal to your '
        'Magic in miles. You can raise or lower the temperature by '
        'about 10 degrees, make it rain or snow (or stop it), or make the '
        'sky cloudy or clear, but you cannot create weather impossible for '
        'the area or season (no snow in midsummer or rain in the desert, for '
        'example). The weather forms within eight hours of casting. Casting '
        'several times (and spending the mana) over several days can extend '
        'the effect, making more dramatic changes.',
    'spell.shape_earth.name': 'Shape Earth',
    'spell.shape_earth.description':
        'You can shape and move a mass of sand, earth or even stone within 6 '
        'yards. The spell lets you move earthen materials with an effective '
        'Strength equal to twice your Magic. The materials do not levitate; '
        'they are pushed or pulled along the ground. The GM decides how fast '
        'they can be moved, based on their mass and the effective Strength. '
        'You can also shape objects as if they were clay. The GM may ask for '
        'a Magic (Creation) test if you want a specific, precise result. To '
        'keep the spell going, you must spend 1 MP at the start of each of '
        'your turns. Once you stop, the materials stay where they are, '
        'subject to ordinary natural forces (such as gravity). Shaped stone '
        'keeps its new form as long as it can bear its own weight.',
    'spell.wind_weaving.name': 'Wind Weaving',
    'spell.wind_weaving.description':
        'You make the wind blow in any direction you like, in a gust strong '
        'enough to put out candles and other small flames or to scatter '
        'light objects such as leaves or paper. You can direct the wind for '
        'up to an hour, though changing its direction or strength takes a '
        'major action. Among other things, Wind Weaving is used to drive '
        'ships without relying on fickle weather, and to calm winds that '
        'could cause trouble.',
    'spell.blizzard.name': 'Blizzard',
    'spell.blizzard.description':
        'This spell conjures a blizzard with a 5 yard radius centered '
        'anywhere within 50 yards. Anyone inside the howling wind takes '
        '2d6 + Magic penetrating damage and must succeed on a Dexterity '
        '(Acrobatics) test against your spellpower or slip and fall on the '
        'built-up ice. Targets who start their turn inside the blizzard take '
        '1d6 more penetrating damage and must make an immediate test to '
        'avoid falling. Attacks made inside the blizzard take a -2 penalty '
        '(melee) or -5 (ranged). The spell lasts one round, but you can '
        'extend it by spending 10 MP as a free action at the start of your '
        'following turns.',
    'spell.death_cloud.name': 'Death Cloud',
    'spell.death_cloud.description':
        'You release a cloud of entropic energy with a 5 yard radius '
        'centered anywhere within 50 yards. Any ally or enemy who enters '
        'the cloud or starts their turn in it takes 3d6 + Magic penetrating '
        'damage. Targets who succeed on a Constitution (Stamina) test '
        'against your spellpower take only 2d6 penetrating damage. The spell '
        'lasts one round, but you can extend it by spending 10 MP per extra '
        'round, paid as a free action at the start of each turn.',
    'spell.entropic_cloud.name': 'Entropic Cloud',
    'spell.entropic_cloud.description':
        'You spread a cloud of entropic energy in a 20 yard radius from '
        'your own body and command the chaos of battle. The cloud stays '
        'where it was cast and does not move with you. While they are inside '
        'the cloud, you and your allies get +2 on all attacks and +1 SP on '
        'every roll that generates stunt points. Enemies inside the cloud '
        'take a -2 penalty on all attacks and -1 SP on every roll that '
        'generates stunt points, unless they succeed on a Magic (Entropy) '
        'test against your spellpower. They make the test when you cast the '
        'spell and each time they enter the cloud. The spell lasts until the '
        'end of the encounter.',
    'spell.heroic_offense.name': 'Heroic Offense',
    'spell.heroic_offense.description':
        'Your touch fills an ally with magical might. The target gets +1 '
        'Strength until the end of the encounter.',
    'spell.paralyze.name': 'Paralyze',
    'spell.paralyze.description':
        'Strands of entropic energy wrap an opponent within 30 yards. The '
        'target makes a Constitution (Stamina) test against your spellpower. '
        'On a failure, they are paralyzed - their Speed drops to 0, they '
        'lose their Dexterity bonus to Defense and cannot take actions (but '
        'are not subject to coup de grace unless unconscious or dying). On a '
        'success, their Speed is reduced by 25% (rounded up). Both effects '
        'last for the rest of the encounter. A paralyzed target gets a new '
        'test at the start of their turn each round. A success ends the '
        'paralysis, but their Speed stays reduced by 25%.',
    'spell.mass_paralysis.name': 'Mass Paralysis',
    'spell.mass_paralysis.description':
        'Strands of entropic energy wrap every enemy within 30 yards. Each '
        'target makes a Constitution (Stamina) test against your spellpower. '
        'On a failure, they are all but paralyzed - their Speed drops to 2, '
        'they lose their Dexterity bonus to Defense and cannot take actions '
        '(but are not subject to coup de grace unless unconscious or dying). '
        'On a success, they no longer add their Dexterity to their Speed. A '
        'paralyzed target gets a new test at the start of their turn each '
        'round. The spell lasts a number of rounds equal to your Magic.',
    'spell.stone_step.name': 'Stone Step',
    'spell.stone_step.description':
        'You sink into the earth or stone under your feet and come back up '
        'anywhere within 24 yards, rising from below without warning. This '
        'is not teleportation: you travel under the ground. There can be no '
        'break in the earth or stone between the start and end points (you '
        'could not get from one clay roof to another with this spell, for '
        'example), but mortar generally works as well as stone.',
    'spell.waking_nightmare.name': 'Waking Nightmare',
    'spell.waking_nightmare.description':
        'You trap an enemy within 20 yards in a waking nightmare. The '
        'target makes a Willpower (Self-Discipline) test against your '
        'spellpower. On a failure, they fall into a trance and attack their '
        'enemies as best they can, but can retry the test each following '
        'turn until they wake. A sleeping target takes a -3 penalty on the '
        'first test.',
    'spell.petrify.name': 'Petrify',
    'spell.petrify.description':
        'A target within 30 yards makes a Constitution (Stamina) test '
        'against your spellpower. On a failure, they are turned to stone. A '
        'petrified character has their Defense reduced to 7, but gets +5 '
        'Armor and is not subject to coup de grace. The only action they can '
        'take is to retry the test until they succeed and break the spell.',
    'spell.ensnare.name': 'Ensnare',
    'spell.ensnare.description':
        'You cast out tendrils of pure nature magic that pull enemies toward '
        'you. You can target up to a number of enemies equal to your Magic '
        'within 8 yards. Each target must succeed on a Strength (Might) '
        'test against your spellpower or be pulled next to you (or as close '
        'as terrain and other obstacles allow). Targets who fail the roll '
        'with a 1, 2 or 3 on the Dragon Die also take penetrating damage '
        'equal to half your Magic as the tendrils lash and squeeze.',
    'spell.crushing_prison.name': 'Crushing Prison',
    'spell.crushing_prison.description':
        'You wrap an enemy within 20 yards in a shrinking prison of force. '
        'The spell deals 1d6 + Magic damage, and the target must succeed on '
        'a Constitution (Stamina) test against your spellpower or be held in '
        'place. Held targets cannot move, though they can attack and cast '
        'spells through the prison of force. They also take 2d6 + Magic more '
        'damage at the start of their next turn and stay held until they '
        'succeed on a Constitution (Stamina) or Strength (Might) test against '
        'your spellpower to break free. Targets who fail a third test take '
        'another 3d6 + Magic damage at the start of their next turn and stay '
        'held until they break free, but take no more damage on later turns.',
    'spell.anti_magic_ward.name': 'Anti-Magic Ward',
    'spell.anti_magic_ward.description':
        'You protect yourself or an ally within 10 yards against harmful magic until the end of the '
        'encounter, giving them +5 on all tests made to resist spellpower.',
    'spell.life_ward.name': 'Life Ward',
    'spell.life_ward.description':
        'You conjure a protective aura around an ally within 10 yards. The '
        "first time the target's Health drops below 10, they regain 2d6 "
        'Health. Life Ward fades once it triggers (or at the end of the '
        'encounter).',
    'spell.stonefist.name': 'Stonefist',
    'spell.stonefist.description':
        'You hurl a magical rock at a visible enemy within 20 yards. The '
        'rock deals 1d6 + Magic penetrating damage and knocks the target '
        'prone. If the target succeeds on a Constitution (Stamina) test '
        'against your spellpower, they take only 1d6 penetrating damage and '
        'are not knocked prone.',
    'spell.fist_of_the_maker.name': 'Fist of the Maker',
    'spell.fist_of_the_maker.description':
        'You slam your enemies to the ground with magical force. You create '
        'a blast with a 4 yard radius centered anywhere visible within 24 '
        'yards. Targets caught in the blast take 1d6 penetrating damage and '
        'are knocked prone. Targets who succeed on a Constitution (Stamina) '
        'test against your spellpower are only knocked prone.',
    'spell.mana_cleanse.name': 'Mana Cleanse',
    'spell.mana_cleanse.description':
        'You use your mana to block the mana of other mages. For the rest of '
        'the encounter, if anyone spends mana points within 16 yards of '
        'you to cast a spell or keep one going, you can spend your own mana '
        'points to cancel the spell, one for one. For example, if a mage '
        'spends 4 MP to cast a spell within 16 yards of you, you can spend 4 '
        'MP to cancel it. This spell does not reveal what the other mage is '
        'trying to cast, only how many MP are being spent.',
    'spell.pull_of_the_abyss.name': 'Pull of the Abyss',
    'spell.pull_of_the_abyss.description':
        'You use telekinetic force to bunch your enemies together and slow '
        'them down. You create an area of force with a 6 yard radius '
        'centered anywhere within 30 yards. Those caught inside must '
        'succeed on a Strength (Might) test against your spellpower or be '
        'pulled to the center of the area (or as close as terrain and '
        'obstacles allow). Affected enemies cannot run and take a -6 penalty '
        'to Speed and -2 to attack and spellcasting rolls for one round. '
        'Enemies who succeed take only a -1 penalty to attack and '
        'spellcasting rolls.',
    'spell.arcane_bolt.name': 'Arcane Bolt',
    'spell.arcane_bolt.description':
        'A bolt of magical energy flies from your hand or staff and strikes '
        'a visible target within 30 yards, dealing 2d6 damage plus the '
        'Dragon Die of your casting roll. If the target succeeds on a '
        'Dexterity (Acrobatics) test against your spellpower, they take only '
        '1d6 damage.',
    'spell.flame_blast.name': 'Flame Blast',
    'spell.flame_blast.description':
        'Flames burst from your hands, burning every creature in an area 2 '
        'yards wide and 8 yards long. The creatures take 2d6+1 damage, or '
        'only 1d6+1 damage if they succeed on a Dexterity (Acrobatics) test '
        'against your spellpower.',
    'spell.animate_dead.name': 'Animate Dead',
    'spell.animate_dead.description':
        'A wave of spirit energy enters a corpse you touch, bringing it back '
        'to life under your command. The corpse stays animated for a number '
        'of minutes equal to your Magic, or until you release it from the '
        'spell. Use the skeleton stats from the rulebook for the animated '
        'dead. In special circumstances, the GM can make up unique stats to '
        'reflect who the body was in life.',
    'spell.regeneration.name': 'Regeneration',
    'spell.regeneration.description':
        'Serious wounds close and broken bones knit as you speed up the '
        'natural healing of a target you touch, or your own, doing in an hour '
        'what would normally take weeks. The target regains 3d6 + Magic '
        'Health and is healed of any major injuries, such as broken bones or damaged organs. '
        'Powerful as it is, this magic does not regrow severed body parts. '
        'It also cannot cure diseases or poisons, though it can ease some '
        'symptoms.',
    'spell.rejuvenate.name': 'Rejuvenate',
    'spell.rejuvenate.description':
        'You channel regenerative energy into an ally within 10 yards. The '
        'target regains 1d6 Health right away, and 1d6 more Health at the '
        'start of their turn each round, for a number of rounds equal to '
        'your Magic.',
    'spell.mass_rejuvenation.name': 'Mass Rejuvenation',
    'spell.mass_rejuvenation.description':
        'As Rejuvenate, but it can affect several allies. Each target after '
        'the first costs 5 more MP.',
    'spell.lightning.name': 'Lightning',
    'spell.lightning.description':
        'A bolt of electricity leaps from your outstretched hand or staff, '
        'striking a target within 30 yards. The bolt deals 2d6 + Magic '
        'penetrating damage. If the target succeeds on a Constitution '
        '(Stamina) test against your spellpower, they take 1d6 + Magic '
        'penetrating damage.',
    'spell.invigorate.name': 'Invigorate',
    'spell.invigorate.description':
        'You send out waves of mana that rouse your allies. Allies within 10 '
        'yards of you get +1 SP whenever they generate stunt points. The '
        'spell lasts one round, but you can extend it by spending 1 MP per '
        'extra round, paid as a free action at the start of each turn.',
    'spell.revival.name': 'Revival',
    'spell.revival.description':
        'Your touch helps your fallen allies rise. A dying target next to '
        'you regains Health equal to 10 + their Constitution + your Magic. '
        'Since dying characters cannot take actions, you cannot cast this '
        'spell on yourself.',
    'spell.death_syphon.name': 'Death Syphon',
    'spell.death_syphon.description':
        'You use the entropic energy around you to regain mana. Any living '
        'creature that dies within 6 yards of you while this spell is '
        "active restores mana points equal to the creature's Magic (minimum "
        '1). You cannot go above your maximum mana points. Death Syphon '
        'lasts a number of rounds equal to your Magic. This spell and Death '
        'Magic cannot be kept up at the same time (casting one cancels the '
        'other).',
    'spell.tempest.name': 'Tempest',
    'spell.tempest.description':
        'You create a small electrical storm with a 4 yard radius centered '
        'anywhere within 40 yards. Anyone who is in the storm area on the '
        'cast, enters it or starts their turn in it takes 2d6 + Magic '
        'penetrating damage from the lightning. Targets who succeed on '
        'a Constitution (Stamina) test against your spellpower take only 1d6 '
        'penetrating damage. The spell lasts one round, but you can extend '
        'it by spending 10 MP per extra round, paid as a free action at the '
        'start of each turn.',
    'spell.earthquake.name': 'Earthquake',
    'spell.earthquake.description':
        'The ground shakes in an area with a 6 yard radius centered '
        'anywhere within 30 yards. Anyone in the area takes a -2 penalty to '
        'Defense and a -5 penalty to Speed. On the cast, on entering the '
        'area and at the start of their turn in it, targets must also '
        'succeed on a Dexterity (Acrobatics) test against your spellpower or '
        'fall. The '
        'spell lasts one round, but you can extend it by spending 5 MP per '
        'extra round, paid as a free action at the start of each turn.',
    'spell.dowse.name': 'Dowse',
    'spell.dowse.description':
        'You extend your senses in a 100 yard radius to find an object. The '
        'spell can find a generic item (for example, a source of clean water '
        'or the nearest gem) or a specific one (for example, Cauld Creek or '
        "your uncle's lost signet ring). You must know any specific item "
        'well enough to picture it in your mind. The GM can reveal where the '
        'object is right away if it is in range, or give you 5 SP to spend '
        'on exploration stunts.',
  },
  'uk': {
    'spell_school.creation': 'Творення',
    'spell_school.entropy': 'Ентропія',
    'spell_school.spirit': 'Дух',
    'spell_school.primal': 'Первісна',
    'spell_type.attack': 'Атака',
    'spell_type.defense': 'Захист',
    'spell_type.enhancement': 'Посилення',
    'spell_type.utility': 'Допоміжне',
    'spell_casting_time.major_action': 'Основна дія',
    'spell_casting_time.one_minute': '1 хвилина',
    'spell_casting_time.five_minutes': '5 хвилин',
    'spell_casting_time.one_hour': '1 година',
    'spell_specialization.arcane_warrior': 'Арканний воїн',
    'spell_specialization.spirit_healer': 'Цілитель духу',
    'spell.stones_embrace.name': 'Обійми каменю',
    'spell.stones_embrace.description':
        'Земля поглинає й сковує ноги ворогів у межах 30 метрів, кількість '
        'яких не перевищує вашу Магію, якщо вони не пройдуть перевірку СИЛИ '
        '(МІЦЬ) проти вашої сили заклинань. Скутий ворог може витратити '
        'другорядну дію у свій хід, щоб повторити перевірку.',
    'spell.shelter.name': 'Укриття',
    'spell.shelter.description':
        'Заклинання створює мерехтливий купол до 6 метрів у діаметрі й '
        '3 метри заввишки в центрі. Усередині прохолодно, сухо й затишно, '
        'хоч би яка погода була ззовні. Купол захищає від опадів і дрібних '
        'уламків, але не від атак. Ви керуєте освітленням усередині - від '
        'напівтемряви (трохи темніше, ніж ззовні) до світла ліхтаря. Укриття '
        'тримається до 12 годин або доки ви його не розвієте. Одночасно ви '
        'можете підтримувати лише одне укриття.',
    'spell.hallucination.name': 'Галюцинація',
    'spell.hallucination.description':
        'Ви створюєте в розумі цілі в межах 30 метрів зорову, слухову чи '
        'нюхову галюцинацію заввишки й завширшки до вашої Магії в метрах. '
        'Ви можете додати інші цілі по 5 ОМ за кожну. Щоб розпізнати ілюзію, '
        'цілі мають пройти перевірку СПРИЙНЯТТЯ (СЛУХ, ЗІР або НЮХ) проти '
        'вашої сили заклинань. "Доторк" до галюцинації одразу викриває '
        'обман. Галюцинація триває, доки ви витрачаєте вільні дії, щоб '
        'зосереджуватися на ній.',
    'spell.haste.name': 'Прискорення',
    'spell.haste.description':
        'Заклинання перетворює мага чи союзника в межах 30 метрів на розмиту тінь на полі бою, '
        'що рухається й атакує з неймовірною швидкістю. Ціль отримує +10 до '
        'Швидкості. Крім того, трюк Блискавична атака коштує їй 2 очки '
        'трюків, і вона може купувати його кілька разів за раунд (ці '
        'додаткові атаки не дають очок трюків). Заклинання діє один раунд, '
        'але ви можете продовжити його, витрачаючи 10 ОМ за кожен '
        'додатковий раунд вільною дією на початку кожного ходу.',
    'spell.rock_armor.name': "Кам'яний обладунок",
    'spell.rock_armor.description':
        "Ваша шкіра стає твердою, як камінь. Кам'яний обладунок має "
        'показник обладунку, що дорівнює вашій Магії. Заклинання діє 1 '
        'годину, але його можна продовжити: за кожне ОМ понад перші 3 '
        "кам'яний обладунок діє ще годину, загалом до 6 годин. Маг в "
        'обладунку не отримує від цього заклинання жодної користі. Це '
        'заклинання можна накласти лише на себе.',
    'spell.frost_weapons.name': 'Крижана зброя',
    'spell.frost_weapons.description':
        'Приготована зброя ближнього бою, ваша й усіх союзників у межах 10 метрів '
        'від вас, дихає морозом і завдає +2 проникної шкоди. Холод триває '
        'одну хвилину. Накладаючи заклинання, ви можете продовжити його, '
        'витративши 3 ОМ за кожну додаткову хвилину. Заклинання не шкодить '
        "зброї й може бути накладене на полум'яну та телекінетичну зброю. "
        'Проникною є лише додаткова шкода.',
    'spell.flaming_weapons.name': "Полум'яна зброя",
    'spell.flaming_weapons.description':
        'Як Крижана зброя, але зброя спалахує полум\'ям і завдає +1d6 '
        'шкоди.',
    'spell.telekinetic_weapons.name': 'Телекінетична зброя',
    'spell.telekinetic_weapons.description':
        'Як Крижана зброя, але зброя пульсує арканною силою й отримує бонус '
        'до шкоди, що дорівнює вашій Магії. Будь-яка атака зачарованою '
        'зброєю може використати трюк Пробити обладунок на 1 очко трюків '
        'дешевше (це можна поєднувати з іншими ефектами, як-от бонусами '
        'трюків розбійника 2 рівня, щоб знизити вартість трюку до 0 очок).',
    'spell.daze.name': 'Приголомшення',
    'spell.daze.description':
        'Ви зачаровуєте видиму ціль у межах 10 метрів. Якщо вона пройде '
        'перевірку СИЛИ ВОЛІ (САМОДИСЦИПЛІНА) проти вашої сили заклинань, '
        'то трохи розгублюється й отримує штраф -1 до всіх перевірок '
        'здібностей до початку вашого наступного ходу. Якщо провалить - '
        'отримує той самий штраф і не може виконувати жодних дій у свій '
        'наступний хід.',
    'spell.aura_of_might.name': 'Аура могутності',
    'spell.aura_of_might.description':
        'Магія тече крізь вас і дає +2 до шкоди атаками ближнього бою '
        'протягом однієї хвилини.',
    'spell.heroic_aura.name': 'Героїчна аура',
    'spell.heroic_aura.description':
        'Заклинання огортає ціль у межах 30 метрів аурою, що відхиляє атаки. '
        'Ціль отримує +2 до Захисту до кінця сутички. Не поєднується із '
        'заклинаннями, що визначають Захист за вашою силою заклинань, як-от '
        'Арканний щит і Щит Тіні.',
    'spell.fireball.name': 'Вогняна куля',
    'spell.fireball.description':
        'Ви кидаєте іскру на відстань до 50 метрів, і вона вибухає вогняною '
        'кулею з радіусом 4 метри. Кожен у зоні вибуху отримує 3d6 + Магія '
        'шкоди й має пройти перевірку СПРИТНОСТІ (АКРОБАТИКА) проти вашої '
        'сили заклинань, інакше його збиває з ніг.',
    'spell.walking_bomb.name': 'Ходяча бомба',
    'spell.walking_bomb.description':
        'Ви насичуєте кров супротивника в межах 10 метрів їдкою отрутою. '
        'Під час накладання заклинання завдає 1d6+1 проникної шкоди. На '
        'початку кожного свого ходу жертва проходить перевірку СТАТУРИ '
        '(ВИТРИВАЛІСТЬ) проти вашої сили заклинань. У разі успіху '
        'заклинання припиняється. У разі провалу вона отримує ще 1d6+1 '
        "проникної шкоди. Якщо шкода від заклинання знижує Здоров'я цілі "
        "до 0, вона вибухає дощем крові, плоті й кісток. Кожен у межах 4 "
        'метрів від жертви отримує 2d6 шкоди.',
    'spell.virulent_walking_bomb.name': 'Заразна ходяча бомба',
    'spell.virulent_walking_bomb.description':
        'Як Ходяча бомба, але початкова шкода становить 2d6 + Магія (шкода '
        'щоходу лишається 1d6+1). Крім того, якщо жертва помирає, поки діє '
        'Заразна ходяча бомба, вона вибухає дощем крові й завдає 2d6 шкоди '
        'всім у радіусі 4 метрів. Жертви, зачеплені вибухом, мають пройти '
        'перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили заклинань -2, '
        'інакше стають вторинними цілями заклинання й щоходу отримують '
        '1d6 + Магія проникної шкоди, доки не пройдуть перевірку. Вторинні '
        'цілі не заражають інших.',
    'spell.force_field.name': 'Силове поле',
    'spell.force_field.description':
        'Ви оточуєте ціль у межах 25 метрів захисним полем. Ціль стає '
        'невразливою до шкоди, але не може рухатися (силове поле нерухоме), '
        'атакувати, передавати чи отримувати будь-які предмети. Заклинання '
        'та інші ефекти, що не завдають прямої шкоди, як-от Приголомшення, '
        'Висмоктування мани чи Прокляття вразливості, діють на ціль як '
        'зазвичай. Заклинання можуть виходити за межі силового поля. '
        'Заклинання діє один раунд, але, накладаючи його, ви можете '
        'продовжити дію, витративши 5 ОМ за кожен додатковий раунд.',
    'spell.repulsion_field.name': 'Поле відштовхування',
    'spell.repulsion_field.description':
        'Заклинання оточує вас енергетичним полем, що відкидає ворогів. '
        'Наприкінці вашого ходу та наприкінці кожного з двох наступних '
        'ходів від вас розходиться хвиля енергії. Вороги в межах 6 метрів '
        'мають пройти перевірку СИЛИ (МІЦЬ) проти вашої сили заклинань, '
        'інакше їх відкидає на 4 метри від вас і збиває з ніг. Щоб '
        'підтримувати заклинання, ви маєте витрачати 1 ОМ на початку '
        'кожного свого ходу, навіть у раунди без хвилі. Не можна накласти '
        'це заклинання двічі, щоб хвиля була щораунду.',
    'spell.shock.name': 'Шок',
    'spell.shock.description':
        'Електрика зривається з ваших рук чи посоха й уражає ділянку радіусом '
        '3 метри з центром будь-де в полі вашого зору. Вороги на ній отримують '
        '1d6 + Магія проникної шкоди. Цілі, що пройшли перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили '
        'заклинань, отримують лише 1d6 проникної шкоди.',
    'spell.mana_clash.name': 'Зіткнення мани',
    'spell.mana_clash.description':
        'Ви жертвуєте власними магічними запасами, щоб погасити ману ворога '
        'в межах 30 метрів. Жертва отримує 1d6 + Магія проникної шкоди. '
        'Крім того, за кожні 2 ОМ понад початкову вартість ціль отримує ще '
        '1 проникну шкоду й втрачає 2 ОМ. Якщо ціль пройде перевірку МАГІЇ '
        '(ДУХ) проти вашої сили заклинань, вона не отримує додаткової шкоди, '
        'але все одно отримує 1d6 + Магія проникної шкоди й втрачає ману, '
        'яку ви сплатили, щоб погасити. Заклинання не діє на цілі без мани.',
    'spell.cone_of_cold.name': 'Конус холоду',
    'spell.cone_of_cold.description':
        'Ви випускаєте струмінь холодного повітря завдовжки 8 метрів і '
        'завширшки 2 метри. Кожен, кого він зачепить, отримує 2d6 + Магія '
        'проникної шкоди та штраф -10 до Швидкості на кількість раундів, що '
        'дорівнює половині вашої Магії. Цілі, що пройшли перевірку СТАТУРИ '
        '(ВИТРИВАЛІСТЬ) проти вашої сили заклинань, зменшують шкоду до '
        '1d6 + Магія, а штраф до Швидкості - до -5.',
    'spell.summon_beast.name': 'Виклик звіра',
    'spell.summon_beast.description':
        'Ви закликаєте дику тварину з околиць, і вона супроводжує вас до '
        'світанку чи заходу сонця - що настане раніше. Тварина розуміє ваші '
        'накази й виконує їх, як тільки може. Хоча ви можете назвати вид '
        'тварини, Майстер гри вирішує, які тварини можуть відгукнутися. '
        'Викликана тварина не б\'ється до смерті й, імовірно, втече, якщо '
        "втратить понад половину Здоров'я (на розсуд Майстра гри), хіба що "
        'пройде перевірку СИЛИ ВОЛІ (МОРАЛЬНИЙ ДУХ) або ви пройдете '
        'перевірку СПІЛКУВАННЯ (ЛІДЕРСТВО). Цільове число цих перевірок '
        'залежить від обставин, але рідко буває нижчим за 13.',
    'spell.chain_lightning.name': 'Ланцюгова блискавка',
    'spell.chain_lightning.description':
        'Блискавка влучає в обрану вами ціль у межах 30 метрів, а тоді '
        'перескакує на до 5 обраних вами вторинних цілей у межах 10 метрів '
        'від основної. За кожну ціль після першої ви сплачуєте 3 ОМ. '
        'Основна ціль отримує 3d6 + Магія проникної шкоди, вторинні - '
        '2d6 + Магія. Ціль, що пройшла перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) '
        'проти вашої сили заклинань, зменшує свою шкоду на один кубик.',
    'spell.heal.name': 'Зцілення',
    'spell.heal.description':
        'Ваш дотик загоює рани й повертає снагу. Ціль відновлює 1d6 '
        "Здоров'я за кожне витрачене очко мани (до 3d6 за 3 ОМ). Це "
        'заклинання можна накласти й на себе.',
    'spell.group_heal.name': 'Групове зцілення',
    'spell.group_heal.description':
        'Кількість цілей у межах 10 метрів від вас, що дорівнює подвоєній '
        "вашій Магії, відновлює 1d6 Здоров'я за кожні 3 витрачені ОМ (до "
        '3d6 за 9 ОМ).',
    'spell.decompose.name': 'Розкладання',
    'spell.decompose.description':
        'Ви малюєте гліфи на цілі з неживого органічного матеріалу й '
        'прискорюєте її природне гниття. Після накладання заклинання кожна '
        'секунда для цілі дорівнює дню. Тож за хвилину вона псується так, '
        'ніби минуло два місяці, а за годину - майже десять років! Так '
        'триває, доки предмет не перетвориться на порох. Розкладання не '
        'можна розвіяти, але ви можете зупинити гниття Гліфом збереження.',
    'spell.heroic_defense.name': 'Героїчний захист',
    'spell.heroic_defense.description':
        'Ви оточуєте ціль у межах 30 метрів смугами захисної сили. Ціль '
        'отримує +5 до Захисту та +2 до Обладунку на кількість раундів, що '
        'дорівнює половині вашої Магії. Ви можете продовжити дію за 4 ОМ за '
        'кожен додатковий раунд, сплачуючи їх вільною дією на початку '
        'наступних ходів. Не поєднується із заклинаннями, що визначають '
        'Захист за вашою силою заклинань, як-от Арканний щит і Щит Тіні.',
    'spell.dispel_magic.name': 'Розвіяти магію',
    'spell.dispel_magic.description':
        'Ви намагаєтеся зняти заклинання з видимої цілі в межах 25 метрів. '
        'Пройдіть перевірку МАГІЇ (ДУХ) проти сили кожного заклинання, що '
        'діє на ціль. У разі успіху ви знімаєте це заклинання. Майстер гри '
        'може вирішити, що Розвіяти магію діє й на магічні ефекти, які не '
        'походять від заклинань. Тоді ефекту призначають силу заклинання, '
        'що відображає його опір.',
    'spell.elemental_mastery.name': 'Влада над стихіями',
    'spell.elemental_mastery.description':
        "Ви зміцнюєте зв'язок із силами стихій. Ваші первісні атакувальні "
        'заклинання завдають +2 шкоди (зокрема непрямої, як-от від Крижаної '
        'зброї). Заклинання діє одну хвилину, але, накладаючи його, ви '
        'можете продовжити дію, витративши 4 ОМ за кожну додаткову хвилину.',
    'spell.sleep.name': 'Сон',
    'spell.sleep.description':
        'Вороги в межах 10 метрів від точки на відстані до 30 метрів від '
        'вас засинають, якщо не пройдуть перевірку СИЛИ ВОЛІ '
        '(САМОДИСЦИПЛІНА) проти вашої сили заклинань. Уражені цілі можуть '
        'повторювати перевірку щоходу, доки не прокинуться. Спляча ціль має '
        'Захист 10, але її не можна добити ударом милосердя, і вона '
        'прокидається, якщо отримує будь-яку шкоду.',
    'spell.mana_drain.name': 'Висмоктування мани',
    'spell.mana_drain.description':
        "Ви створюєте паразитичний зв'язок із видимою ціллю в межах 30 "
        'метрів, здатною накладати заклинання, якщо вона не пройде '
        'перевірку МАГІЇ (ДУХ) проти вашої сили заклинань. До кінця сутички '
        'уражена ціль має витрачати 1 додаткове очко мани щоразу, коли '
        'накладає заклинання. Щоразу, коли це стається, ви отримуєте 1 очко '
        'мани.',
    'spell.drain_life.name': 'Висмоктування життя',
    'spell.drain_life.description':
        'Ви висмоктуєте життєву енергію видимої цілі в межах 10 метрів. '
        "Ціль отримує 1d6 + Магія проникної шкоди, а ви відновлюєте стільки "
        "ж Здоров'я. Це лише загоює отриману вами шкоду й не підіймає "
        "Здоров'я понад звичайне. Якщо ціль пройде перевірку СТАТУРИ "
        '(ВИТРИВАЛІСТЬ) проти вашої сили заклинань, шкода становить лише '
        '1d6.',
    'spell.dream_sending.name': 'Надіслати сон',
    'spell.dream_sending.description':
        'Ви надсилаєте крізь Тінь сон певній цілі, яку маєте знати. Коли '
        'ціль наступного разу засне, їй насниться саме цей сон. Ви можете '
        'задати загальний сюжет сну, зокрема розмови (щоб передати '
        'повідомлення), але не можете передбачити реакцію цілі й насправді '
        'з нею не взаємодієте. Надісланий сон не може тривати понад годину. '
        'Хоча сон може вплинути на рішення цілі (наприклад, знаменнями чи '
        'важливими відомостями), він не має прямої влади над її розумом. '
        'Надіслати сон не діє на цілі, які не бачать снів, як-от гномів чи '
        'Спокійних.',
    'spell.stinging_swarm.name': 'Жалючий рій',
    'spell.stinging_swarm.description':
        'Навколо ворога в межах 30 метрів з\'являється рій комах. На '
        'початку кожного ходу ціль отримує 2d6 + Магія проникної шкоди й '
        'має пройти перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили '
        'заклинань, інакше отримує штраф -2 до атак і перевірок накладання '
        'заклинань. Рій тримається кількість раундів, що дорівнює половині '
        'вашої Магії. Якщо ціль загине, перш ніж рій розвіється, він '
        'перелітає на іншого ворога в межах 20 метрів.',
    'spell.arcane_shield.name': 'Арканний щит',
    'spell.arcane_shield.description':
        'Ви створюєте арканну ауру, що відхиляє атаки. Ваш Захист стає '
        'рівним вашій силі заклинань (10 + Магія + фокус). Заклинання діє '
        'один раунд, але, накладаючи його, ви можете продовжити дію, '
        'витративши 1 ОМ за кожен додатковий раунд.',
    'spell.spell_shield.name': 'Магічний щит',
    'spell.spell_shield.description':
        'Ви використовуєте свою магічну силу, щоб захиститися від заклинань. '
        'Магічний щит діє кількість раундів, що дорівнює вашій Магії. '
        'Протягом цього часу щоразу, коли вас обирають ціллю заклинання, '
        'корисного чи шкідливого, ви маєте витратити стільки очок мани, '
        'скільки становить базова вартість заклинання (без знижок від '
        'талантів чи магічних трюків). Якщо ви це робите, заклинання на вас '
        'не діє. Якщо заклинання діє на кілька цілей, на вас воно не діє, '
        'а на інших - так. Якщо вам бракує ОМ, магічний щит зникає, і '
        'заклинання діє на вас як зазвичай.',
    'spell_specialization.shapeshifter': 'Перевертень',
    'spell_specialization.keeper': 'Хранитель',
    'spell_specialization.necromancer': 'Некромант',
    'spell.fade_shield.name': 'Щит Тіні',
    'spell.fade_shield.description':
        'Частково ступивши в Тінь, ви посилюєте свій захист. На один раунд '
        'ваша сила заклинань зростає на +2, а ваш Захист стає рівним вашій '
        'силі заклинань. Накладаючи заклинання, ви можете продовжити дію, '
        'витративши 2 ОМ за кожен додатковий раунд.',
    'spell.anti_magic_burst.name': 'Антимагічний вибух',
    'spell.anti_magic_burst.description':
        'Ви намагаєтеся зняти всі заклинання, і шкідливі, і корисні, у '
        'радіусі 20 метрів. Пройдіть перевірку МАГІЇ (ДУХ) і порівняйте '
        'результат із силою кожного заклинання в зоні. У разі успіху ви '
        'знімаєте це заклинання. Майстер гри може вирішити, що Антимагічний '
        'вибух діє й на магічні ефекти, які не походять від заклинань. Тоді '
        'ефекту призначають силу заклинання, що відображає його опір.',
    'spell.mind_blast.name': 'Ментальний вибух',
    'spell.mind_blast.description':
        'Ви створюєте вибух сили з радіусом 2 метри з центром у будь-якій '
        'видимій вам точці в межах 50 метрів. Істоти в зоні падають з ніг і '
        'не можуть виконати основну дію в наступний хід. Цілі, що пройшли '
        'перевірку СИЛИ (МІЦЬ) проти вашої сили заклинань, лише падають з '
        'ніг. В обох випадках усі приготовані дії втрачаються.',
    'spell.telekinetic_burst.name': 'Телекінетичний вибух',
    'spell.telekinetic_burst.description':
        'Ви створюєте вибух сили з радіусом 4 метри з центром у будь-якій '
        'видимій вам точці в межах 20 метрів. Істоти в зоні проходять '
        'перевірку СИЛИ (МІЦЬ) проти вашої сили заклинань. У разі провалу їх '
        'відкидає до найближчого краю вибуху й збиває з ніг. Істоти можуть '
        'отримати шкоду, якщо вдаряться об перешкоду або впадуть у яму чи на '
        'небезпечну поверхню. Наприклад, вибух, що кидає ворогів на стіну, '
        "завдає 1d6 шкоди, якщо стіна дерев'яна, або 2d6, якщо кам'яна. "
        'Майстер гри вирішує, чи є шкода і яка. Цілі, що пройшли перевірку, '
        'не зрушують з місця, але все одно падають з ніг.',
    'spell.spring.name': 'Джерело',
    'spell.spring.description':
        'Накресливши гліфи на природній землі чи камені й ударивши по них '
        "рукою чи посохом, ви змушуєте забити джерело. Щохвилини воно дає "
        'стільки літрів води, скільки становить ваша Магія, помножена на '
        'чотири. Вода свіжа, чиста, питна й звичайна - вона розливається й '
        'випаровується природним чином. Якщо джерело з\'являється в ямі, '
        'воно наповнює її й стає водоймою. Джерело діє кількість годин, що '
        'дорівнює вашій Магії, але ви можете зупинити його будь-коли.',
    'spell.spellbloom.name': 'Магічне джерело',
    'spell.spellbloom.description':
        'Ви створюєте джерело магічної енергії з радіусом 4 метри з центром '
        'у будь-якій видимій вам точці в межах 50 метрів, що діє кількість '
        'раундів, рівну вашій Магії. Кожен маг, союзник чи ворог, що на '
        'початку свого ходу перебуває в магічному джерелі, відновлює 1d6 ОМ. '
        'Вільною дією у свій хід ви можете розвіяти заклинання й отримати '
        'стільки очок трюків, скільки раундів йому лишалося. Ці очки треба '
        'витратити на магічні трюки в тому ж раунді. Невитрачені очки '
        'згоряють наприкінці вашого ходу.',
    'spell.spell_might.name': 'Сила чар',
    'spell.spell_might.description':
        'Ви спрямовуєте запаси магічної енергії й до кінця сутички '
        'отримуєте +2 до сили заклинань і +2 очки трюків щоразу, коли '
        'отримуєте очки трюків. Поки діє це заклинання, кожне ваше '
        'заклинання коштує на 2 ОМ більше. Ви можете скасувати це заклинання '
        'вільною дією на початку свого ходу.',
    'spell.large_animal_form.name': 'Подоба великої тварини',
    'spell.large_animal_form.description':
        'Як Подоба малої тварини, але ви перетворюєтеся на велику тварину, '
        'як-от бойового пса мабарі, чорного ведмедя чи бронто. Продовження '
        'Подоби великої тварини коштує 3 ОМ за кожен додатковий раунд.',
    'spell.small_animal_form.name': 'Подоба малої тварини',
    'spell.small_animal_form.description':
        'Ви перетворюєтеся на малу тварину, як-от сокола чи гігантського '
        'щура. Ви зберігаєте свою Хитрість, Магію й Силу волі, але решта '
        'ваших характеристик стає як у тварини. Заклинання діє один раунд, '
        'але ви можете продовжити його, витрачаючи 1 ОМ за кожен додатковий '
        'раунд вільною дією на початку кожного ходу.',
    'spell.vicious_beast_form.name': 'Подоба лютого звіра',
    'spell.vicious_beast_form.description':
        'Як Подоба малої тварини, але ви перетворюєтеся на лютого звіра, '
        'як-от гігантського павука чи дракончика (але не на високого дракона '
        'чи вартерала). Крім того, заклинання діє кількість хвилин (а не '
        'раундів), що дорівнює вашій Магії, а продовження коштує 10 ОМ за '
        'кожну додаткову хвилину.',
    'spell.pit.name': 'Яма',
    'spell.pit.description':
        'Ви створюєте в землі чи камені в межах 30 метрів яму до 4 метрів '
        'завширшки, завдовжки й завглибшки. Цілі, що стоять на ураженій ділянці, мають '
        'пройти перевірку СПРИТНОСТІ (АКРОБАТИКА) проти вашої сили '
        'заклинань, інакше падають у яму. Щоб вибратися з ями, потрібна '
        'другорядна дія.',
    'spell.weakness.name': 'Слабкість',
    'spell.weakness.description':
        'Ваша магія висмоктує енергію видимого ворога в межах 20 метрів, '
        'роблячи його слабшим і повільнішим. Ціль отримує штраф -1 до Сили '
        'та Спритності й штраф -5 до Швидкості на кількість раундів, що '
        'дорівнює значенню кубика дракона вашого кидка накладання. Якщо ціль '
        'пройде перевірку МАГІЇ (ДУХ) проти вашої сили заклинань, вона '
        'отримує лише штраф до Швидкості.',
    'spell.wrath_of_the_elvhen.name': 'Гнів ельфів',
    'spell.wrath_of_the_elvhen.description':
        'Земля, рослини, дерево й камінь нападають на ваших ворогів. Поки '
        'діє це заклинання, кожен ворог, що починає свій хід у межах 4 '
        'метрів від вас, має пройти перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти '
        'вашої сили заклинань, інакше отримує проникну шкоду, що дорівнює '
        'половині вашої Магії. Щоб підтримувати заклинання, щораунду '
        'витрачайте 2 ОМ вільною дією на початку свого ходу.',
    'spell.winters_grasp.name': 'Хватка зими',
    'spell.winters_grasp.description':
        'Ви огортаєте видиму ціль у межах 20 метрів хмарою холоду й завдаєте '
        '1d6 проникної шкоди. На початку кожного свого ходу ціль проходить '
        'перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили заклинань. У разі '
        'провалу вона отримує ще 1d6 проникної шкоди й накопичувальний штраф '
        '-2 до Швидкості. У разі успіху заклинання припиняється. Заклинання '
        'діє не більше раундів, ніж ваша Магія. Ті, кого вбила Хватка зими, '
        'замерзають.',
    'spell.glyph_of_neutralization.name': 'Гліф нейтралізації',
    'spell.glyph_of_neutralization.description':
        'Цей гліф, жах магів, висмоктує ману з цілі й не дає їй накладати '
        'заклинання. Ви малюєте його на землі в межах 2 метрів від себе. '
        'Перший ворог, що наблизиться до гліфа на 2 метри, '
        'активує його. Тоді кожен у межах 10 метрів втрачає 3d6 + Магія ОМ і '
        'має пройти перевірку МАГІЇ (ТВОРЕННЯ) проти вашої сили заклинань. У '
        'разі провалу він на 1d3 раунди втрачає здатність накладати '
        'заклинання. Ви можете підтримувати стільки гліфів нейтралізації, '
        'скільки становить ваша Магія. Кожен гліф спрацьовує лише раз.',
    'spell.glyph_of_preservation.name': 'Гліф збереження',
    'spell.glyph_of_preservation.description':
        'Ви малюєте ледь помітний гліф на цілі з мертвого органічного '
        'матеріалу. Заклинання зупиняє гниття матеріалу й зберігає його '
        'свіжим протягом місяця. Поки гліф діє, його можна оновити, '
        'продовживши дію ще на місяць. Коли гліф вичерпується, гниття '
        'продовжується з того місця, де зупинилося. Цим заклинанням '
        'зберігають їжу й тіла або захищають цінні речі з дерева, паперу чи '
        'шкіри.',
    'spell.glyph_of_paralysis.name': 'Гліф паралічу',
    'spell.glyph_of_paralysis.description':
        'Ви малюєте на землі невидимий гліф у межах 2 метрів від себе. '
        'Перший ворог, що наблизиться до '
        'гліфа на 2 метри, активує його. Тоді ціль має пройти перевірку '
        'СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили заклинань, інакше її '
        'паралізує на 1d3 раунди. Паралізований персонаж не може діяти й '
        'має Захист 7. Ви можете підтримувати стільки гліфів паралічу, '
        'скільки становить ваша Магія. Кожен гліф спрацьовує лише раз.',
    'spell.glyph_of_repulsion.name': 'Гліф відштовхування',
    'spell.glyph_of_repulsion.description':
        'Ви швидко креслите на землі перед собою арканний символ і щосили '
        'б\'єте по ньому, здіймаючи хвилю сили, що відкидає ворогів у межах '
        '10 метрів. Цих ворогів відштовхує на 10 метрів, і вони мають пройти '
        'перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) або СПРИТНОСТІ (АКРОБАТИКА) проти '
        'вашої сили заклинань, інакше падають на землю.',
    'spell.glyph_of_sealing.name': 'Гліф запечатування',
    'spell.glyph_of_sealing.description':
        "Ви торкаєтеся будь-якого предмета, що зачиняється, від скрині до "
        "брами, і малюєте ледь помітний гліф, що з'єднує дві його поверхні. "
        'Щойно гліф запечатування готовий, предмет лишається зачиненим, і '
        'відчинити його можете лише ви або той, кого ви назвали під час '
        'накладання. Для всіх інших єдиний спосіб зламати печатку - зламати '
        'сам предмет, наприклад розбити глек чи вибити двері. Гліф діє, доки '
        'предмет не відчинять. Після цього його треба накласти знову, щоб '
        'запечатати предмет ще раз.',
    'spell.glyph_of_warding.name': 'Гліф пильності',
    'spell.glyph_of_warding.description':
        'Ви креслите на землі гліф у межах 2 метрів від себе. Союзники в '
        'межах 3 метрів від гліфа '
        'пильності отримують +2 до перевірок Сили волі й до Захисту від атак '
        'на відстані, поки лишаються в зоні гліфа. Гліф діє до кінця '
        'сутички. Ви можете підтримувати стільки гліфів пильності, скільки '
        'становить ваша Магія (хоча ефекти кількох гліфів не складаються на '
        'одній цілі).',
    'spell.grease.name': 'Мастило',
    'spell.grease.description':
        'Ви створюєте калюжу слизького мастила діаметром до 10 метрів у '
        'будь-якому місці в межах 30 метрів від вас. Кожен, хто перебуває в '
        'зоні під час накладання, заходить у неї чи рухається в ній, має '
        'пройти перевірку СПРИТНОСТІ (АКРОБАТИКА) проти вашої сили '
        'заклинань, інакше падає на землю. Мастило горюче: від вогню воно '
        'спалахує й завдає 1d6 проникної шкоди всім у зоні. Цей вогонь горить '
        'кількість раундів, що дорівнює вашій Магії (спалюючи мастило). '
        'Персонажі в зоні отримують 1d6 проникної шкоди у свій хід щораунду, '
        'доки не вийдуть. Непідпалене мастило лишається назавжди і зникає '
        'лише від дощу або якщо його змити.',
    'spell.horror.name': 'Жах',
    'spell.horror.description':
        'Ви накриваєте видиму ціль у межах 20 метрів хвилею неймовірного '
        'жаху. Ціль проходить перевірку СИЛИ ВОЛІ (САМОДИСЦИПЛІНА або '
        'ВІДВАГА) проти вашої сили заклинань. У разі провалу вона може лише '
        'зіщулитися від страху. Ціль, що провалила перевірку, може повторити '
        'її на початку кожного свого ходу.',
    'spell.inferno.name': 'Пекло',
    'spell.inferno.description':
        'Закликаючи чисті стихії творення, ви запалюєте стовп повітря з '
        'радіусом 6 метрів і заввишки 12 метрів у будь-якому місці в межах '
        '50 метрів. Кожен союзник чи ворог, що заходить у пекло або починає '
        'в ньому свій хід, отримує 3d6 + Магія шкоди. Цілі, що пройшли '
        'перевірку СПРИТНОСТІ (АКРОБАТИКА) проти вашої сили заклинань, '
        'отримують лише 2d6 шкоди, але падають. Крім того, кожна ціль, що '
        'виходить зі стовпа вогню, продовжує горіти й отримує 1d6 шкоди на '
        'початку свого ходу, доки не пройде перевірку СПРИТНОСТІ '
        '(АКРОБАТИКА) проти вашої сили заклинань, щоб збити полум\'я. Стовп '
        'діє один раунд, але ви можете продовжити його на другий раунд, '
        'витративши 10 ОМ вільною дією на початку наступного ходу.',
    'spell.levitate.name': 'Левітація',
    'spell.levitate.description':
        'Ви телекінетичною силою рухаєте неживий предмет. Накладаючи '
        'Левітацію, розподіліть свою Магію як завгодно між Спритністю й '
        'Силою, які матиме предмет, поки ви ним керуєте (жодне значення не '
        'може бути меншим за 0). Заклинання діє один раунд. Ви можете '
        'витратити 1 ОМ на початку свого ходу, щоб утримати його ще на '
        'раунд. Після накладання рух предмета - це другорядна дія, якщо '
        'тільки ви не робите щось на кшталт атаки левітованою зброєю (це основна дія). '
        'Кидки атаки базуються на Силі чи Спритності, призначеній під час '
        'накладання (залежно від виду зброї чи предмета), але замість фокусу '
        'зброї ви використовуєте фокус Дух. Більшість предметів завдає шкоди '
        'як імпровізована зброя. Зброя завдає звичайної шкоди, якщо ви '
        'володієте її групою зброї, інакше - як імпровізована. Ви маєте '
        'бачити предмет, щоб керувати ним; заклинання припиняється, якщо він '
        'зникає з поля зору. Швидкість левітованого предмета дорівнює вашій '
        'Магії x 3. Якщо ви намагаєтеся вирвати предмет із чиїхось рук, '
        'власник може опиратися протилежною перевіркою СИЛИ (МІЦЬ) проти '
        'МАГІЇ (ДУХ). Якщо він переможе, заклинання припиняється.',
    'spell.spell_wisp.name': 'Магічний вогник',
    'spell.spell_wisp.description':
        'Ви закликаєте маленьку безтілесну сферу, яка годину ширяє поруч із '
        'вами й посилює ваші заклинання. Поки вогник допомагає вам, ви '
        'отримуєте +1 до сили заклинань. Вогник нематеріальний, його не '
        'можна атакувати чи торкнутися.',
    'spell.death_magic.name': 'Магія смерті',
    'spell.death_magic.description':
        'Ви використовуєте залишки життєвої сили вмирущих істот, щоб '
        'відновити власну. Кожна жива істота, що помирає в межах 6 метрів '
        "від вас, відновлює вам Здоров'я, що дорівнює її Статурі (щонайменше "
        "1). Ви не можете перевищити максимальне Здоров'я. Заклинання діє "
        'кількість раундів, що дорівнює вашій Магії. Це заклинання й Сифон '
        'смерті взаємовиключні й не можуть діяти одночасно (накладання '
        'одного скасовує інше).',
    'spell.affliction_hex.name': 'Прокляття страждання',
    'spell.affliction_hex.description':
        'Ви проклинаєте видиму ціль у межах 30 метрів і всіх інших ворогів у '
        'межах 10 метрів від неї. До кінця сутички уражені Прокляттям '
        'страждання отримують штраф -2 до всіх перевірок проти сили '
        'заклинань. Основна ціль, що пройшла перевірку МАГІЇ (ЕНТРОПІЯ) '
        'проти вашої сили заклинань, отримує лише штраф -1 і скасовує ефекти '
        'для вторинних цілей. Вторинні цілі теж можуть проходити перевірки '
        'МАГІЇ (ЕНТРОПІЯ), але їхній успіх чи провал стосується лише їх '
        'самих.',
    'spell.misdirection_hex.name': 'Прокляття омани',
    'spell.misdirection_hex.description':
        'Ворога в межах 30 метрів спіткає страшне невезіння, що робить його '
        'атаки марними. Жертва отримує штраф -2 до кидків атаки й не може '
        'отримувати очки трюків. Щоб скасувати заклинання, ціль може '
        'вільною дією в кожен свій хід проходити перевірку МАГІЇ (ЕНТРОПІЯ) '
        'або СИЛИ ВОЛІ (ВІДВАГА) проти вашої сили заклинань. Інакше '
        'заклинання припиняється через кількість раундів, що дорівнює вашій '
        'Магії.',
    'spell.curse_of_mortality.name': 'Прокляття смертності',
    'spell.curse_of_mortality.description':
        'Це заклинання наближає одного ворога в межах 30 метрів до '
        'неминучої смерті. Під час накладання ціль отримує 2d6 + Магія проникної шкоди, а на початку '
        'кожного свого ходу - ще 1d6 + Магія проникної шкоди. Крім того, '
        "вона ніяк не може відновлювати Здоров'я. Прокляття діє кількість "
        'раундів, що дорівнює вашій Магії. Якщо під час накладання ціль '
        'пройде перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили заклинань, '
        "вона може відновлювати Здоров'я як зазвичай.",
    'spell.death_hex.name': 'Прокляття смерті',
    'spell.death_hex.description':
        'Ви проклинаєте ворога в межах 30 метрів, щоб він відчував усю силу '
        'кожного удару. Усі атаки проти цілі отримують +3, '
        'завдають +3 шкоди й у разі влучання автоматично дають +2 очки '
        'трюків, навіть якщо дубль не випав. Щоб скасувати заклинання, ціль '
        'може щоходу вільною дією проходити перевірку МАГІЇ (ЕНТРОПІЯ) або '
        'СИЛИ ВОЛІ (МОРАЛЬНИЙ ДУХ) проти вашої сили заклинань. Інакше '
        'заклинання припиняється через кількість раундів, що дорівнює вашій '
        'Магії.',
    'spell.vulnerability_hex.name': 'Прокляття вразливості',
    'spell.vulnerability_hex.description':
        'Ви проклинаєте видиму ціль у межах 20 метрів, роблячи її вразливішою '
        'до атак і заклинань. До кінця сутички вона отримує штраф -1 до '
        'Захисту й штраф -2 до перевірок здібностей проти сили заклинань. '
        'Ціль, що пройшла перевірку МАГІЇ (ЕНТРОПІЯ) проти вашої сили '
        'заклинань, отримує лише штраф до Захисту. На персонажі може бути '
        'лише одне Прокляття вразливості водночас.',
    'spell.spirit_mark.name': 'Мітка духу',
    'spell.spirit_mark.description':
        'Ви позначаєте ворога в межах 30 метрів, щоб на нього нападали '
        'духи. До кінця сутички він щоходу отримує 1d6 + Сила волі проникної '
        'шкоди. Щоб опиратися заклинанню, ціль може пройти перевірку МАГІЇ '
        '(ЕНТРОПІЯ) або СИЛИ ВОЛІ (МОРАЛЬНИЙ ДУХ) проти вашої сили '
        'заклинань. Інакше заклинання діє кількість раундів, що дорівнює '
        'вашій Магії. Якщо ціль помирає з міткою, її дух повстає й б\'ється '
        'за заклинача кількість ходів, що дорівнює Силі волі мага. Дух має '
        'характеристики померлого, але не зважає на ефекти місцевості, і '
        'поранити його можуть лише заклинання й зачарована зброя.',
    'spell.lasting_mark.name': 'Тривка мітка',
    'spell.lasting_mark.description':
        'Як Мітка духу, але позначає ворога в межах 40 метрів, і ціль щоходу '
        'отримує 2d6 + Сила волі проникної шкоди. Крім того, якщо ціль '
        'помирає з тривкою міткою, дух значно сильніший і б\'ється за '
        'заклинача значно довше. Дух отримує +2 до атаки й шкоди та '
        "б'ється за заклинача кількість раундів, що дорівнює подвоєній Силі "
        'волі мага, перш ніж зникнути.',
    'spell_specialization.force_mage': 'Маг сили',
    'spell.memory.name': "Пам'ять",
    'spell.memory.description':
        "Ви торкаєтеся цілі й змушуєте її забути або згадати певний спогад. "
        'Ви можете стерти спогад про подію, що сталася не раніше, ніж '
        'стільки годин тому, скільки становить ваша Магія, але можете '
        'повернути спогад із будь-якого часу, якщо ціль справді була '
        'свідком цієї події. Щоб не втратити спогад, ціль може пройти '
        'перевірку СИЛИ ВОЛІ (САМОДИСЦИПЛІНА) проти вашої сили заклинань. '
        'Майстер гри вирішує, наскільки великий спогад зачеплено. Зазвичай '
        'це один випадок чи переживання, що тривало не довше, ніж ваша '
        'Магія в годинах.',
    'spell.miasma.name': 'Міазми',
    'spell.miasma.description':
        'Хвороблива зелена імла здіймається від ваших ніг і розходиться на '
        '10 метрів довкола вас. Усі вороги, що заходять у міазми або '
        'починають у них свій хід, мають пройти перевірку СТАТУРИ '
        '(ВИТРИВАЛІСТЬ) проти вашої сили заклинань, інакше отримують штраф '
        '-2 до атак і Захисту до початку свого наступного ходу, навіть '
        'якщо вийшли з міазмів. Заклинання діє один раунд, але ви можете '
        'продовжити його, витрачаючи 2 ОМ вільною дією на початку наступних '
        'ходів.',
    'spell.weather_weaving.name': 'Плетіння погоди',
    'spell.weather_weaving.description':
        'Ви керуєте погодою на ділянці з радіусом, що дорівнює вашій Магії в '
        'кілометрах. Ви можете підняти чи знизити температуру приблизно на '
        '10 градусів, викликати дощ чи сніг (або зупинити їх), затягти небо '
        'хмарами чи розчистити його, але не можете створити погоду, '
        'неможливу для цієї місцевості чи пори року (наприклад, сніг серед '
        'літа чи дощ у пустелі). Погода складається протягом восьми годин '
        'після накладання. Кілька накладань (і витрат мани) протягом кількох '
        'днів можуть продовжити дію й дати різкіші зміни.',
    'spell.shape_earth.name': 'Формувати землю',
    'spell.shape_earth.description':
        "Ви можете формувати й рухати масу піску, землі чи навіть каменю в "
        'межах 6 метрів. Заклинання дає змогу рухати земляні матеріали з '
        'ефективною Силою, що дорівнює подвоєній вашій Магії. Матеріали не '
        'левітують - їх штовхають чи тягнуть по землі. Майстер гри визначає '
        'швидкість руху залежно від маси й ефективної Сили. Ви також можете '
        'ліпити предмети, наче глину. Майстер гри може вимагати перевірку '
        'МАГІЇ (ТВОРЕННЯ), якщо ви хочете конкретного й точного результату. '
        'Щоб підтримувати заклинання, ви маєте витрачати 1 ОМ на початку '
        'кожного свого ходу. Щойно ви перестаєте його підтримувати, '
        'матеріали лишаються на місці й підкоряються звичайним природним '
        "силам (як-от тяжінню). Сформований камінь зберігає нову форму, "
        'доки витримує власну вагу.',
    'spell.wind_weaving.name': 'Плетіння вітрів',
    'spell.wind_weaving.description':
        'Ви змушуєте вітер дмути в будь-якому напрямку поривом, достатнім, '
        'щоб загасити свічки й інші малі вогники або розкидати легкі речі, '
        'як-от листя чи папір. Ви можете спрямовувати вітер до години, хоча '
        'зміна напрямку чи сили потребує основної дії. Серед іншого, '
        'Плетіння вітрів використовують, щоб рухати кораблі, не залежачи '
        'від мінливої погоди, і щоб вгамовувати небезпечні вітри.',
    'spell.blizzard.name': 'Хуртовина',
    'spell.blizzard.description':
        'Заклинання здіймає хуртовину з радіусом 5 метрів із центром у '
        'будь-якому місці в межах 50 метрів. Кожен у зоні завивання вітру '
        'отримує 2d6 + Магія проникної шкоди й має пройти перевірку '
        'СПРИТНОСТІ (АКРОБАТИКА) проти вашої сили заклинань, інакше '
        'посковзується й падає на намерзлий лід. Цілі, що починають хід у '
        'хуртовині, отримують ще 1d6 проникної шкоди й мають одразу пройти '
        'перевірку, щоб не впасти. Атаки всередині хуртовини отримують '
        'штраф -2 (ближній бій) або -5 (на відстані). Заклинання діє один '
        'раунд, але ви можете продовжити його, витрачаючи 10 ОМ вільною '
        'дією на початку наступних ходів.',
    'spell.death_cloud.name': 'Хмара смерті',
    'spell.death_cloud.description':
        'Ви випускаєте хмару ентропійної енергії з радіусом 5 метрів із '
        'центром у будь-якому місці в межах 50 метрів. Кожен союзник чи '
        'ворог, що заходить у хмару або починає в ній хід, отримує 3d6 + '
        'Магія проникної шкоди. Цілі, що пройшли перевірку СТАТУРИ '
        '(ВИТРИВАЛІСТЬ) проти вашої сили заклинань, отримують лише 2d6 '
        'проникної шкоди. Заклинання діє один раунд, але ви можете '
        'продовжити його, витрачаючи 10 ОМ за кожен додатковий раунд '
        'вільною дією на початку кожного ходу.',
    'spell.entropic_cloud.name': 'Ентропійна хмара',
    'spell.entropic_cloud.description':
        'Ви розгортаєте хмару ентропійної енергії на 20 метрів довкола '
        'себе й керуєте хаосом битви. Хмара лишається там, де її створено, і '
        'не рухається з вами. Поки ви та ваші союзники в хмарі, ви отримуєте '
        '+2 до всіх атак і +1 очко трюків на кожному кидку, що дає очки '
        'трюків. Вороги в хмарі отримують штраф -2 до всіх атак і -1 очко '
        'трюків на кожному кидку, що дає очки трюків, якщо не пройдуть '
        'перевірку МАГІЇ (ЕНТРОПІЯ) проти вашої сили заклинань. Перевірку '
        'вони роблять, коли ви створюєте хмару, і щоразу, коли входять у '
        'неї. Заклинання діє до кінця сутички.',
    'spell.heroic_offense.name': 'Героїчний наступ',
    'spell.heroic_offense.description':
        'Ваш дотик сповнює союзника магічною міццю. Ціль отримує +1 до Сили '
        'до кінця сутички.',
    'spell.paralyze.name': 'Параліч',
    'spell.paralyze.description':
        'Нитки ентропійної енергії обплітають супротивника в межах 30 '
        'метрів. Ціль проходить перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти '
        'вашої сили заклинань. У разі провалу її паралізує - Швидкість '
        'падає до 0, вона втрачає бонус Спритності до Захисту й не може '
        'діяти (але її не можна добити ударом милосердя, якщо вона не '
        'непритомна й не вмирає). У разі успіху її Швидкість зменшується на '
        '25% (з округленням угору). Обидва ефекти діють до кінця сутички. '
        'Паралізована ціль може повторювати перевірку на початку свого ходу '
        'щораунду. Успіх знімає параліч, але Швидкість лишається зменшеною '
        'на 25%.',
    'spell.mass_paralysis.name': 'Масовий параліч',
    'spell.mass_paralysis.description':
        'Нитки ентропійної енергії обплітають усіх ворогів у межах 30 '
        'метрів. Кожна ціль проходить перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти '
        'вашої сили заклинань. У разі провалу її майже паралізує - Швидкість '
        'падає до 2, вона втрачає бонус Спритності до Захисту й не може '
        'діяти (але її не можна добити ударом милосердя, якщо вона не '
        'непритомна й не вмирає). У разі успіху вона більше не додає '
        'Спритність до Швидкості. Паралізована ціль може повторювати '
        'перевірку на початку свого ходу щораунду. Заклинання діє кількість '
        'раундів, що дорівнює вашій Магії.',
    'spell.stone_step.name': "Кам'яний крок",
    'spell.stone_step.description':
        "Ви занурюєтеся в землю чи камінь під ногами й виринаєте будь-де в "
        'межах 24 метрів, без попередження з\'являючись знизу. Це не '
        'телепортація: ви подорожуєте під землею. Між початковою й кінцевою '
        "точками земля чи камінь не мають перериватися (наприклад, ви не "
        'перейдете так з одного глиняного даху на інший), але зазвичай '
        "будівельний розчин годиться не гірше за камінь.",
    'spell.waking_nightmare.name': 'Кошмар наяву',
    'spell.waking_nightmare.description':
        'Ви ув\'язнюєте ворога в межах 20 метрів у кошмарі наяву. Ціль '
        'проходить перевірку СИЛИ ВОЛІ (САМОДИСЦИПЛІНА) проти вашої сили '
        'заклинань. У разі провалу вона впадає в транс і щосили атакує своїх '
        'ворогів, але може повторювати перевірку кожного наступного ходу, '
        'доки не прокинеться. Спляча ціль отримує штраф -3 до першої '
        'перевірки.',
    'spell.petrify.name': "Скам'яніння",
    'spell.petrify.description':
        'Ціль у межах 30 метрів проходить перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) '
        "проти вашої сили заклинань. У разі провалу вона кам'яніє. "
        "Скам'янілий персонаж має Захист 7, але отримує +5 до Обладунку, і "
        'його не можна добити ударом милосердя. Єдине, що він може робити, - '
        'повторювати перевірку, доки не пройде її й не скине чари.',
    'spell.ensnare.name': 'Обплутування',
    'spell.ensnare.description':
        'Ви випускаєте пагони чистої магії природи, що підтягують ворогів до '
        'вас. Ви можете обрати ціллю стільки ворогів у межах 8 метрів, '
        'скільки становить ваша Магія. Кожна ціль має пройти перевірку СИЛИ '
        '(МІЦЬ) проти вашої сили заклинань, інакше її підтягне впритул до '
        'вас (або так близько, як дозволяють місцевість і перешкоди). Цілі, '
        'що провалили кидок і мають 1, 2 чи 3 на кубику дракона, ще й '
        'отримують проникну шкоду, що дорівнює половині вашої Магії, бо '
        'пагони шмагають і стискають їх.',
    'spell.crushing_prison.name': "Нищівна в'язниця",
    'spell.crushing_prison.description':
        "Ви замикаєте ворога в межах 20 метрів у в'язниці сили, що "
        'стискається. Заклинання завдає 1d6 + Магія шкоди, і ціль має '
        'пройти перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили заклинань, '
        'інакше її знерухомлює. Знерухомлені цілі не можуть рухатися, але '
        "можуть атакувати й накладати заклинання крізь в'язницю сили. Вони "
        'також отримують ще 2d6 + Магія шкоди на початку наступного ходу й '
        'лишаються знерухомленими, доки не пройдуть перевірку СТАТУРИ '
        "(ВИТРИВАЛІСТЬ) або СИЛИ (МІЦЬ) проти вашої сили заклинань, щоб "
        "вирватися. Цілі, що провалили третю перевірку, отримують ще 3d6 + "
        'Магія шкоди на початку наступного ходу й лишаються знерухомленими, '
        'доки не вирвуться, але надалі шкоди не отримують.',
    'spell.anti_magic_ward.name': 'Антимагічний захист',
    'spell.anti_magic_ward.description':
        'Ви захищаєте себе чи союзника в межах 10 метрів від шкідливої магії до кінця сутички, даючи '
        '+5 до всіх перевірок, щоб опиратися силі заклинань.',
    'spell.life_ward.name': 'Охорона життя',
    'spell.life_ward.description':
        'Ви створюєте захисну ауру навколо союзника в межах 10 метрів. Коли '
        "Здоров'я цілі вперше опускається нижче 10, вона відновлює 2d6 "
        "Здоров'я. Охорона життя розвіюється, щойно спрацює (або наприкінці "
        'сутички).',
    'spell.stonefist.name': "Кам'яний кулак",
    'spell.stonefist.description':
        "Ви жбурляєте магічний камінь у видимого ворога в межах 20 метрів. "
        'Камінь завдає 1d6 + Магія проникної шкоди й збиває ціль з ніг. '
        'Якщо ціль пройде перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили '
        'заклинань, вона отримує лише 1d6 проникної шкоди й не падає.',
    'spell.fist_of_the_maker.name': 'Кулак Творця',
    'spell.fist_of_the_maker.description':
        'Ви магічною силою збиваєте ворогів на землю. Ви створюєте вибух із '
        'радіусом 4 метри з центром у будь-якій видимій точці в межах 24 '
        'метрів. Цілі, зачеплені вибухом, отримують 1d6 проникної шкоди й '
        'падають з ніг. Цілі, що пройшли перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) '
        'проти вашої сили заклинань, лише падають з ніг.',
    'spell.mana_cleanse.name': 'Очищення мани',
    'spell.mana_cleanse.description':
        'Ви використовуєте свою ману, щоб блокувати ману інших магів. До '
        'кінця сутички, якщо хтось у межах 16 метрів від вас витрачає очки '
        'мани, щоб накласти чи продовжити заклинання, ви можете витратити '
        'власні очки мани, щоб скасувати заклинання, '
        'одне до одного. Наприклад, якщо маг витрачає 4 ОМ на заклинання в '
        'межах 16 метрів від вас, ви можете витратити 4 ОМ, щоб скасувати '
        'його. Це заклинання не показує, що саме намагається накласти інший '
        'маг, лише скільки ОМ він витрачає.',
    'spell.pull_of_the_abyss.name': 'Тяжіння безодні',
    'spell.pull_of_the_abyss.description':
        'Ви телекінетичною силою зганяєте ворогів докупи й уповільнюєте їх. '
        'Ви створюєте зону сили з радіусом 6 метрів із центром у будь-якому '
        'місці в межах 30 метрів. Ті, хто опинився в зоні, мають пройти '
        'перевірку СИЛИ (МІЦЬ) проти вашої сили заклинань, інакше їх '
        'підтягне до центру зони (або так близько, як дозволяють місцевість '
        'і перешкоди). Уражені вороги не можуть бігти й на один раунд '
        'отримують штраф -6 до Швидкості та -2 до кидків атаки й накладання '
        'заклинань. Вороги, що пройшли перевірку, отримують лише штраф -1 '
        'до кидків атаки й накладання заклинань.',
    'spell.arcane_bolt.name': 'Арканний снаряд',
    'spell.arcane_bolt.description':
        'Промінь магічної енергії зривається з вашої руки чи посоха й '
        'влучає у видиму ціль у межах 30 метрів, завдаючи 2d6 шкоди плюс '
        'значення кубика дракона вашого кидка накладання. Якщо ціль пройде '
        'перевірку СПРИТНОСТІ (АКРОБАТИКА) проти вашої сили заклинань, вона '
        'отримує лише 1d6 шкоди.',
    'spell.flame_blast.name': 'Вогняний шквал',
    'spell.flame_blast.description':
        "Полум'я виривається з ваших рук і обпікає всіх істот на ділянці "
        '2 метри завширшки й 8 метрів завдовжки. Істоти отримують 2d6+1 '
        'шкоди або лише 1d6+1, якщо пройдуть перевірку СПРИТНОСТІ '
        '(АКРОБАТИКА) проти вашої сили заклинань.',
    'spell.animate_dead.name': 'Підняти мертвих',
    'spell.animate_dead.description':
        'Хвиля духовної енергії входить у труп, якого ви торкаєтеся, і '
        'повертає його до життя під вашою владою. Труп лишається оживленим '
        'кількість хвилин, що дорівнює вашій Магії, або доки ви не звільните '
        'його від чарів. Для оживленого мерця використовуйте характеристики '
        'скелетів із книги правил. За особливих обставин Майстер гри може '
        'придумати унікальні характеристики, що відображають, ким тіло було '
        'за життя.',
    'spell.regeneration.name': 'Регенерація',
    'spell.regeneration.description':
        'Тяжкі рани затягуються, а зламані кістки зростаються: ви '
        'прискорюєте природне загоєння цілі, якої торкаєтеся, або своє, й за '
        'годину робите те, що '
        "зазвичай забрало б тижні. Ціль відновлює 3d6 + Магія Здоров'я й "
        'виліковується від будь-яких тяжких травм, як-от переламів чи '
        'ушкоджених органів. Хоч яка потужна ця магія, вона не відрощує '
        'відтяті частини тіла. Вона також не лікує хвороб і отрут, хоча може '
        'полегшити деякі симптоми.',
    'spell.rejuvenate.name': 'Оновлення',
    'spell.rejuvenate.description':
        'Ви спрямовуєте відновлювальну енергію в союзника в межах 10 '
        "метрів. Ціль одразу відновлює 1d6 Здоров'я і ще 1d6 Здоров'я на "
        'початку свого ходу щораунду протягом кількості раундів, що '
        'дорівнює вашій Магії.',
    'spell.mass_rejuvenation.name': 'Масове оновлення',
    'spell.mass_rejuvenation.description':
        'Як Оновлення, але може діяти на кількох союзників. Кожна ціль після '
        'першої коштує ще 5 ОМ.',
    'spell.lightning.name': 'Блискавка',
    'spell.lightning.description':
        'Електричний розряд зривається з вашої простягнутої руки чи посоха й '
        'влучає в ціль у межах 30 метрів. Розряд завдає 2d6 + Магія '
        'проникної шкоди. Якщо ціль пройде перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) '
        'проти вашої сили заклинань, вона отримує 1d6 + Магія проникної '
        'шкоди.',
    'spell.invigorate.name': 'Підбадьорення',
    'spell.invigorate.description':
        'Ви випромінюєте хвилі мани, що надихають союзників. Союзники в '
        'межах 10 метрів від вас отримують +1 очко трюків щоразу, коли '
        'отримують очки трюків. Заклинання діє один раунд, але ви можете '
        'продовжити його, витрачаючи 1 ОМ за кожен додатковий раунд вільною '
        'дією на початку кожного ходу.',
    'spell.revival.name': 'Повернення до життя',
    'spell.revival.description':
        'Ваш дотик допомагає підвестися полеглим союзникам. Ціль при смерті '
        "поруч із вами відновлює Здоров'я, що дорівнює 10 + її Статура + "
        'ваша Магія. Оскільки персонажі при смерті не можуть діяти, ви не '
        'можете накласти це заклинання на себе.',
    'spell.death_syphon.name': 'Сифон смерті',
    'spell.death_syphon.description':
        'Ви використовуєте ентропійну енергію довкола, щоб відновити ману. '
        'Кожна жива істота, що помирає в межах 6 метрів від вас, поки діє це '
        'заклинання, відновлює вам стільки очок мани, скільки становить її '
        'Магія (щонайменше 1). Ви не можете перевищити максимум очок мани. '
        'Сифон смерті діє кількість раундів, що дорівнює вашій Магії. Це '
        'заклинання й Магія смерті взаємовиключні й не можуть діяти '
        'одночасно (накладання одного скасовує інше).',
    'spell.tempest.name': 'Буря',
    'spell.tempest.description':
        'Ви створюєте невелику грозу з радіусом 4 метри з центром у '
        'будь-якому місці в межах 40 метрів. Кожен, хто перебуває в зоні '
        'бурі під час накладання, заходить у неї чи починає в ній хід, отримує '
        '2d6 + Магія проникної шкоди від блискавок. Цілі, що пройшли '
        'перевірку СТАТУРИ (ВИТРИВАЛІСТЬ) проти вашої сили заклинань, '
        'отримують лише 1d6 проникної шкоди. Заклинання діє один раунд, але '
        'ви можете продовжити його, витрачаючи 10 ОМ за кожен додатковий '
        'раунд вільною дією на початку кожного ходу.',
    'spell.earthquake.name': 'Землетрус',
    'spell.earthquake.description':
        'Земля здригається на ділянці з радіусом 6 метрів із центром у '
        'будь-якому місці в межах 30 метрів. Кожен на ділянці отримує штраф '
        '-2 до Захисту й штраф -5 до Швидкості. Під час накладання, на '
        'вході в зону й на початку ходу в ній цілі також мають пройти '
        'перевірку СПРИТНОСТІ (АКРОБАТИКА) проти вашої сили заклинань, '
        'інакше падають. Заклинання діє один раунд, але ви можете '
        'продовжити його, витрачаючи 5 ОМ за кожен додатковий раунд вільною '
        'дією на початку кожного ходу.',
    'spell.dowse.name': 'Лоза шукача',
    'spell.dowse.description':
        'Ви розширюєте свої чуття в радіусі 100 метрів, щоб знайти предмет. '
        'Заклинання може знайти загальний предмет (наприклад, джерело чистої '
        'води чи найближчий самоцвіт) або конкретний (наприклад, струмок '
        'Колд чи загублений перстень-печатку вашого дядька). Ви маєте знати '
        'конкретний предмет досить добре, щоб уявити його. Майстер гри може '
        'одразу показати, де предмет, якщо він у межах досяжності, або дати '
        'вам 5 очок трюків на трюки дослідження.',
  },
};

String getSpellText(String textId, String languageCode) {
  return spellTranslations[languageCode]?[textId] ??
      spellTranslations['en']?[textId] ??
      textId;
}

// The name of a spell in the language of the app: its own name for a custom
// spell.
String getSpellName(Spell spell, String languageCode) =>
    spell.customName ?? getSpellText(spell.nameId, languageCode);

// The name of the spell a test is made against. The catalog does not know a
// custom one, so the test brings its name.
String testSpellName(TestSource source, String languageCode) =>
    switch (source) {
      SpellTestSource(:final spellId, :final spellName) =>
        spellName ??
            switch (findSpellById(spellId)) {
              final spell? => getSpellName(spell, languageCode),
              null => spellId,
            },
    };

// The description of a spell; a custom spell has its own.
String getSpellDescription(Spell spell, String languageCode) =>
    spell.customDescription ?? getSpellText(spell.descriptionId, languageCode);
