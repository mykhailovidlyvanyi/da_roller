//lib/data/genders.dart

import 'package:da_roller/models/character/character_gender.dart';

const String maleGenderId = 'male';
const String femaleGenderId = 'female';
const String nonBinaryGenderId = 'non_binary';

const List<CharacterGender> genders = [
  CharacterGender(id: maleGenderId, nameId: 'gender.male.name'),
  CharacterGender(id: femaleGenderId, nameId: 'gender.female.name'),
  CharacterGender(id: nonBinaryGenderId, nameId: 'gender.non_binary.name'),
];

CharacterGender? findGender(String id) {
  for (final gender in genders) {
    if (gender.id == id) return gender;
  }

  return null;
}
