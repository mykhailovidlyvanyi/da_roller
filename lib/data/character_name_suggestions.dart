//lib/data/character_name_suggestions.dart

class CharacterNameSuggestionGroup {
  final String title;
  final List<String> femaleNames;
  final List<String> maleNames;
  final Map<String, List<String>> additionalExamples;

  const CharacterNameSuggestionGroup({
    required this.title,
    this.femaleNames = const [],
    this.maleNames = const [],
    this.additionalExamples = const {},
  });
}

const _dwarf = CharacterNameSuggestionGroup(
  title: 'Dwarven names',
  femaleNames: [
    'Althild',
    'Branka',
    'Ethelwid',
    'Hildred',
    'Jarvia',
    'Orta',
    'Peada',
    'Sigge',
  ],
  maleNames: [
    'Eadrek',
    'Gorim',
    'Kerdik',
    'Legnar',
    'Oerik',
    'Oswulf',
    'Roshek',
    'Vengest',
    'Witred',
  ],
  additionalExamples: {
    'House names': [
      'Azagale',
      'Cadash',
      'Dunnharg',
      'Gundaar',
      'Korkill',
      'Kitrik',
      'Moratin',
      'Ortan',
      'Tethras',
      'Varen',
    ],
  },
);

const _elf = CharacterNameSuggestionGroup(
  title: 'Elven names',
  femaleNames: [
    'Adanna',
    'Ashalle',
    'Desta',
    'Elora',
    'Hanan',
    'Maram',
    'Lanaya',
    'Rinalla',
    'Shianni',
  ],
  maleNames: [
    'Athras',
    'Falos',
    'Harel',
    'Lindel',
    'Masarian',
    'Nethras',
    'Pellian',
    'Ralath',
    'Sarel',
    'Zathrian',
  ],
  additionalExamples: {
    'Valeano clan names': [
      'Alvar',
      'Brightmore',
      'Brunwyn',
      'Ellwood',
      'Fadrick',
      'Litwyn',
      'Redway',
      'Winbow',
      'Yonwyn',
    ],
  },
);

const _ander = CharacterNameSuggestionGroup(
  title: 'Ander names',
  femaleNames: [
    'Adelheide',
    'Anke',
    'Gunda',
    'Jana',
    'Korinne',
    'Marliss',
    'Narika',
    'Thea',
  ],
  maleNames: [
    'Axel',
    'Detlef',
    'Ewald',
    'Friedal',
    'Gerlach',
    'Janko',
    'Konrad',
    'Otwin',
    'Raimund',
    'Velker',
  ],
);

const _antivan = CharacterNameSuggestionGroup(
  title: 'Antivan names',
  femaleNames: [
    'Abele',
    'Chiara',
    'Donata',
    'Gemma',
    'Leonor',
    'Marisa',
    'Nives',
    'Piera',
    'Reyna',
    'Valeria',
  ],
  maleNames: [
    'Adan',
    'Basilio',
    'Dimas',
    'Gianni',
    'Ignacio',
    'Marzio',
    'Roldan',
    'Sabas',
    'Tore',
    'Zacaras',
  ],
);

const _chasind = CharacterNameSuggestionGroup(
  title: 'Chasind names',
  femaleNames: [
    'Ancret',
    'Branwayn',
    'Denore',
    'Gaenor',
    'Jocosa',
    'Lisotta',
    'Meryld',
    'Tiriel',
    'Vanora',
    'Yismay',
  ],
  maleNames: [
    'Aleyn',
    'Cenayn',
    'Drystan',
    'Gawne',
    'Helayn',
    'Jasce',
    'Neel',
    'Ronayn',
    'Tygell',
    'Walgan',
  ],
);

const _ferelden = CharacterNameSuggestionGroup(
  title: 'Fereldenian names',
  femaleNames: ['Anora', 'Brianne', 'Leandra', 'Meghan', 'Moira', 'Sarah'],
  maleNames: [
    'Adam',
    'Alistair',
    'Edward',
    'Garrick',
    'Landon',
    'Marden',
    'Robert',
    'Richard',
  ],
);

const _rivaini = CharacterNameSuggestionGroup(
  title: 'Rivaini names',
  femaleNames: ['Carmen', 'Daniela', 'Isabela', 'Lucia', 'Nina', 'Sol'],
  maleNames: ['Alano', 'Amador', 'Felipe', 'Gil', 'Lalo', 'Rafe', 'Ruy'],
);

const _freeMarches = CharacterNameSuggestionGroup(
  title: 'Free Marches names',
  femaleNames: [
    'Aida',
    'Becca',
    'Erie',
    'Gwyneth',
    'Hilde',
    'Lilla',
    'Mildred',
    'Tetwin',
    'Wilhelmina',
  ],
  maleNames: ['Aidan', 'Burgess', 'Cedric', 'Orsino', 'Paul', 'Sebastian'],
);

const _nevarran = CharacterNameSuggestionGroup(
  title: 'Nevarran names',
  femaleNames: [
    'Ada',
    'Cassandra',
    'Emmeline',
    'Forsythia',
    'Gabriele',
    'Klara',
    'Rosamund',
  ],
  maleNames: ['Almeric', 'Aurelian', 'Caspar', 'Leonid', 'Matthias', 'Typhon'],
);

const _orlesian = CharacterNameSuggestionGroup(
  title: 'Orlesian names',
  femaleNames: [
    'Aline',
    'Carrine',
    'Elodie',
    'Evette',
    'Josette',
    'Manon',
    'Perrine',
    'Roselle',
    'Solange',
    'Violette',
  ],
  maleNames: [
    'Bastien',
    'Fulbert',
    'Ghyslain',
    'Guy',
    'Justien',
    'Lazare',
    'Michel',
    'Pierre',
    'Urbain',
  ],
  additionalExamples: {
    'Surnames': [
      'Azoulet',
      'Belal',
      'Chavel',
      'Gautron',
      'Mellerin',
      'Pallier',
      'Richomme',
      'Trillaud',
      'Vedel',
    ],
  },
);

const _tevinter = CharacterNameSuggestionGroup(
  title: 'Tevinter names',
  femaleNames: ['Calpernia', 'Claudia', 'Julia', 'Livia', 'Murcia', 'Severina'],
  maleNames: [
    'Almadrius',
    'Amatus',
    'Darinius',
    'Dorian',
    'Florian',
    'Tarsian',
  ],
);

const _avvar = CharacterNameSuggestionGroup(
  title: 'Avvar names',
  femaleNames: [
    'Agnes',
    'Anja',
    'Astrid',
    'Dagmar',
    'Lilja',
    'Sigrid',
    'Svarah',
  ],
  maleNames: ['Amund', 'Arne', 'Bertil', 'Dietmar', 'Gurd', 'Helsdim', 'Olaf'],
  additionalExamples: {
    'Clan / hold names': [
      'Forte do Urso-de-Pedra',
      'Forte Wyvern',
      'Forte do Leão-Vermelho',
      'Forte da Garra-da-Águia',
    ],
    'Legend-marks': [
      'Machado-Brilhoso',
      'Cabelo-de-Sol',
      'Primeiro-Degelo',
      'Invocador-de-Estrela',
      'Cai-Pena',
    ],
    'Binome examples': [
      'Janesdotten',
      'Use -sen for a son and -dotten for a daughter',
    ],
  },
);

const _beresaad = CharacterNameSuggestionGroup(
  title: 'Beresaad military ranks',
  additionalExamples: {
    'Examples': ['Ashaad', 'Karasaad', 'Karashok', 'Karasten', 'Sten'],
  },
);

const _talVashoth = CharacterNameSuggestionGroup(
  title: 'Tal-Vashoth names',
  additionalExamples: {
    'Examples': [
      'Aban',
      'Dathras',
      'Hissra',
      'Issala',
      'Kadan',
      'Kata',
      'Marass',
      'Sataa',
      'Shok',
      'Taam-kas',
    ],
  },
);

/// Returns naming examples based on the selected race and background.
///
/// The race determines the default naming convention.
/// A culturally specific background can override that convention.
List<CharacterNameSuggestionGroup> getCharacterNameSuggestions({
  required String race,
  required String backgroundId,
}) {
  switch (race) {
    case 'Dwarf':
      return [_dwarf];

    case 'Elf':
      switch (backgroundId) {
        case 'city_elf':
          return [_ferelden];
        case 'dalish_elf':
          return [_elf];
        case 'seheron_convert':
          return [_tevinter, _talVashoth];
        default:
          return [_elf];
      }

    case 'Qunari':
      switch (backgroundId) {
        case 'beresaad_qunari':
          return [_beresaad];
        case 'tal_vashoth':
          return [_talVashoth];
        default:
          return [_beresaad, _talVashoth];
      }

    case 'Human':
      switch (backgroundId) {
        case 'antivan_wanderer':
          return [_antivan];
        case 'fereldan_artisan':
        case 'fereldan_freeman':
        case 'fereldan_noble':
          return [_ferelden];
        case 'avvar':
          return [_avvar];
        case 'nevarran_adventurer':
          return [_nevarran];
        case 'free_marcher_burgher':
          return [_freeMarches];
        case 'orlesian_scholar':
        case 'orlesian_exile':
        case 'orlesian_noble':
        case 'orlesian_commoner':
          return [_orlesian];
        case 'rivaini_merchant':
          return [_rivaini];
        case 'awakening_sea_reaver':
          return [_freeMarches, _rivaini];
        case 'chasind_wildling':
          return [_chasind];
        case 'ander_survivor':
          return [_ander];
        case 'tevinter_altus':
        case 'tevinter_laetan':
        case 'tevinter_soporati':
          return [_tevinter];
        case 'seheron_convert':
          return [_tevinter, _talVashoth];
        default:
          return [_ferelden, _freeMarches];
      }

    default:
      return [];
  }
}
