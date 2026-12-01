//lib/data/backgrounds.dart

import 'package:da_roller/models/character/character_background.dart';

import '../models/character/background_resistance.dart';

const List<CharacterBackground> backgrounds = [
  CharacterBackground(
    name: 'Surface Dwarf',
    availableRaces: ['Dwarf'],
    description: '''
In ancient times, the dwarves ruled a vast underground empire. They had many cities, all connected by the Deep Roads, which stretched far beneath the surface. Today, only two dwarven cities remain: Orzammar, in the Frostback Mountains, and the distant Kal-Sharok. Both wage an endless war against the darkspawn that conquered the old dwarven lands.

Although both fortress-cities remain strong, the dwarven population has been dwindling over the past thousand years. For the most part, Orzammar and Kal-Sharok focus on their own affairs. Dwarven society is rigid and caste-based, and its politics are ruthless.

However, one caste exists apart from all the others: the Surface Dwarves. They play a vital role, yet, strangely, the other dwarves look down on them. Surface Dwarves are primarily merchants, trading goods and raw materials with humans and elves. They supply ore, gemstones, high-quality steel, finely crafted goods, and the precious mineral lyrium.

Dwarven adventurers and travelers also belong to the Surface caste. In Orzammar and Kal-Sharok, members of this caste rank below all others, except the casteless and criminals. Ironically, the most renowned dwarven adventurers in the lands of humans hold little prestige in their homeland.


Roll twice on the benefits table. If you get the same result, repeat the roll.

SURFACE DWARF - 2D6 BENEFIT
2: Strength +1
3-4: Focus: STRENGTH (AXES)
5: Focus: STRENGTH (DRIVING)
6: Focus: COMMUNICATION (PERSUASION)
7-8: Communication +1
9: Focus: CUNNING (ENGINEERING)
10-11: Focus: WILLPOWER (COURAGE)
12: Willpower +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'communication_bargaining',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'High-Born Dwarf',
    availableRaces: ['Dwarf'],
    description: '''
At the top of dwarven society are the noble houses, whose feuds and rivalries date back many generations. The rest of the population is divided into castes. The upper tier consists of the warrior caste, the artisan caste, and the smith caste.

The warrior caste is the most respected. Warriors fight an endless war against the darkspawn in the Deep Roads and make up the rank-and-file soldiers serving the noble houses. There are so many warriors that the caste is divided into subcastes, including officers, soldiers, and guards.

The artisan caste is next in importance. After all, how could the warriors fight without weapons and armor? Finally, there is the smith caste. Its members are also highly valued in dwarven society, as they are the builders and creators who keep Orzammar running.

Since dwarves of the upper castes enjoy privileged positions in Orzammar, they rarely venture to the surface. Some are exiled for committing crimes or for siding with the losing faction in a dispute between noble houses. Others may be sent on missions to human lands, although this is uncommon.

If you want to play a high-caste dwarf who has left Orzammar, discuss the circumstances of your departure with your Game Master, including whether returning home would mean losing your caste.


• Roll twice on the benefits table. If you get the same result, repeat the roll.

HIGH-CASTE DWARF - 2D6 BENEFIT
2: Willpower +1
3-4: Focus: WILLPOWER (COURAGE)
5: Focus: COMMUNICATION (ETIQUETTE)
6: Focus: CUNNING (HERALDRY)
7-8: Cunning +1
9: Focus: CUNNING (ENGINEERING)
10-11: Focus: CONSTITUTION (STAMINA)
12: Constitution +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_crafting',
      'strength_intimidation',
      'strength_might',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
    backgroundBonusCasteChooseOne: ['Artisan', 'Craftsman', 'Warrior'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: 2,
        description:
            'Ability tests to resist spells and other magical attacks.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Low-Born Dwarf',
    availableRaces: ['Dwarf'],
    description: '''
The dwarves of the miner, merchant, and servant castes perform the hard labor day after day that keeps Orzammar running.

The miner caste is the most respected of the three, especially those who undertake the dangerous work of mining lyrium. The merchant caste comes next in importance, as its members bring wealth to the city and negotiate valuable trade agreements. The servant caste ranks lowest, although even its members stand above Surface Dwarves and the casteless.

Of these groups, members of the merchant caste are the most likely to leave Orzammar or become adventurers. Trade agreements frequently bring them into contact with humans, and Surface Dwarves originally belonged to the merchant caste. Sometimes, a merchant joins their relatives on the surface despite the loss of status this entails.

This is less common among miners and servants, although they too may sell their skills and knowledge to human nations in exchange for gold and other riches.


Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Low-Caste Dwarf
2D6 BENEFIT
2 Perception +1
3-4 Focus: COMMUNICATION (ETIQUETTE)
5 Focus: PERCEPTION (HEARING)
6 Focus: COMMUNICATION (BAGGING)
7-8 Constitution +1
9 Focus: CONSTITUTION (DRINKING)
10-11 Focus: STRENGTH ( MUSCLE POWER)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'constitution_stamina',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
    backgroundBonusCasteChooseOne: ['Merchant', 'Miner', 'Servant'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: 2,
        description:
            'Ability tests to resist spells and other magical attacks.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Duster',
    availableRaces: ['Dwarf'],
    description: '''
Dwarven society in Orzammar is strictly hierarchical. Most dwarves belong to a caste, with the nobles at the top and the servants at the bottom. However, there is an underclass of dwarves who have no caste. They are known as Dusters, or Dust Towners, named after their neighborhood in Orzammar: Dust Town.

These dwarves have lost their caste or are descended from those who have. They receive no protection under the law and are forbidden from performing any work controlled by a caste. In practice, this means that almost no legal employment is available to them. They cannot be miners, artisans, merchants, or even servants. To survive in Dust Town, most have little choice but to turn to crime. Many work for the Carta, a powerful organized crime syndicate that controls a thriving illegal economy in the slums.

Dusters are the dwarves most likely to leave Orzammar. They have little to lose by venturing to the surface, since they have no caste to begin with. If anything about dwarven society is surprising, it is that so many Dusters remain in a city that treats them like garbage. Those who escape to the surface, however, rarely look back.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Dust Dwarf
2D6 BENEFIT
2 Perception +1
3-4 Focus: CONSTITUTION (RACE)
5 Focus: PERCEPTION (SEARCH)
6 Focus: DEXTERITY (STEALTH)
7-8 Communication +1
9 Focus: COMMUNICATION (BAGGING)
10-11 Focus: Cunning (Evaluation)
12 Cunning +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'communication_deception',
      'dexterity_legerdemain',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Rogue'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: 2,
        description: 'Ability checks to resist the effects of spells and other magical attacks.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Antivan Wanderer',
    availableRaces: ['Human'],
    description: '''
Antiva is the coastal nation north of Ferelden and east of the Tevinter Imperium. Although technically a monarchy, Antiva is actually ruled by its merchant princes. It produces little of note beyond its excellent wine, so trade is its way of life.

Antiva is famous for its merchants and sailors, though it has little warrior tradition. It is said that Antivans are good at everything except fighting. Or, at least, fighting on the battlefield. In truth, they excel at fighting dirty, and Antiva is home to the most notorious association of assassins, thieves, and spies in all of Thedas: the House of Crows.

The Crows are an inseparable part of Antiva's political structure, although the identities of the wealthy and powerful figures who govern their council remain secret. The system may seem anarchic, but the House of Crows has proven to be a valuable safeguard of Antivan independence.

Although the nation has no organized army, the leaders of any invading force know that the Crows will come for them. This serves as a deterrent to would-be conquerors.

Since Antivans trade throughout Thedas, they are frequently found in port cities and other commercial centers. The Crows also export their services. They are highly valued for their expertise, discretion, and professionalism.


Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Wanderer Antivanus
2D6 BENEFIT
2 Cunning +1
3-4 Focus: Cunning (Evaluation)
5 Focus: COMMUNICATION (SEDUCTION)
6 Focus: COMMUNICATION (PERSUASION)
7-8 Dexterity +1
9 Focus: DEXTERITY (INITIATIVE)
10-11 Focus: PERCEPTION (HEARING)
12 Perception +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_bargaining',
      'cunning_navigation',
    ],
    backgroundBonusLanguageChooseAll: ['Antivan', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Apostate',
    availableRaces: ['Human', 'Elf'],
    description: '''
In nations outside the Tevinter Imperium (including Ferelden), only members of the Circle of Magi are legally permitted to practice magic. Those who break this law are known as apostates.

The Circle of Magi is responsible for finding humans and elves with magical abilities and training them before they become a danger to themselves and others. All who practice magic risk demonic possession and may become abominations. There is also always the danger that a mage might turn to the forbidden arts once practiced by the magisters of the Tevinter Imperium: the dangerous magic of blood magic, which relies on sacrifice and allows its practitioners to control the minds of others.

This is why Chantry templars are stationed in every Circle tower, and why templars hunt down apostates.

Although the law treats all apostates alike, the category encompasses many different kinds of people. Some are self-taught mages who discovered how to use magic through trial and error. Others come from traditions that predate the formation of the Circle of Magi, such as witches and shamans. Still others are rebels who oppose the Circle of Magi, the Chantry, or both. They resent the restrictions imposed by the law and prefer to follow their own path, regardless of the risks.

If you play an apostate, you must use your powers carefully to avoid attracting unwanted attention from the Circle of Magi or the Chantry templars. This can be difficult, but it can also lead to great stories.


Roll twice through the benefits table and use the column of your race (elf or human). If you get a value Same, repeat the rolling.

Apostate
2D6 BENEFIT (ELF)
2 Cunning +1
3-4 Speak Elvish
5 Focus: Cunning (KNOWLEDGE CULTURAL)
6 Focus: WILLPOWER (DISCIPLINE)
7-8 Magic +1
9 Focus: DEXTERITY (STEALTH)
10-11 Dexterity +1
12 Weapon group: Bows

BENEFIT (HUMAN)
2 Constitution +1
3-4 Focus: CONSTITUTION (FORCE)
5 Focus: WILLPOWER (DISCIPLINE)
6 Focus: ASTUTENESS (HEALING)
7-8 Magic +1
9 Focus: DEXTERITY (RIDE)
10-11 Focus: COMMUNICATION (SCAM)
12 Cunning +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_natural_lore',
      'willpower_self_discipline',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Fereldan Artisan',
    availableRaces: ['Human'],
    description: '''
The artisan class in Ferelden is essentially the middle class: above the freemen but below the nobility. It is divided into guild-like organizations called craft houses. Most of these groups are dedicated to a particular trade (blacksmithing, carpentry, construction, and so on), but there are two exceptions.

First, the Merchants' Craft House is an organization of traders. It was originally founded by Surface Dwarves, since the Fereldan barbarians looked down on middlemen. Dwarves still hold the leadership positions, but most of the day-to-day work is now done by Fereldans.

Second, the Chantry is considered part of the artisan class. This gives priests an honored position, but not as much political influence as the Chantry would like. In other nations, particularly Orlais, the Chantry wields considerably more political power.

Unlike freemen, Fereldan artisans rarely become adventurers. Their lives tend to be more settled, and most have obligations to their craft house or the Chantry. Still, there are always those who seek something more out of life, such as an armorer searching for rare metals, a caravan master looking to establish new trade routes, or a priest seeking ancient artifacts.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Fereldenian Artisan
2D6 BENEFIT
2 Communication +1
3-4 Focus: COMMUNICATION (BAGGING)
5 Focus: Cunning (Evaluation)
6 Focus: WILLPOWER (FAITH)
7-8 Cunning +1
9 Focus: ASTUTENESS (BREWERY)
10-11 Focus: STRENGTH (FORCESTERY)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_crafting',
      'cunning_religious_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Avvar',
    availableRaces: ['Human'],
    description: '''
The Avvars are a rugged and hardy people who live in the Frostback Mountains. In the past, they were one of many barbarian tribes inhabiting the region of Ferelden and its surrounding lands. When the Alamarri clans united under the first King of Ferelden four hundred years ago, the Avvars refused to join them. They were too independent, proud, and stubborn to bow to any king.

Their raids on the lowlands led to many long and bitter wars, but they were unable to stand against the forces of Ferelden. The Avvars were driven back into their mountains, but no commander dared to challenge them on their own territory. Since then, an uneasy peace has existed between the Avvars and Ferelden.

Today, the Avvars remain largely isolated in the Frostback Mountains. They trade with the dwarves, and some venture down into the lowlands to work as mercenaries or adventurers.

Most people in Ferelden consider them savage barbarians, while the Avvars view their old enemies as weak and corrupt. It is therefore no surprise that occasional raids still come down from the Frostbacks. However, the Avvars have learned to strike quickly and retreat to their own territory before their enemies can retaliate.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Avvar
2D6 BENEFIT
2 Dexterity +1
3-4 Focus: COMMUNICATION (GAMING)
5 Focus: CONSTITUTION (SWIMMING)
6 Focus: STRENGTH (INTIMIDATION)
7-8 Communication +1
9 Focus: STRENGTH ( MUSCLE POWER)
10-11 Focus: CONSTITUTION (IN FORCE)
12 Constitution +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'communication_animal_handling',
      'strength_climbing',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Nevarran Adventurer',
    availableRaces: ['Human'],
    description: '''
Nevarra was once part of the Free Marches, and it might still be today if not for the military genius of the Pentaghast clan. A succession of strong rulers and brilliant commanders allowed Nevarra to expand and become a powerful nation in its own right.

This was cemented in the Blessed Age, when Nevarra defeated Orlais in a war and conquered the mineral-rich hills to the west. Despite Nevarra's military tradition, few believed this emerging nation could defeat the empire and its famed chevaliers.

The hills remain under Nevarran control, but they are a troublesome territory. The Nevarrans impose heavy taxes on their new subjects, while Orlais actively encourages discontent.

The Nevarrans take great pride in their heroic traditions, which are celebrated through statues found throughout the country. Nevarra is famous for its dragon hunters. Until the beginning of the current age, it was believed that they had eradicated these beasts.

The romanticism surrounding these heroic deeds has a strong influence on the young, and many set out in search of adventure throughout Thedas. They hope that one day they, too, will be celebrated in songs and statues in their homeland.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Nevarran Adventurer
2D6 BENEFIT
2 Communication +1
3-4 Focus: COMMUNICATION (LEADERSHIP)
5 Focus: PERCEPTION (TRACKING)
6 Focus: WILLPOWER (DISCIPLINE)
7-8 Strength +1
9 Focus: STRENGTH (JUMP)
10-11 Focus: CONSTITUTION (IN FORCE)
12 Constitution +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['strength_might', 'willpower_courage'],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Beresaad Qunari',
    availableRaces: ['Qunari'],
    availableGenders: ['Male'],
    description: '''
It is fair to say that the humans of Thedas have little understanding of the Qunari. To outsiders, they appear to be a diabolical race of giants devoted to conquest. It is often assumed that the Qunari live under a military dictatorship. This is understandable, since their military leader, the Arishok, is the one who handles diplomacy with foreign nations.

However, the Qunari have no dedicated group of diplomats. Instead, they have the Beresaad, the vanguard of the Qunari people. The Beresaad are soldiers first and foremost, and they view the world through a military lens. They are tasked with entering foreign lands and negotiating with humans, elves, and dwarves.

Sometimes these are formal diplomatic missions. In other cases, the Arishok sends the Beresaad to conduct intelligence operations or investigate specific aspects of foreign cultures.

The Beresaad always have a mission, even if its true nature is not immediately apparent. If you choose this background, you should work with your Game Master to determine the orders that brought you to Ferelden.

Beresaad soldiers sometimes remain away from home for years, but at some point they must submit a report. This is something you will need to deal with eventually.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Beresaad Qunari
2D6 BENEFIT
2 Constitution +1
3-4 Focus: CONSTITUTION (IN FORCE)
5 Focus: COMMUNICATION (LEADERSHIP)
6 Focus: Cunning ( Military Knowledge)
7-8 Cunning +1
9 Focus: Cunning ( Historical Knowledge)
10-11 Focus: STRENGTH ( MUSCLE POWER)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: ['cunning_qun', 'strength_intimidation'],
    backgroundBonusLanguageChooseAll: ['Qunlat', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
    backgroundBonusCasteChooseOne: [],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: -1,
        description: 'Ability tests to resist spells and other magical effects, including powers of magic items.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Free Marcher Burgher',
    availableRaces: ['Human'],
    description: '''
North of Ferelden, across the Waking Sea, lie the Free Marches. This confederation of city-states is known as the breadbasket of Thedas, thanks to its fertile lands and abundant crops.

The Free Marches have no central government, and most of the time, their constituent cities are caught up in petty disputes over trade, tariffs, and territory. However, when threatened by an outside power, the Marches unite and muster armies capable of rivaling those of their neighbors.

The major cities of the Free Marches are Ansburg, Hercinia, Kirkwall, Markham, Ostwick, Starkhaven, and Tantervale.

Burghers are a dynamic people. They are great merchants, but also fierce defenders of their cities. Some hone their martial skills to compete in the Grand Tourney, a competition and fair that travels from city to city.

Approximately every three years, the Grand Tourney settles in one location for an entire year to host a Grand Arms Competition. People from all across Thedas travel to the Free Marches to watch or compete in this legendary event.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Bourgeois of the Free Plains
2D6 BENEFIT
2 Constitution +1
3-4 Focus: CONSTITUTION (SWIMMING)
5 Focus: COMMUNICATION (GAMING)
6 Focus: ASTUTENESS (CULTURAL KNOWLEDGE )
7-8 Communication +1
9 Focus: COMMUNICATION (DECEPTION)
10-11 Focus: DEXTERITY (PRESTIGITAL SKILLS)
12 Dexterity +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_evaluation',
      'communication_bargaining',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Seheron Convert',
    availableRaces: ['Human', 'Elf'],
    description: '''
Seheron is a jungle-covered island north of the Tevinter Imperium. It was part of the Imperium for many centuries, but the Qunari conquered it during the Steel Age. Since then, the Imperial Chantry has launched countless offensives against the Qunari in Seheron, and the fighting has been fierce.

When Seheron was part of the Imperium, it had a large population of elven slaves. Many of them (along with some humans) converted to the Qun and enjoy a much higher status as a result.

If you play a Seheron convert, read about Qunari beliefs on page 184. This background can also represent Rivaini converts, since the Qun has had a significant influence there.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Converted Seharon
2D6 BENEFIT
2 Perception +1
3-4 Focus: Cunning ( Historical Knowledge)
5 Focus: STRENGTH ( MUSCLE POWER)
6 Focus: CONSTITUTION (IN FORCE)
7-8 Cunning +1
9 Focus: COMMUNICATION (PERSUASION)
10-11 Focus: PERCEPTION (EMPATHY)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['cunning_qun', 'willpower_self_discipline'],
    backgroundBonusLanguageChooseAll: [
      'Qunlat',
      'Language of Commerce',
      'Rivaini',
    ],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Escaped Tevinter Slave',
    availableRaces: ['Elf'],
    description: '''
Elves were enslaved when the Tevinter Imperium conquered the ancient kingdom of Arlathan. After five hundred years of servitude, Andraste helped free the elves, and the rebel slaves played a part in defeating Tevinter.

This should have marked the end of slavery in Thedas, but it did not. The Tevinter Imperium gradually returned to its old ways, and slavery is now openly practiced there once again. In fact, in some alienages, elves sell themselves or their relatives into slavery to support their families.

Tevinter slave hunters operate in secret throughout Thedas, kidnapping elves and others and sending them back to the Imperium for substantial profits.

Most who manage to escape slavery flee Tevinter, as escaped slaves are shown little mercy. Some slave owners go to extreme lengths to reclaim their "property" (especially those who possess magical abilities), even pursuing escaped slaves into other nations.

It is difficult for fugitives to feel truly free when the threat of recapture constantly hangs over their heads.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Fugitive Slave Elf
2D6 BENEFIT
2 Communication +1
3-4 Magic +1
5 Focus: COMMUNICATION (DECEPTION)
6 Focus: DEXTERITY (FIGHTING)
7-8 Dexterity +1
9 Focus: STRENGTH (DRIVING)
10-11 Focus: WILLPOWER (DISCIPLINE)
12 Willpower +1

''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: ['perception_hearing', 'strength_might'],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue', 'Mage'],
  ),

  CharacterBackground(
    name: 'City Elf',
    availableRaces: ['Elf'],
    description: '''
More than two thousand years ago, the elves and dwarves were the greatest powers in Thedas. The elves ruled the land, while the dwarves ruled everything beneath it. The elves spent centuries mastering magic and the arts, and were said to be almost immortal.

When humans first arrived in Thedas, the elves helped them, despite considering their behavior crude and impatient. The elves were shocked when the diseases carried by humans began to kill them. Even more horrifying was the discovery that simply being near humans shortened their lives and made them mortal.

They tried to isolate themselves from the rest of Thedas, but the rising Tevinter Imperium attacked them with its legions and blood magic. The elven kingdom of Arlathan fell, and the survivors spent the next five hundred years enslaved by the Imperium.

When freedom finally came, it was short-lived. The elves' new homeland, the Dales, sought to revive the lost culture of Arlathan. This included worshipping the ancient elven pantheon, something the Chantry would not tolerate.

The new religion declared an Exalted March against the Dales, accusing the elves of practicing blood magic and forbidden rituals. For the second time, the elves lost their homeland.

Some survivors became wanderers (see DALISH ELF), while the rest were absorbed into the various human kingdoms.

These so-called City Elves still live among humans as second-class citizens, generally working as servants and laborers. Few remember their ancestors' culture, even fewer can speak Elvish, and almost none live longer than humans today.

They inhabit segregated sections of cities known as alienages. Bitter and oppressed, many turn to crime. These criminals only reinforce the prejudice most humans hold against City Elves.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Urban Elf
2D6 BENEFIT
2 Cunning +1
3-4 Focus: PERCEPTION (SEARCH)
5 Focus: Cunning (Evaluation)
6 Focus: DEXTERITY (INITIATIVE)
7-8 Perception +1
9 Focus: COMMUNICATION (DECEPTION)
10-11 Focus: DEXTERITY (BOWS)
12 Communication +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_stealth', 'perception_seeing'],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Dalish Elf',
    availableRaces: ['Elf'],
    description: '''
After five hundred years of slavery, the elves won their freedom as part of a rebellion against the Tevinter Imperium. While the freed humans of the south claimed the lands that had once belonged to the Imperium, the human leader Andraste gifted the elves a region in southern Orlais. There, they established the Dales, a new elven homeland intended to replace the long-destroyed kingdom of Arlathan.

In the Dales, elven culture was reborn. The elves returned to worshipping their ancient pantheon, which ultimately led to their downfall. The Chantry in the Orlesian Empire would not tolerate such heresy and declared an Exalted March against the Dales. A second elven nation was destroyed, and most of the survivors settled in human lands, becoming City Elves.

However, the leaders of the Dales refused to bow to humans. Instead, they chose a life of exile. These Dalish families descend from some of the oldest elven bloodlines and maintain a strong sense of duty toward their people.

They have taken upon themselves the responsibility of preserving elven culture and knowledge, so that when the day comes for the elves to reclaim their own nation, they can teach the ancient ways to their City Elf kin.

In the meantime, they wander in finely decorated wagons called aravels. Known to humans as landships, the aravels are pulled by halla, white deer native to Arlathan.

Dalish Elves travel in small groups and rarely remain in one place for long. Rumors claim they have rediscovered the secrets of elven magic, but no human has ever witnessed such a thing.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Valeano Elf
2D6 BENEFIT
2 Communication +1
3-4 Focus: PERCEPTION (VISION)
5 Focus: PERCEPTION (HEARING)
6 Focus: ASTUTENESS (CULTURAL KNOWLEDGE )
7-8 Dexterity +1
9 Focus: WILLPOWER (DISCIPLINE)
10-11 Focus: DEXTERITY (RIDING)
12 Perception +1

''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['dexterity_bows', 'willpower_courage'],
    backgroundBonusLanguageChooseAll: ['Language of Commerce', 'Elvish'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Scholar',
    availableRaces: ['Human'],
    description: '''
The University of Orlais in Val Royeaux is a rare institution in Thedas, a land often ravaged by war. Although the Circles of Magi are centers of learning, their focus is exclusively on magic. The university, by contrast, is a secular institution where nobles from across Thedas enjoy the finest education money can buy.

Since eldest children tend to pursue military careers, it is often the younger children who attend university. Intellectual freedom at the University is far greater than within the Chantry, which occasionally leads to conflicts with Chantry fundamentalists.

Note: You can use this background to represent nobles from other nations who have come to the University of Orlais to study. Speaking and reading Orlesian is a requirement, as most classes are taught in that language.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Orlesian Student
2D6 BENEFIT
2 Perception +1
3-4 Focus: DEXTERITY (CALLIGRAPHY)
5 Focus: COMMUNICATION (ETIQUETTE)
6 Focus: Cunning ( HISTORICAL KNOWLEDGE)
7-8 Communication +1
9 Focus: Cunning (CULTURAL KNOWLEDGE )
10-11 Focus: WILLPOWER (DISCIPLINE)
12 Dexterity +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'cunning_research',
    ],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Exile',
    availableRaces: ['Human'],
    description: '''
Orlais is the most powerful and cultured nation in Thedas. Empress Celene I rules from the glorious city of Val Royeaux. The Chantry of Andraste is also headquartered there. Its leader, the Divine, presides from her throne in the Grand Cathedral, one of the most impressive buildings in all of Thedas.

In Orlais, secular and religious powers are intertwined, and it is not always clear where one ends and the other begins.

Despite the empire's power, Orlais has suffered serious setbacks over the past sixty years. First, it lost a war against Nevarra over valuable territory. Later, the Orlesians were defeated in Ferelden, bringing their occupation to an end. Tensions remained high for several years, but King Maric eventually normalized relations with Orlais, and the threat of renewed war faded.

Within Orlais, and particularly in Val Royeaux, the nobility engages in an endless game of status and politics. Gossip in the salons can end a man's life as quickly as a sword thrust. The shifting nature of factions and fashion can ruin a family in one year, only for it to return triumphant the next.

As in any game, there are losers, and sometimes the wisest choice is to leave Orlais, at least for a while. Some are formally exiled for actual or alleged crimes, while others choose to wander Thedas until circumstances at court change.

Such Orlesian exiles can be found anywhere in Thedas.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Orlesian Exile
2D6 BENEFIT
2 Perception +1
3-4 Focus: PERCEPTION (EMPATHY)
5 Focus: Cunning (Heraldry)
6 Focus: COMMUNICATION (DECEPTION)
7-8 Strength +1
9 Focus: DEXTERITY (RIDING)
10-11 Weapon Group: Light Blades*
12 Dexterity +1
*If you already receive rewards for your class, you gain the DEXTERITY (LIGHT BLADES) focus.
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'cunning_cultural_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Fereldan Freeman (Freewoman)',
    availableRaces: ['Human'],
    description: '''
Ferelden, described in detail in Chapter 7, is a young kingdom founded by human barbarians four hundred years ago. The Alamarri tribes had arrived in the region long before that, but they were so fragmented that only extraordinary events could bring them together to form Ferelden. Today, it is an emerging nation with ambitions of becoming a great country.

The nobility rules Ferelden, with artisans and Chantry priestesses wielding considerable influence over them. However, the majority of the population consists of freemen and freewomen. As the name suggests, they are neither slaves nor servants, but men and women who enjoy their freedom. They include soldiers, merchants, farmers, and many others.

Freemen are not wealthy, but they are proud and pragmatic. In Ferelden, an ambitious freeman can rise through the social ranks, and many have already done so.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Fereldenian Free Man
2D6 BENEFIT
2 Communication +1
3-4 Focus: WILLPOWER (DISCIPLINE)
5 Focus: COMMUNICATION (DEALING WITH ANIMALS)
6 Focus: DEXTERITY (RIDING)
7-8 Willpower +1
9 Focus: STRENGTH (DRIVING)
10-11 Focus: CONSTITUTION (SWIMMING)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'willpower_courage',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Circle Mage',
    availableRaces: ['Human', 'Elf'],
    description: '''
In ancient times, the practice of magic was forbidden everywhere outside the Tevinter Imperium, and those who wielded it were hunted down. This only worsened with the rise of the Chant, as the new religion denounced magic as corrupt and evil. Magic, however, was also extremely useful, particularly in the fight against the darkspawn. This led to a compromise: mages were allowed to practice magic legally, but only under the supervision of the Chant. Blood magic, the practice of the terrible maleficarum, remained strictly forbidden.

During the Second Blight, mages proved their worth and helped save humanity. This earned them a degree of autonomy, leading to the creation of the first Circle of Magi. Although Chantry Templars are still stationed in every Circle tower, mages themselves are responsible for policing those gifted with magical abilities. Circle mages seek out humans and elves with magical talent and bring them to the towers for training, where they are taught how to protect themselves against demonic possession. Practicing magic outside a Circle is a capital crime.


• Roll twice through the benefits table and use the column of your race (elf or human). If you get a value Same, repeat the rolling.

Circle Mage
2D6 BENEFIT (ELF)
2 Communication +1
3-4 Speak Elvish
5 Focus: Cunning (Healing)
6 Focus: PERCEPTION (VISION)
7-8 Cunning +1
9 Focus: Cunning (CULTURAL KNOWLEDGE)
10-11 Dexterity +1
12 Weapon Group: Bows

2D6 BENEFIT (HUMAN)
2 Willpower +1
3-4 Focus: WILLPOWER (DISCIPLINE)
5 Focus: COMMUNICATION (LABEL)
6 Focus: ASTUTENESS (HERALDICE)
7-8 Cunning +1
9 Focus: CONSTITUTION (FORCE)
10-11 Focus: Cunning (RELIGIOUS KNOWLEDGE)
12 Constitution +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Magic +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_arcane_lore',
      'cunning_historical_lore',
    ],
    backgroundBonusLanguageChooseAll: [
      'Language of Commerce',
      'Language of your homeland',
      'Ancient Tevinter (read only)',
    ],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Rivaini Merchant',
    availableRaces: ['Human'],
    description: '''
Rivain is a nation in northeastern Thedas that was once part of the Tevinter Imperium. Although it survived two Blights on its own soil, Rivain was conquered by the Qunari invasion during the Steel Age. Three Exalted Marches later, the Qunari were driven back to a single city, Kont-aar.

The Chant then turned its attention to the Rivaini, as they continued to follow their ancient traditions and honor their traditional seers. Today, Rivain is a hub of trade, even with the Qunari. Where there is seafaring, there is inevitably smuggling and piracy, and sometimes the line between merchant and smuggler is blurred.

The Rivaini are accustomed to being treated as lesser people, but they possess a spirit that no force in Thedas has ever been able to break.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.


Rivaini Merchant
2D6 BENEFIT
2 Willpower +1
3-4 Focus: COMMUNICATION (PERSUASION)
5 Focus: CONSTITUTION (SWIMMING)
6 Focus: DEXTERITY (FIGHTING)
7-8 Communication +1
9 Focus: Cunning (Evaluation)
10-11 Focus: STRENGTH (SCALING)
12 Cunning +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'communication_seduction',
      'dexterity_acrobatics',
    ],
    backgroundBonusLanguageChooseAll: ['Rivaini', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Fereldan Noble',
    availableRaces: ['Human'],
    description: '''
The Fereldan nobility is hereditary, but not exclusive. Commoners can rise to become nobles through their deeds and service, a stark contrast to nations such as Orlais. Perhaps the most famous example is Loghain Mac Tir, who rose from humble beginnings to become one of Ferelden's teyrns.

The most common nobles in Ferelden are knights: heavily armored soldiers who swear allegiance directly to a bann, arl, teyrn, or the king or queen. Many young nobles, knowing they will not inherit a title unless an older sibling dies, turn to adventuring to make a name for themselves.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Noble Fereldenian 2D6 BENEFIT
2 Constitution +1
3-4 Focus: Cunning (Heraldry)
5 Focus: COMMUNICATION (ETIQUETTE
6 Focus: DEXTERITY (RIDING)
7-8 Cunning +1
9 Focus: COMMUNICATION (LEADERSHIp
10-11 Focus: Cunning ( Historical Knowledge
12 Dexterity +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_military_lore',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Noble',
    availableRaces: ['Human'],
    description: '''
There is no better place in Thedas to be a noble than Orlais. Here, nobles stand at the very top of the social order, unquestioned by the commoners they rule. Perhaps it is a blessing for the common folk that nobles spend most of their time engaged in the Grand Game - an endless struggle for power, prestige, and status among the nobility.

Although this sometimes leads to bloodshed, the true battlegrounds of the Game are the ballrooms, salons, and royal court. Fereldan nobles consider all this ridiculous, but of course, the Orlesians regard Fereldans as foolish country bumpkins whose opinions are as laughable as they are irrelevant.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Noble Orlesian
2D6 BENEFIT
2 Constitution +1
3-4 Focus: COMMUNICATION (LEADERSHIP)
5 Focus: ASTUTENESS (CULTURAL KNOWLEDGE )
6 Focus: DEXTERITY (RIDING)
7-8 Strength +1
9 Focus: Cunning (Heraldry)
10-11 Focus: COMMUNICATION (PERSUASION)
12 Cunning +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_etiquette',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Commoner',
    availableRaces: ['Human'],
    description: '''
Commoners in Orlais lead difficult lives. The nobility rules over them, and chevaliers hold the power of life and death over any commoner. Most of Orlais's population consists of serfs - laborers bound to estates, with little or no social mobility. They spend their lives within a few miles of where they were born and have little hope that their children will enjoy better lives than they do.

In the cities, an emerging middle class of merchants and traders enjoys greater wealth and opportunities than the serfs. Many travel throughout the empire and even beyond its borders. Yet the divide between even the most successful commoner and the opulent nobility is glaringly obvious to outsiders and observers alike.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Orlesian Plebeian
2D6 BENEFIT
2 Communication +1
3-4 Focus: ASTUTENESS (RELIGIOUS KNOWLEDGE )
5 Focus: DEXTERITY (CRAFTS)
6 Focus: COMMUNICATION (BAGGING)
7-8 Willpower +1
9 Focus: DEXTERITY (PRESTIGITAL SKILLS)
10-11 Focus: COMMUNICATION (DECEPTION)
12 Constitution +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_brawling', 'willpower_faith'],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Awakening Sea Reaver',
    availableRaces: ['Human'],
    description: '''
The reavers of the Awakening Sea are pirates. Although many independent pirate captains once operated throughout the Awakening Sea, the nations of Thedas needed naval support during the Exalted Marches against the Qunari. The pirate ships joined forces as the Felicisima Armada and provided vital support to the war effort.

When the Exalted Marches ended, most people expected the Armada to disband. However, the pirates had discovered their strength in unity and kept the reavers together. This does not mean the reavers never fight among themselves, but any threat to them as a whole is met with a swift and violent united response.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling

Awakened Sea Raider
2D6 BENEFIT
2 Constitution +1
3-4 Focus: Cunning (Evaluation)
5 Focus: STRENGTH (INTIMIDATION)
6 Focus: CONSTITUTION (SWIMMING)
7-8 Perception +1
9 Focus: CUNNING (NAVIGATION)
10-11 Focus: CONSTITUTION (ROWING)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_acrobatics',
      'perception_seeing',
    ],
    backgroundBonusLanguageChooseAll: [
      'Language of Commerce',
      'Antivan',
      'Orlesian',
      'Rivaini',
    ],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Chasind Wildling',
    availableRaces: ['Human'],
    description: '''
The Chasind are a barbarian people who live south of Ferelden, in the Korcari Wilds. Although the Chasind have joined forces with the Avvars and Alamarri on several occasions to fight the Tevinter Imperium, Fereldans have stronger memories of the many times these "savages" invaded their lands.

It is said that ages ago, the Chasind conquered the Alamarri, ancestors of modern-day Fereldans, until the latter rebelled. Later, the legendary witch Flemeth led an army of Chasind into Ferelden to avenge herself on the bann who had been her husband. Although Flemeth is said to have been killed during that invasion, many claim that she and her daughters, the Witches of the Wilds, still live among the Chasind.

Today, the Chasind are a more peaceful people, though many superstitions surround them. They live in stilt houses and trade with the people of southern Ferelden. Some Fereldans still consider the Chasind a threat and fear the day when a charismatic leader might unite them once more.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Wild Chasind
2D6 BENEFIT
2 Cunning +1
3-4 Focus: Cunning ( Natural Knowledge)
5 Focus: PERCEPTION (TRACKING)
6 Focus: DEXTERITY (TRAPS)
7-8 Constitution +1
9 Focus: DEXTERITY (FIGHTING)
10-11 Focus: STRENGTH (JUMP)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_stealth', 'strength_climbing'],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Ander Survivor',
    availableRaces: ['Human'],
    description: '''
The Anderfels is a nation in northwestern Thedas, far from Ferelden. It is home to the headquarters of the Grey Wardens, the fortress of Weisshaupt, and is the only nation where the Wardens maintain significant political influence.

No region of Thedas has paid a higher price for defeating the Blights. Once part of the Tevinter Imperium, the Anderfels was the center of three Blights, and its steppes have yet to recover. The Blights poisoned the land so thoroughly that entire fields remain utterly devoid of life.

Furthermore, even after the old Blights were defeated, the people of the Anderfels could not live in peace. Darkspawn incursions have been common there since the Divine Age. This has made the Anderfels a nation of survivors. You must be strong to reach adulthood there.

A surprising number of Anders choose to remain in this harsh environment, but those who flee to other parts of Thedas are more than capable of looking after themselves.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Survivor Ander
2D6 BENEFIT
2 Dexterity +1
3-4 Focus: CONSTITUTION (RACE)
5 Focus: Cunning ( Historical Knowledge)
6 Focus: PERCEPTION (TRACKING)
7-8 Strength +1
9 Focus: DEXTERITY (FIGHTING)
10-11 Focus: WILLPOWER (COURAGE)
12 Perception +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'strength_climbing',
    ],
    backgroundBonusLanguageChooseAll: ['Ander', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Tal-Vashoth',
    availableRaces: ['Qunari'],
    description: '''
The Qunari follow a philosophy known as the Qun. Before adopting it, they were a barbaric and violent people. The Qun transformed these barbarians into thinkers, though they remained warriors. However, some Qunari reject the Qun. Some wish to return to the old ways, while others simply want to live by their own rules.

These rebels are known as vashoth, or "the grey ones", and must leave Qunari lands before they are re-educated or punished. Such exiles are no longer considered part of the Qunari people. As an act of defiance, they call themselves Tal-Vashoth, or "the true grey ones". Many worship their people's ancient animist gods and see themselves as the true heirs to their ancestors' legacy.

The Tal-Vashoth live in foreign lands and survive however they can. Many work as mercenaries, while others become reavers, pirates, or even slaves. Wandering bands of Tal-Vashoth are not uncommon in the north and often cause trouble for both Qunari and human communities.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling

Tal-Vashoth
2D6 BENEFIT
2 Willpower +1
3-4 Focus: WILLPOWER (COURAGE)
5 Focus: CONSTITUTION (RACE)
6 Focus: STRENGTH ( MUSCLE POWER)
7-8 Constitution +1
9 Focus: CONSTITUTION (SWIMMING)
10-11 Focus: STRENGTH (SCALING)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: ['Qunlat', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue', 'Mage'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: -1,
        description: 'Ability tests to resist spells and other magical effects, including powers of magic items.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Tevinter Altus',
    availableRaces: ['Human'],
    description: '''
The Tevinter Imperium is one of the few places in Thedas where mages are not under the control of the Chantry. Indeed, this was one of the causes of the Schism. Tevinter has its own Chantry, though it is a far less powerful institution than the Chantry centered in Orlais.

In ancient times, the Imperium was ruled by the Magisters, whose arrogance is said to have brought about the creation of the darkspawn and the Blights. After Andraste freed the elven slaves and brought the Chant of Light north, the mages were kept in check for a time, but no longer. The Altus are the noble mages who rule the Imperium.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Tevinter, Altus
2D6 BENEFIT
2 Cunning +1
3-4 Focus: DEXTERITY (RIDING)
5 Focus: Cunning (Heraldry)
6 Focus: MAGIC (ARCANA KNOWLEDGE )
7-8 Communication +1
9 Focus: Cunning ( Historical Knowledge)
10-11 Focus: COMMUNICATION (ETIQUETTE)
12 Strength +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Magic +1'],
    backgroundBonusFocusChooseOne: [
      'communication_leadership',
      'cunning_arcane_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Tevinter Laetan',
    availableRaces: ['Human'],
    description: '''
The Altus are mages who possess the power and prestige of Tevinter's old noble families, but they are not the only magic-users in the Imperium. The Laetans are mages who come from the mundane class, known as the Soporati. Although they lack all the privileges enjoyed by the Altus, their magical abilities still place them above most Tevinter citizens.

They are identified in their youth and trained to serve. Some question the old ways and set out to seek adventure in other nations of Thedas. Outside the Imperium, few understand the difference between the Altus and the Laetans.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Tevinter, Laetan
2D6 BENEFIT
2 Constitution +1
3-4 Focus: Cunning (Evaluation)
5 Focus: DEXTERITY (RIDING)
6 Focus: COMMUNICATION (DECEPTION)
7-8 Magic +1
9 Focus: COMMUNICATION (PERSUASION)
10-11 Focus: ASTUTENESS (CULTURAL KNOWLEDGE )
12 Communication +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'communication_deception',
      'cunning_arcane_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Tevinter Soporati',
    availableRaces: ['Human'],
    description: '''
Being a commoner in the Tevinter Imperium is not as bad as being one in Orlais. Since slavery is still legal in the Imperium, slaves are forced to do the worst jobs. Tevinter commoners, known as Soporati, or more insultingly as mundanes, work hard but benefit from the existence of a despised underclass.

Many Soporati become soldiers, as the Imperium is almost constantly on the brink of conflict with the Qunari in Seheron. Although they follow Andraste and worship at the Imperial Chantry, the emphasis placed on magic as a positive force, sometimes even revered in prayers, can be shocking to people from other parts of Thedas.


• Roll twice on the benefits table. If you get If the value is the same, repeat the rolling.

Tevinter, Soporati
2D6 BENEFIT
2 Perception +1
3-4 Focus: Cunning (Evaluation)
5 Focus: WILLPOWER (COURAGE)
6 Focus: COMMUNICATION (DECEPTION)
7-8 Constitution +1
9 Focus: STRENGTH (DRIVING)
10-11 Focus: COMMUNICATION (DEALING WITH ANIMALS)
12 Willpower +1
''',

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'dexterity_brawling',
    ],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),
];
