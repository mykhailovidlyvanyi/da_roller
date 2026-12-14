//lib/models/character/character_info.dart

import 'dart:typed_data';

import 'package:da_roller/models/character/home_county.dart';

class CharacterInfo {
  final String name;
  final String backgroundId;
  final HomeCounty? homeCounty;
  final String additionalBenefit;
  final String characterClassId;
  final String backgroundBonusAttribute;
  final String backgroundBonusFocus;
  final String backgroundCaste;
  final List<String> backgroundBonusLanguages;
  final String age;
  final String gender;
  final String weight;
  final String height;
  final String appearance;
  final String experience;
  final Uint8List? avatarBytes;
  final String race;
  final String goals;
  final String relationships;

  // Free notes of the player: events, names, debts, promises.
  final String notes;
  final bool isGreyWarden;
  final bool isTranquil;

  const CharacterInfo({
    this.name = '',
    this.backgroundId = '',
    this.homeCounty,
    this.additionalBenefit = '',
    this.characterClassId = '',
    this.backgroundBonusAttribute = '',
    this.backgroundBonusFocus = '',
    this.backgroundCaste = '',
    this.backgroundBonusLanguages = const [],
    this.age = '',
    this.gender = '',
    this.weight = '',
    this.height = '',
    this.appearance = '',
    this.experience = '',
    this.avatarBytes,
    this.race = '',
    this.goals = '',
    this.relationships = '',
    this.notes = '',
    this.isGreyWarden = false,
    this.isTranquil = false,
  });

  bool get isMage => characterClassId == 'mage';

  CharacterInfo copyWith({
    String? name,
    String? backgroundId,
    HomeCounty? homeCounty,
    bool clearHomeCounty = false,
    String? additionalBenefit,
    String? characterClassId,
    String? backgroundBonusAttribute,
    String? backgroundBonusFocus,
    String? backgroundCaste,
    List<String>? backgroundBonusLanguages,
    String? age,
    String? gender,
    String? weight,
    String? height,
    String? appearance,
    String? experience,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
    String? race,
    String? goals,
    String? relationships,
    String? notes,
    bool? isGreyWarden,
    bool? isTranquil,
  }) {
    return CharacterInfo(
      name: name ?? this.name,
      backgroundId: backgroundId ?? this.backgroundId,
      homeCounty: clearHomeCounty ? null : homeCounty ?? this.homeCounty,
      additionalBenefit: additionalBenefit ?? this.additionalBenefit,
      characterClassId: characterClassId ?? this.characterClassId,
      backgroundBonusAttribute:
          backgroundBonusAttribute ?? this.backgroundBonusAttribute,
      backgroundBonusFocus: backgroundBonusFocus ?? this.backgroundBonusFocus,
      backgroundCaste: backgroundCaste ?? this.backgroundCaste,
      backgroundBonusLanguages:
          backgroundBonusLanguages ?? this.backgroundBonusLanguages,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      appearance: appearance ?? this.appearance,
      experience: experience ?? this.experience,
      avatarBytes: clearAvatar ? null : avatarBytes ?? this.avatarBytes,
      race: race ?? this.race,
      goals: goals ?? this.goals,
      relationships: relationships ?? this.relationships,
      notes: notes ?? this.notes,
      isGreyWarden: isGreyWarden ?? this.isGreyWarden,
      isTranquil: isTranquil ?? this.isTranquil,
    );
  }
}
