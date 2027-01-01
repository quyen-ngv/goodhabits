import 'package:companion/domain/models/pet.dart';
import 'package:companion/ui/features/onboarding/onboarding_answers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every answer has its own companion', () {
    final kinds = {
      for (final area in OnboardingArea.values) suggestCompanion([area]),
    };
    expect(kinds, hasLength(OnboardingArea.values.length));
  });

  test('the first thing picked decides', () {
    expect(
      suggestCompanion([OnboardingArea.learn, OnboardingArea.sleep]),
      CompanionKind.fox,
    );
    expect(
      suggestCompanion([OnboardingArea.sleep, OnboardingArea.learn]),
      CompanionKind.bear,
    );
  });

  test('without an answer there is still a companion', () {
    expect(suggestCompanion(const []), CompanionKind.pebble);
  });

  test('every companion has a name of its own', () {
    final names = CompanionKind.values.map(suggestedName).toSet();
    expect(names, hasLength(CompanionKind.values.length));
  });

  test('hours a day become whole days a year', () {
    expect(daysAYear(1), 15);
    expect(daysAYear(4), 61);
    expect(daysAYear(10), 152);
  });
}
