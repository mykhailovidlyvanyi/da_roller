//lib/models/character/home_county.dart

enum HomeCounty {
  orzammar,
  antiva,
  tevinterImperium,
  anderfels,
  rivain,
  dales,
  orlesianEmpire,
  parVollen,
  seheron,
  ferelden,
  nevarra,
  freeMarchesKirkwall,
  freeMarchesStarkhaven,
  freeMarchesTantervale,
  freeMarchesWycome,
  freeMarchesOstwick,
  freeMarchesAnsburg,
  freeMarchesMarkham,
  freeMarchesHasmal,
  freeMarchesHercinia,
  freeMarchesKaiten;

  String get id => switch (this) {
    HomeCounty.orzammar => 'orzammar',
    HomeCounty.antiva => 'antiva',
    HomeCounty.tevinterImperium => 'the_tevinter_imperium',
    HomeCounty.anderfels => 'the_anderfels',
    HomeCounty.rivain => 'rivain',
    HomeCounty.dales => 'dales',
    HomeCounty.orlesianEmpire => 'the_orlesian_empire',
    HomeCounty.parVollen => 'par_vollen',
    HomeCounty.seheron => 'seheron',
    HomeCounty.ferelden => 'ferelden',
    HomeCounty.nevarra => 'nevarra',
    HomeCounty.freeMarchesKirkwall => 'the_free_marches_kirkwall',
    HomeCounty.freeMarchesStarkhaven => 'the_free_marches_starkhaven',
    HomeCounty.freeMarchesTantervale => 'the_free_marches_tantervale',
    HomeCounty.freeMarchesWycome => 'the_free_marches_wycome',
    HomeCounty.freeMarchesOstwick => 'the_free_marches_ostwick',
    HomeCounty.freeMarchesAnsburg => 'the_free_marches_ansburg',
    HomeCounty.freeMarchesMarkham => 'the_free_marches_markham',
    HomeCounty.freeMarchesHasmal => 'the_free_marches_hasmal',
    HomeCounty.freeMarchesHercinia => 'the_free_marches_hercinia',
    HomeCounty.freeMarchesKaiten => 'the_free_marches_kaiten',
  };

  String get translationKey => 'home_county.$id.name';

  String get additionalLanguageId => switch (this) {
    HomeCounty.orzammar => 'dwarven',
    HomeCounty.antiva => 'antivan',
    HomeCounty.tevinterImperium => 'tevinter',
    HomeCounty.anderfels => 'ander',
    HomeCounty.rivain => 'rivaini',
    HomeCounty.dales => 'elven',
    HomeCounty.orlesianEmpire => 'orlesian',
    HomeCounty.parVollen || HomeCounty.seheron => 'qunlat',
    HomeCounty.ferelden ||
    HomeCounty.nevarra ||
    HomeCounty.freeMarchesKirkwall ||
    HomeCounty.freeMarchesStarkhaven ||
    HomeCounty.freeMarchesTantervale ||
    HomeCounty.freeMarchesWycome ||
    HomeCounty.freeMarchesOstwick ||
    HomeCounty.freeMarchesAnsburg ||
    HomeCounty.freeMarchesMarkham ||
    HomeCounty.freeMarchesHasmal ||
    HomeCounty.freeMarchesHercinia ||
    HomeCounty.freeMarchesKaiten => 'trade_tongue',
  };
}
