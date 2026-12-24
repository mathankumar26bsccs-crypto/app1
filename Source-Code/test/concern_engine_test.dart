import 'package:flutter_test/flutter_test.dart';
import 'package:petfood_scanner/models/enums.dart';
import 'package:petfood_scanner/models/pet_profile.dart';
import 'package:petfood_scanner/services/concern_engine.dart';

void main() {
  group('ConcernEngine', () {
    test('flags xylitol for dogs but not cats', () {
      final dogMatches = ConcernEngine.analyze(
        ingredients: ['peanut butter', 'xylitol'],
        species: PetSpecies.dog,
      );
      expect(dogMatches.any((m) => m.ruleId == 'haz_xylitol'), isTrue);

      final catMatches = ConcernEngine.analyze(
        ingredients: ['peanut butter', 'xylitol'],
        species: PetSpecies.cat,
      );
      expect(catMatches.any((m) => m.ruleId == 'haz_xylitol'), isFalse);
    });

    test('flags propylene glycol for cats only', () {
      final catMatches = ConcernEngine.analyze(
        ingredients: ['salmon', 'propylene glycol'],
        species: PetSpecies.cat,
      );
      expect(
        catMatches.any((m) => m.ruleId == 'haz_propylene_glycol_cat'),
        isTrue,
      );

      final dogMatches = ConcernEngine.analyze(
        ingredients: ['salmon', 'propylene glycol'],
        species: PetSpecies.dog,
      );
      expect(
        dogMatches.any((m) => m.ruleId == 'haz_propylene_glycol_cat'),
        isFalse,
      );
    });

    test('does not flag benign nutrients like vitamin E or taurine', () {
      final matches = ConcernEngine.analyze(
        ingredients: [
          'deboned chicken',
          'mixed tocopherols',
          'vitamin E supplement',
          'taurine',
        ],
        species: PetSpecies.dog,
      );
      expect(matches, isEmpty);
    });

    test('highlights owner-reported sensitivities distinctly', () {
      final now = DateTime.now();
      final pet = PetProfile(
        id: 'pet1',
        name: 'Milo',
        species: PetSpecies.dog,
        lifeStage: LifeStage.adult,
        ownerSensitivities: const ['chicken'],
        createdAt: now,
        updatedAt: now,
      );
      final matches = ConcernEngine.analyze(
        ingredients: ['deboned chicken', 'brown rice'],
        activePet: pet,
      );
      expect(matches.length, 1);
      expect(matches.first.isOwnerReported, isTrue);
      expect(matches.first.category, ConcernCategory.ownerSensitivity);
    });
  });
}
