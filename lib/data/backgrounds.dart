//lib/data/backgrounds.dart

import 'package:da_roller/models/character/character_background.dart';

const List<CharacterBackground> backgrounds = [
  CharacterBackground(
    name: 'Surface Dwarf',
    availableRaces: ['Dwarf'],
    description: '''
In ancient times, the dwarves ruled a vast subterranean empire. They had many cities, all connected by the Deep Roads that stretched beneath the surface. Today, only two dwarven cities remain: Orzammar, in the Frostback Mountains, and the distant Kal Sharok. Both wage an endless war against the darkspawn who conquered the ancient dwarven lands.
Although the two fortress-cities remain strong, the dwarven ranks have been dwindling over the last thousand years. In general, Orzammar and Kal Sharok devote their attention to themselves. Dwarven society is rigid and caste-based, and its politics are cruel.
However, one caste exists separately from the others: the surface dwarves. They play a vital role, but the other dwarves despise them. Surface dwarves are largely merchants, trading goods and raw materials with humans and elves. They supply ore, gems, high-quality steel, finely manufactured goods, and the precious mineral lyrium.
Dwarven adventurers and travelers also belong to the surface caste. In Orzammar and Kal Sharok, dwarves of this caste are below all others, except for the casteless and criminals. It is ironic that the most famous dwarven adventurers in the lands of humans have no prestige in their homeland.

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
      'Constitution (Endurance)',
      'Communication (Bargaining)',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'High-Caste Dwarf',
    availableRaces: ['Dwarf'],
    description: '''
At the top of dwarven society are the noble houses, whose feuds and struggles date back many generations. The rest of the population is divided into castes. At the top layer are the warrior caste, the artificer caste, and the artisan caste.
The warrior caste is the most respected. Warriors fight an endless war against the darkspawn in the Deep Roads and make up the ranks of common soldiers of the noble houses. There are so many warriors that the caste is divided into sub-castes, including officers, soldiers, and guards.
The artisan caste is next in order of importance—how would the warriors fight without weapons and armor?
Finally, there is the caste of artisans. They are also highly valued in dwarven society, because they are the builders and creators who make Orzammar function.
Since dwarves of higher castes hold privileged positions in Orzammar, it is rare for them to leave for the surface. Some are exiled for committing crimes or being on the wrong side of a feud between houses. Others may be sent on missions to human lands, though this is uncommon.
If you want to play a high-caste dwarf who has left Orzammar, talk to your DM about the circumstances of their departure, and whether it will lead to the loss of their caste if they return home.
PLAYING AS A HIGH-CASTE DWARF

HIGH-CASTE DWARF - 2D6 BENEFIT
2: Willpower +1
3-4: Focus: WILLPOWER (COURAGE)
5: Focus: COMMUNICATION (ETIQUETTE)
6: Focus: CUNNING (HERALDRY)
7-8: Cunning +1
9: Focus: CUNNING (ENGINEERING)
10-11: Focus: CONSTITUTION (STAMINA)
12: Constitution +1

• Choose a caste: artisan, craftsman, or warrior.
• Add 1 to your Strength. You must be strong to survive Orzammar's society.
• Choose one of the following focuses: DEXTERITY (CRAFTS), STRENGTH (INTIMIDATION) or STRENGTH (MIGHT).
• You possess resistance to magic, a side effect of growing up in an environment rich in lyrium. You receive a +2 bonus on ability tests to resist the effects of spells and other magical attacks.
• You are able to speak and read the Dwarven language and the language of business.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get the same result, repeat the roll.

''',
  ),

  CharacterBackground(
    name: 'Low-Caste Dwarf',
    availableRaces: ['Dwarf'],
    description: '''
The dwarves of the miner, merchant, and servant castes do the hard
work, day after day, that keeps Orzammar running. The miner caste is the
most...
The most respected of the three, especially the miners who do the
dangerous work of mining lyrium. The caste of
Merchants are next in order of importance, as they bring money
into the city and arrange valuable trade deals. The servant caste is
the lowest, although even they are superior to the surface dwarves
and the casteless.
This group includes members of the merchant caste, who are more likely
to leave Orzammar or become adventurers. Trade agreements often lead to
contact with humans, and the surface dwarves were originally part of the
merchant caste. Sometimes, a merchant will reunite with their relatives on the
surface despite the loss of status. This happens more rarely with miners and
serfs.
you, although they too sell their knowledge to human nations for
gold and other riches.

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

Playing as a low-caste dwarf
• Choose a caste: merchant, miner, or servant.
• Add 1 to your Communication. Caste Members
Shorter people need to make friends to get ahead in life.
• Choose one of the following focuses: COMMUNICATION (PERSUADE-
SÃO) or CONSTITUTION (IN FORCE).
• You possess resistance to magic, a side effect of
grow in an environment rich in lyrium. You receive
a +2 bonus on skill checks to resist the
Effects of spells and other magical attacks.
You are able to speak and read the Dwarven language and the language of
business.
Choose one of the following classes: warrior or rogue.
Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Dust Dwarf',
    availableRaces: ['Dwarf'],
    description: '''
Dwarven society in Orzammar is rigidly hierarchical.
Most dwarves belong to a caste, with nobles at the top and servants
below. But there is a subclass of dwarves who have no caste. They are
known as dust dwarves (or dust folk), because of their neighborhood in
Orzammar—the City of Dust. These dwarves have lost their caste or are
descendants of those who have lost it. They receive no protection from
the law and are forbidden from doing any work controlled by a caste. In
practice, this means that almost no legal work is open to them. They
cannot be miners, artisans, merchants, or even servants. To survive in the
City of Dust, most have little choice but to turn to crime. Many work for
Carta, a powerful organized crime cartel that controls a veritable illegal
economy in the slums.
Dust dwarves are the most likely to leave Orzammar. They have
little to lose by going to the surface, as they no longer have a caste. If
there is anything surprising about dwarven society, it is the fact that so
many dust dwarves remain in a city that treats them like trash. Those who
escape to the surface, however, rarely look back.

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

Add 1 to your Dexterity. Dust dwarves need to be quick to survive in the
slums of Orzammar.
• Choose one of the following focuses: COMMUNICATION (DECEPTION)
or DEXTERITY (PRESTIGITAL SKILL).
• You possess resistance to magic, a side effect of growing up in an
environment rich in lyrium. You receive a +2 bonus on ability checks
to resist the effects of spells and other magical attacks.
• You are able to speak and read the Dwarven language and the language of
business.
• Choose the rogue class.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Wanderer Antivanus',
    availableRaces: ['Human'],
    description: '''
Antiva is the coastal nation north of Ferelden and east of the Tevinter
Imperium. Although technically a monarchy, Antiva is actually ruled by its
merchant princes. It produces nothing noteworthy besides its excellent
wine—thus, trade is its way of life.
Antiva is famous for its merchants and sailors, though it has little warrior
tradition. Antivans are said to be good at everything except fighting. Or, at
least, fighting on the battlefield. In fact, they excel at dirty fighting, and
Antiva is home to the most notorious association of assassins, thieves,
and spies in Thedas: the House of Ravens. The Ravens are an inseparable
part of Antiva's political structure, though the identities of the wealthy and
powerful who govern its council are kept secret. The system seems
anarchic, but the House of Ravens has proven to be a valuable safeguard
for Antivaan independence. Although the nation has no organized army,
the leaders of any invading force know the Ravens will come after them.
This is a deterrent to would-be conquerors. As Antivans trade throughout
Thedas, they are frequently found in port cities and other commercial
centers. The Ravens also export their services. They are valued for their
skill, discretion, and professionalism.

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

Playing with an anti-vane wanderer
• Add 1 to your Communication. Antivanos are expressive and love to talk.
• Choose one of the following focuses: COMMUNICATION (BARGA-
NHA) or ASSÚCIA (NAVIGATION).
• You are able to speak and read Antivano and the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Apostate',
    availableRaces: ['Human', 'Elf'],
    description: '''
In nations outside the Tevinter Imperium (including Fe-relden), only
members of the Circle of Mages can legally practice magic. Those who violate
the law are known as apostates. The Circle of Mages has the duty to find
humans and elves with magical power and train them before they become a
danger to themselves and others. All those who practice magic risk demonic
possession and may transform into abominations—and there is always the
risk that any mage will turn to the forbidden arts practiced by the mages of the
Tevinter Imperium, the dangerous blood magic, which depends on sacrifices
and subverts the minds of other men. This is why there are Choir Templars in
each tower of the Circle, and why the Templars hunt apostates.
Although the law treats all apostates the same way, the category is
broad. Some are self-taught magicians who discovered how to use magic
through trial and error. Some come from traditions predating the formation of
the Circle of Magicians, such as witches or shamans. Others are rebels who
oppose the Circle of Magicians, the Choir, or both. They resent the law and
prefer to follow their own path, despite the risks.
If you play as an apostate, you must use your powers carefully so as not
to attract unwanted attention from the Circle of Mages or the Templar Choir.
This can be difficult, but it can also lead to great stories.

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

Playing with an apostate
• Add 1 to your Will. An apostate needs strength.
out of a desire to avoid possession.
• Choose one of the following focuses: CUNNING (KNOWLEDGE)
NATURAL) or WILL (DISCIPLINE).
• Choose your race: human or elf.
• You are able to speak and read the language of commerce.
• Choose the mage class.
• Scroll twice through the benefits table and use the column
of your race (elf or human). If you get a value
Same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Fereldenian Artisan',
    availableRaces: ['Human'],
    description: '''
The artisan class in Ferelden is essentially the class
Middle class: above freemen but below the nobility. The class is divided into
guild-like organizations called craft houses. Most of these groups are in fact
engaged in some kind of craft (blacksmithing, carpentry, construction, etc.),
but there are two exceptions. First, the Merchant Craft House is an organization
of merchants.
Surface dwarves originally founded it, as the barbarians of Ferelden looked
down on intermediaries. The dwarves are still the leaders, but most of the day-
to-day work is done by Fereldenians nowadays. Second, the Chorus is
considered part of the artisan class. This gives the priests an honored position,
but not as much political influence as the Chorus would like. In other nations
(particularly Orlais), the Chorus has much greater political power.
Fereldenian artisans, unlike freemen, do not usually become adventurers.
Their routines are generally more stable, and most of them have obligations
to their craft house or to the Chorus. But there are always those who seek
more from life—like the armorer in search of rare metals, the caravan leader
trying to open new trade routes, or the priest looking for ancient artifacts.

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

Playing as a Fereldenian craftsman
• Add 1 to your Dexterity. Artisans are skilled with
the hands.
• Choose one of the following focuses: DEXTERITY (CRAFTS) or CUNNING
( RELIGIOUS KNOWLEDGE).
• You are able to speak and read the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Avvar',
    availableRaces: ['Human'],
    description: '''
The Avvars are a rustic and robust people who live in the Coldback
Mountains. In the past, they were one of the many barbarian tribes that lived
in and around Ferelden. When the Alamarri clans united four hundred years
ago under the first king of Ferelden, the Avvars refused to join them. The
Avvars were too independent, proud, and stubborn to bow to any king. Their
raids on the lowlands led to many long and bitter wars, but they were unable
to stand against the forces of Ferelden. The Avvars were driven back to their
mountains, but no commander dared to confront them on their own territory.
Since then, a tense peace has existed with Ferelden.
Nowadays, the Avvars are quite isolated in the Cold Back Mountains.
They trade with the
Dwarves and some descend to the lowlands to work as mercenaries or
adventurers. Most people in Ferelden consider them savage barbarians, while
the Avvars see their old enemies as weak and corrupt. Thus, it is not a great
surprise that there are sporadic attacks coming from the Coldback, but the
Avvars
They learned to attack quickly and return to their territory before they could
suffer a retaliation.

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

Playing with an avvar
• Add 1 to your Strength. The avvars must be strong to survive in the
mountains.
• Choose one of the following focuses: COMMUNICATION (DEALING)
(WITH ANIMALS) or STRENGTH (CLIMBING).
• You are able to speak the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Snowy Adventurer',
    availableRaces: ['Human'],
    description: '''
Nevarra was once part of the Free Plains, and it still could have been,
were it not for the military prowess of the Pentaghast clan. A series of
strong rulers and brilliant commanders allowed Nevarra to expand and
become a powerful nation in its own right. This was solidified in the
Blessed Era, when Nevarra defeated Orlais in war and conquered the
mineral-rich hills to the west.
Despite Nevarra's military tradition, few thought this emerging nation could
defeat the empire and its
Famous chevaliers. The hills remain under Nevarran control, but are
troublesome territory. The Nevarrans levy heavy taxes on their new
subjects, and Orlais stirs up discontent.
The Nevarrans are proud of their heroic tradition, and this is celebrated
in statues throughout the country. Nevarra is famous for its dragon
hunters. Until the beginning of the current era, it was thought that they had
eradicated these beasts. The romanticism of these feats exerts a strong
influence on young people, and many seek adventures across Thedas.
They hope one day to be celebrated in songs and statues in their homeland.

Snowy Adventurer
2D6 BENEFIT
2 Communication +1
3-4 Focus: COMMUNICATION (LEADERSHIP)
5 Focus: PERCEPTION (TRACKING)
6 Focus: WILLPOWER (DISCIPLINE)
7-8 Strength +1
9 Focus: STRENGTH (JUMP)
10-11 Focus: CONSTITUTION (IN FORCE)
12 Constitution +1

Playing as a snowy adventurer
• Add 1 to your Willpower. It takes great inner strength to face the
challenges of Thedas.
• Choose one of the following focuses: STRENGTH ( MUSCLE POWER)
or WILLPOWER (COURAGE).
• You are able to speak and read Orlesian and the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Beresaad Qunari',
    availableRaces: ['Qunari'],
    description: '''
It is fair to say that the humans of Thedas have little understanding
of the Qunari. To outsiders, they appear as a diabolical race of giants
dedicated to conquest. It is often assumed that the Qunari live under a
military dictatorship. This is understandable, because it is their military
leader, the Arishok, who handles diplomacy with foreign nations.
However, the Qunari do not have a dedicated group of diplomats. Instead,
they have the beresaad, the vanguard of the Qunari people. The beresaad
are soldiers first and foremost, and they see the world from a military point
of view. They are entrusted with the task of entering foreign lands and
negotiating with humans, elves, and dwarves. Sometimes these are formal
diplomatic missions. In other cases, the arishok sends the beresaad to do
intelligence work or investigate specific aspects of foreign cultures.
Beresaad soldiers always have a mission, even if its nature isn't
apparent. If you choose this background, you must work with your master
to understand the orders that brought you to Ferelden. Beresaad soldiers
are sometimes absent for years, but at some point they must give a report.
This is something you'll have to deal with at some point.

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

Playing with a beresaad qunari
• Add 1 to your Strength. The Qunari are large.
• Choose one of the following focuses: CUNNING (QUN) or STRENGTH
(INTIMIDATION).
• You are able to speak and read Qunlat and the language of commerce.
• You are male. Qunari women do not join the army.
• Like all Qunari, you are susceptible to magic. You suffer a -1 penalty
on all ability checks to resist spells and other magical effects, such
as the powers of magic items.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Bourgeois of Free Plains',
    availableRaces: ['Human'],
    description: '''
Bourgeois of Free Plains
North of Ferelden, across the Waking Sea, lie the Free Plains. This
confederation of city-states is known as the breadbasket of Thedas, due to
its fertile lands and abundant crops. The Free Plains lack a central government,
and for the most part, the cities that comprise them are involved in small
disputes over trade, tariffs, and territory. However, when threatened by an
external power, the Plains unite and mobilize armies capable of rivaling those
of their neighbors. The main cities of the Free Plains are Ansburg, Hercynian,
Kirk's Wall, Markham, Ostwick, Starkhaven, and Tantervale.
The bourgeoisie are dynamic people. They are great merchants,
but also fierce defenders of their cities.
Some hone their martial skills to compete in the Grand Tournament, a
competition and fair that travels from city to city. Roughly every three years,
the Grand Tournament stops in one place for an entire year to hold a Weapons
Competition. People from all over Thedas travel to the Free Plains to watch or
compete in this legendary event.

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

Playing with a bourgeois from the Free Plains
• Add 1 to your Cunning. A sharp mind is necessary to succeed in the
Free Plains.
• Choose one of the following focuses: CUNNING (ASSESSMENT) or
COMMUNICATION (BAGGING).
• You are able to speak and read the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Converted Seheron',
    availableRaces: ['Human'],
    description: '''
Converted Seheron
Seheron is a jungle-dominated island north of the Tevinter Imperium.
It was part of the Imperium for many centuries, but the Qunari conquered it
in the Age of Steel. Since then, the Imperial Choir has launched countless
offensives against the Qunari on Seheron, and the fighting has been fierce.
When it was part of the Imperium, Seheron had a large population of
enslaved elves.
Many of these (and some humans as well) converted to Qun and enjoy a
much higher status as a result. If playing as a seheron convert, read about
Qunari beliefs on page 184. This background may also represent rivaini
converts, as Qun had considerable influence there.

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

Playing with a converted seheron
• Add 1 to your Willpower. Willpower is necessary.
to accept the demands of Qun.
• Choose one of the following focuses: CUNNING (QUN) or
WILLPOWER (DISCIPLINE).
• Choose your race: human or elf. Most of the
The Qun, converted into Seheron, is composed of elves, but some
humans also embrace it.
• You are able to speak and read Qunlat and the language of commerce.
If you are a Rivaini convert, you also speak and read Rivaini.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Fugitive Slave Elf',
    availableRaces: ['Elf'],
    description: '''
The elves were enslaved when the Tevinter Imperium conquered the
ancient kingdom of Arlathan. After suffering five hundred years of servitude,
Andraste helped to free the elves, and the rebellious slaves helped to defeat
Tevinter.
This was supposed to be the end of slavery in Thedas, but it wasn't. The
Tevinter Imperium slowly reverted to its old ways, and today slavery is
openly practiced there. In fact, in some alien territories, elves sell themselves
or their relatives to support their families. Tevinter slave hunters operate
secretly throughout Thedas, kidnapping elves and others and sending
them back to the Imperium for a handsome profit. Most who manage to
escape slavery flee Tevinter, as fugitives are not treated kindly. Some slave
owners go to extremes to recover their "property" (especially those who
know magic), even pursuing slaves into other nations. It is difficult for
fugitives to feel free with the threat of recapture hanging over their heads.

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

Playing as a runaway elf slave
• Add 1 to your Strength. Only the strong survive.
servitude in the Tevinter Empire.
• Choose one of the following focuses: PERCEPTION (HEARING) or
STRENGTH ( MUSCLE POWER).
• You are able to speak and read Tevinter and the language of commerce.
• Choose one of the following classes: warrior, rogue, or
wizard.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Urban Elf',
    availableRaces: ['Elf'],
    description: '''
Over two millennia ago, the elves and dwarves were the greatest
powers in Thedas. The elves ruled the land, and the dwarves,
everything beneath it. The elves spent centuries becoming...
They were masters of magic and the arts, and were said to be nearly
immortal. When humans arrived in Thedas, the elves aided them,
despite what they considered their rude and impatient behavior. The
elves were shocked when the diseases brought by humans began to
kill them. They were horrified to discover that mere proximity to humans
shortened their lifespan and made them mortal. They attempted to
isolate themselves from the rest of Thedas, but the then-rising Tevinter
Imperium attacked them with its legions and blood magic. The elven
kingdom of Arlathan fell, and the survivors spent the next five hundred
years as slaves of the Imperium.
When freedom arrived, it was brief. The new land of the elves, the
Vales, attempted to resurrect the lost culture of Arla-than. This included
worship of the ancient elven pantheon—something the Chorus did not
tolerate. The new religion declared a March
Enraged against the Vales, accusing the elves of blood magic and forbidden
rituals. For the second time, the elves lost their nation. Some of the survivors
became wanderers (see VALEAN ELF ), but the rest were absorbed by the
various human kingdoms. Here, the so-called urban elves still live, as second-
class citizens, generally working as servants and laborers. Few remember the
culture of their ancestors, even fewer know how to speak Elvish, and almost
none live longer than a human nowadays.
They live in segregated sections of cities, known as alien areas. Bitter
and oppressed, many turn to crime. These criminals only reinforce the
prejudice that most humans have towards urban elves.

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

Playing as an urban elf
• Add 1 to your Dexterity. The urban elves guard the
natural agility of their breed.
• Choose one of the following focuses: DEXTERITY (STEALTH)
or PERCEPTION (VISION).
• You are able to speak and read the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Valeano Elf',
    availableRaces: ['Elf'],
    description: '''
After five hundred years of slavery, the elves won their freedom
as part of a rebellion against the Tevinter Imperium. Meanwhile, the
freed humans of the south...
They seized the lands that had belonged to the Imperium, and the
human leader Andraste gifted the elves with a region in southern
Orlais. There they established the Vales, a new elven land to replace
the long-destroyed kingdom of Arlathan.
In the Valleys, elven culture was reborn. The elves returned to
worshiping their ancient pantheon, which ultimately led to their downfall.
The Chorus in the Orlesian Empire did not accept such heresy and
declared an Exalted March against the Vales. A second elven nation
was destroyed, and most of the survivors went to live in human lands,
becoming urban elves.
But the leaders of the Vales refused to bow to humans. Instead,
they chose a life of exile. These Valean families descend from some of
the oldest elven families, and they hold a strong sense of duty to their
people. They have taken upon themselves the responsibility of
preserving elven culture and knowledge—so that, when the day comes
that the elves once again have their nation, they can teach the ancient
ways to their urban brethren.
Meanwhile, they roam in finely adorned carriages they call "aravel."
Referred to as land ships by humans, the aravel are pulled by halla,
white deer native to Arlathan. The Valean elves travel in small groups
and do not stay in one place for long. Rumors say they have
rediscovered the secrets of elven magic, but no human has ever
witnessed it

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

Playing as a Valean elf
• Add 1 to your Willpower. The stubbornness of the Valean elves.
It's legendary.
• Choose one of the following focuses: DEXTERITY (BOWS) or
WILLPOWER (COURAGE).
• You are able to speak and read the language of commerce. You are able to
speak Elvish.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Orlesian Student',
    availableRaces: ['Human'],
    description: '''
The University of Orlais in Val Royeaux is a rare institution in war-torn
Thedas. While the Circles of Mages are centers of learning, they are focused
on magic. The university is a secular school where nobles from all over Thedas
enjoy the best education money can buy. Since the eldest sons tend to pursue
military careers, it is often the younger sons who go to the university. Thought
at the University is always freer than in the Choir, and this leads to occasional
conflicts with fundamentalists from the Choir.
Note: You can use this background to represent nobles from other
nations who come to the University of Orlais to study. Speaking and reading
Orlesian is a requirement, as most classes are taught in that language.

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

Playing with an Orlesian student
• Add 1 to your Cunning. Intelligence is valued at university.
• Choose one of the following focuses: COMMUNICATION (PERSUASION)
or CUNNING (RESEARCH).
• You are able to speak and read Orlesian and the language of commerce.
If you come from another nation, you also speak the language of that country
(if there is one).
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Orlesian Exile',
    availableRaces: ['Human'],
    description: '''
Orlais is the most powerful and cultured nation in Thedas. Empress
Celene I rules in the glorious city of Val Royeaux.
The Andraste Choir is also based in the city. Its
The leader, the Divine, rules from her throne in the Grand Cathedral, one of
the most impressive buildings in Thedas. In Orlais, secular and religious
power meet, and it is not always clear where one ends and the other begins.
However, despite the empire's power, Orlais has faced serious setbacks in
the last sixty years. First, it lost a war with Nevarra over valuable territory.
Then, the Orlesians were defeated in Ferelden, ending their occupation. The
situation remained tense for some years, but King Maric normalized relations
with Orlais, and the threat of renewed war disappeared.

Within Orlais, and Val Royeaux in particular, nobles play an endless
game of status and politics. Salon gossip can end a man's life as quickly as
a sword stroke. The volatile nature of factions and fashion can ruin a family
one year, only for it to return triumphant the next.
m
As in any game, there are losers, and sometimes the wisest course of action
is to leave Orlais, at least for a while. Some people are formally exiled for
real or alleged crimes, while others choose to wander Thedas until conditions
at court change. Such exiled Orlesians can be found anywhere in Thedas.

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

Playing with an Orlesian exile
• Add 1 to your Communication. Orlesians are skilled at
use of language.
• Choose one of the following focuses: COMMUNICATION (PERSUASION)
or ASTUTENESS ( CULTURAL KNOWLEDGE ).
• You are able to speak and read Orlesian and the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Free Man (Woman) Fereldenian (a)',
    availableRaces: ['Human'],
    description: '''
Ferelden, described in detail in CHAPTER 7, is a young kingdom,
founded by human barbarians four hundred years ago. The Alamarri tribes
had arrived in the region long before that, but they were so fragmented that
it took extraordinary events for them to unite and form Ferelden. Now it is
an emerging nation, hoping to become a great country.
The nobles rule Ferelden, and the artisans and priestesses have a
strong influence over them. However, the majority of the population is
composed of free men. As the name indicates, these are not slaves or serfs,
but men and women who enjoy freedom. They are soldiers, merchants,
farmers, and so on. Free men are not rich, but they are proud and
pragmatic. In Ferelden, an ambitious free man can rise socially, and many
have already made that climb.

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

Playing with a free Ferelden man
• Add 1 to your Constitution. The people of Ferelden des-
descends from robust barbarians.
• Choose one of the following focuses: CONSTITUTION (IN FORCE) or
WILLPOWER (COURAGE).
• You are able to speak and read the language of commerce — or,
What do you call it, the king's tongue?
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Circle Wizard',
    availableRaces: ['Human', 'Elf'],
    description: '''
In ancient times, the use of magic was forbidden outside the Tevinter
Empire, and those who practiced it were hunted.
This only worsened with the rise of the Chorus, as the new religion denounced
magic as corrupt and evil. Magic, of course, was also very useful, especially
in the fight against the spawn of darkness. This led to a compromise, in which
mages could legally practice magic—but only under the supervision of the
Chorus. Blood magic, the practice of the terrible malefi carum, remained
strictly forbidden.
During the Second Scourge, the mages proved their worth and helped
save humanity. This earned them some autonomy, and thus the first Circle of
Mages was born. Although there are still Templars of the Chorus positioned
in each tower of the Circle, the mages themselves police those gifted with
magical power. Mages of the Circle find humans and elves with magical talent
and take them away.
We are taken to the towers for training, teaching them how to protect
themselves against demonic possession. The practice of magic outside of a
Circle is a capital crime

Circle Wizard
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

Playing as a Circle mage
• Add 1 to your Magic. This represents training.
that you received from your Circle.
• Choose one of the following focuses: CUNNING (KNOWLEDGE)
ARCANE) or ASTUTENESS ( HISTORICAL KNOWLEDGE).
Choose your race: human or elf. Most of the
The mages of the Circle are human, but some elves join them.
to a Circle so as not to become apostates.
• You are able to speak and read both the language of commerce and the
language of your homeland, if they are different. You are able to
read in old television.
• Choose the mage class.
• Scroll twice through the benefits table and use the column
of your race (elf or human). If you get a value
Same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Rivaini Merchant',
    availableRaces: ['Human'],
    description: '''
Rivain is the nation northeast of Thedas that was once part of the
Tevinter Imperium. Although it survived two Scourges on its soil, Rivain was
conquered by the Qunari invasion in the Age of Steel. Three Exalted Marches
later, the Qunari were driven back to a single city, Kont-aar.
The Chorus then turned its forces to the Rivaini, for these people continued to
follow their ancient ways and honor their traditional seers. Nowadays, Rivain
is a center of trade, even with the Qunari. Where there is shipping there is
smuggling and piracy, of course, and sometimes the line between a merchant
and a smuggler is blurred. The Rivaini are accustomed to being treated as
inferiors, but they possess a spirit that no force in Thedas has been able to
break.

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

Playing with a Rivaini merchant
• Add 1 to your Dexterity. The hands of the rivaini are so
as quick as their tongues.
• Choose one of the following focuses: COMMUNICATION (SEDUCTION)
or DEXTERITY (ACROBATICS).
• You are able to speak and read Rivaini and the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Noble Fereldenian',
    availableRaces: ['Human'],
    description: '''
Nobility in Ferelden is hereditary, but not exclusive. It is possible for
commoners to become nobles through actions and services, which
contrasts sharply with nations like Orlais.
Perhaps the most famous example is Loghain Mac Tir, who rose from
nothing to become one of the teyrns of Ferelden.
The most common nobles in Ferelden are knights, heavy soldiers who
swear direct allegiance to a bann, arl, teyrn, or the king/queen. Many
young nobles, knowing they will not inherit a position unless an older
brother dies, turn to adventuring to gain a reputation.

Noble Fereldenian 2D6 BENEFIT
2 Constitution +1
3-4 Focus: Cunning (Heraldry)
5 Focus: COMMUNICATION (ETIQUETTE
6 Focus: DEXTERITY (RIDING)
7-8 Cunning +1
9 Focus: COMMUNICATION (LEADERSHIp
10-11 Focus: Cunning ( Historical Knowledge
12 Dexterity +1

Playing as a Fereldenian nobleman
• Add 1 to your Strength. Nobles in Ferelden must be
strongholds to protect their people.
• Choose one of the following focuses: CUNNING (KNOWLEDGE)
MILITARY) or FORCE (INTIMIDATION).
• You are able to speak and read the language of commerce — or,
What do you call it, the king's tongue?
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Noble Orlesian',
    availableRaces: ['Human'],
    description: '''
Nowhere in Thedas is a better place to be a noble than Orlais. There
they sit atop the social order, unchallenged by the commoners who rule.
Perhaps it is a blessing for the common people that the nobles spend most
of their time engaged in the Great Game—an endless battle for power,
prestige, and status among the nobility. Although
This sometimes leads to bloodshed, but the true battlefields of the Game
are the balls, the ballroom, and the court.
The nobles of Ferelden find all this ridiculous, but of course the Orlesians
think the Fereldenians are silly country bumpkins whose opinions are as
laughable as they are irrelevant.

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

Playing with an Orlesian nobleman
• Add 1 to your Communication. In Orlais, the only thing
Worse than being spoken ill of is not being spoken of at all.
• Choose one of the following focuses: COMMUNICATION (ETIQUETTE)
or FORCE (INTIMIDATION).
You are able to speak and read Orlesian and the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Orlesian Plebeian',
    availableRaces: ['Human'],
    description: '''
The commoners in Orlais lead a difficult life. The nobility rules, and the
chevaliers have the power of life and death over any commoner. The majority
of the population of Orlais consists of serfs—employees tied to estates, with
little or no social mobility. They spend their lives within a few kilometers of
where they were born and have little hope that their children will have better
lives than theirs. In the cities, there is an emerging middle class of merchants
and traders. They have more wealth and opportunity than the serfs, and many
travel within the empire and even beyond. The difference between even the
successful commoner and the opulent nobility is very evident to outsiders
and observers.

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

Playing with an Orlesian commoner
• Add 1 to your Dexterity. Life moves at a fast pace in Orlais.
• Choose one of the following focuses: DEXTERITY (FIGHTING) or
WILLPOWER (FAITH).
• You are able to speak and read Orlesian and the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Looter of the Awakened Sea',
    availableRaces: ['Human'],
    description: '''
The raiders of the Awakened Sea are pirates. Although there were
once many independent pirate chieftains operating in the Awakened Sea,
during the Exalted Marches against the Qunari, the nations of Thedas
needed naval support for the war. Pirate ships arrived together as the
Armada Felicisima and provided crucial support in the conflict. At the end
of the Exalted Marches, most people expected the Armada to disband, but
the pirates found their strength together and kept the raiders active. This is
not to say that the raiders do not fight each other, but any threat to them as
a whole is repelled with a violent and unified response.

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

Playing as a raider from the Awakened Sea
• Add 1 to your Dexterity. A sailor's life demands agility.
• Choose one of the following focuses: DEXTERITY (ACROBATICS) or
PERCEPTION (VISION).
• You can speak and read the language of commerce and one of the
following languages: Antivano, Orlesian, or Rivaini.
Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling

''',
  ),

  CharacterBackground(
    name: 'Wild chasind',
    availableRaces: ['Human'],
    description: '''
The Chasind are a barbarian people who live south of Ferel-den, in the
Korcari Wastes. Although on several occasions the Chasind have joined the
Avvars and the Alamarri to fight against the Tevinter Imperium, the
Fereldenians have more memories of them.
It is said that ages ago the Chasind conquered the Alamarri, the ancestors of
the modern Fereldenians, until they rebelled. Later, the legendary witch
Flemeth led an army of Chasind to Ferelden to avenge the bann who had
been her husband. Although Flemeth is said to have been killed on that
occasion, many claim that she and her daughters (the Witches of the Wastes)
still live among the Chasind.
Today, the Chasind are a more peaceful people, but many superstitions
surround them. They live in stilt houses and trade with the Fereldenians to
the south. Some Fereldenians still consider the Chasind a threat and fear the
day when a charismatic figure will unite them again.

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

Playing with a wild chasind
• Add 1 to your Dexterity. Chasind move as
Ghosts in the wastelands.
• Choose one of the following focuses: DEXTERITY (STEALTH)
or STRENGTH (SCALING).
• You are able to speak the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Survivor ander',
    availableRaces: ['Human'],
    description: '''
Anderfels is a nation in northwestern Thedas, far from Ferelden. It is
home to the Grey Wardens' headquarters, Weisshaupt Keep, and the only
nation in which the Wardens maintain significant political influence.
No region of Thedas paid a higher price for defeating the Scourges. Anderfels,
once part of the Tevinter Imperium, was the center of three Scourges, and its
steppes still...
They did not recover. The Scourges poisoned the land to such an extent that
the fields are still completely devoid of life. Furthermore, even with the defeat
of the old Scourges, the people of Ander could not rest in peace. Invasions
Darkspawn have been common there since the Divine Age. This has made
Anderfels a nation of survivors. You must be strong to become an adult there.
A surprising number of Anders choose to remain in this cruel environment,
but those who flee to other parts of Thedas are quite capable of taking care
of themselves.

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

Playing with a survivor ander
• Add 1 to your Constitution. Anders must be strong.
Choose one of the following focuses: CONSTITUTION (IN FORCE) or
STRENGTH (SCALING).
• You are able to speak and read the Ander language and the language of
business.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Tal-Vashoth',
    availableRaces: ['Qunari'],
    description: '''
The Qunari people follow a philosophy known as Qun.
Before adopting her, they were a barbaric and violent people.
The Qun transformed these barbarians into thinkers, though still warriors.
However, there are Qunari who reject the Qun. Some want to return to the
old ways, while others only want to live by their own rules. These rebels are
known as vashoth, or “the grays,” and must leave the Qunari lands before
they are re-educated or punished. Such exiles are no longer considered
part of the Qunari people. As a provocation, they call themselves Tal-
Vashoth, or “the true grays.” Many worship the ancient animistic gods of
their people and see themselves as the true heirs to their ancestors' legacy.
The Tal-Vashoth live in foreign lands and survive as best they can.
Many work as mercenaries, others become raiders, pirates, or even slaves.
Wandering groups of Tal-Vashoth are not uncommon in the north and pose
problems for Qunari and human communities.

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

Playing with a tal-vashoth
• Add 1 to your Strength. The Tal-Vashoth delight in
His physical superiority.
• Choose one of the following focuses: CONSTITUTION (IN FORCE) or
FORCE (INTIMIDATION).
• You are able to speak and read Qunlat and the language of commerce.
• You are susceptible to magic. You suffer a penalty.
-1 penalty on skill checks to resist spells and
other magical effects, such as the powers of magical items.
• Choose one of the following classes: warrior, rogue
or wizard.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling

''',
  ),

  CharacterBackground(
    name: 'Tevinter, Altus',
    availableRaces: ['Human'],
    description: '''
The Tevinter Imperium is one of the few places in Thedas where
mages are not under the control of the Chorus. In fact, this was one of the
causes of the Schism. Tevinter has its own Chorus, although it is a far less
powerful institution than the Chorus centered in Orlais. In ancient times, the
Imperium was ruled by magistrates, though it is said that their arrogance
led to the creation of the darkspawn and the Scourges. After Andraste freed
the enslaved elves and brought the Song of Light to the north, the mages
were in check for a time, but no longer. The Altus are the noble mages who
rule the Imperium.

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

Playing with an altus tevinter
• Add 1 to your Magic. The bloodlines of mages are cultivated in Tevinter,
and noble families are the strongest.
• Choose one of the following focuses: COMMUNICATION (LEADERSHIP)
or CUNNING ( ARCONE KNOWLEDGE).
• You are able to speak and read Tevinter and the language of commerce.
• Choose the mage class.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Tevinter, Laetan',
    availableRaces: ['Human'],
    description: '''
The altus are mages with the power and prestige of the old noble families
of Tevinter, but they are not the only magic users in the Imperium. The laetans
are mages from the mundane class (the soporati). Although they do not have
all the advantages of the altus, their magical powers still place them ahead of
most citizens of Tevinter. They are
Identified in their youth and trained to serve, some question the old ways
and embark on a life of adventure in other nations of Thedas. Outside the
Imperium, few understand the difference between the altus and the laetans.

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

Playing with a Laetan Tevinter
• Add 1 to your Cunning. Laetans must be clever to progress in Tevinter.
• Choose one of the following focuses: COMMUNICATION (DECEPTION)
or CUNNING ( ARCANA KNOWLEDGE).
• You are able to speak and read Tevinter and the language of commerce.
• Choose the mage class.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),

  CharacterBackground(
    name: 'Tevinter, Soporati',
    availableRaces: ['Human'],
    description: '''
Being a commoner in the Tevinter Imperium isn't as bad as in Orlais
—since slavery is still legal in the Imperium, slaves have the worst jobs.
The commoners of Tevinter, known as soporati, or more injuriously as
mundanes, work hard but benefit from the existence of a despised
underclass. Many soporati become soldiers, as the Imperium is always on
the verge of conflict with the Qunari in Seheron. Although they follow
Andraste and venerate the Imperial Choir, the emphasis on magic as a
positive force, sometimes even revered in prayers, can be shocking to
people from other parts of Thedas.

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

Playing with a soporati tevinter
• Add 1 to your Strength. The commoners of Tevinter retain the toughness
that helped build an empire.
• Choose one of the following focuses: CONSTITUTION (VIGOR) or
DEXTERITY (FIGHTING).
• You are able to speak and read Tevinter and the language of commerce.
• Choose one of the following classes: warrior or rogue.
• Roll twice on the benefits table. If you get
If the value is the same, repeat the scrolling.

''',
  ),
];
