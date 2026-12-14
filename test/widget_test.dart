import 'package:flutter_test/flutter_test.dart';
import 'package:uniguide/data/catalog.dart';
import 'package:uniguide/data/engine.dart';
import 'package:uniguide/data/models.dart';

void main() {
  test('catalogue exposes seeded universities, programmes and tests', () {
    expect(Catalog.universities.length, greaterThan(0));
    expect(Catalog.programs.length, greaterThan(0));
    expect(Catalog.tests.length, greaterThan(0));
    expect(Catalog.formulas, isNotEmpty);
  });

  test('merit engine computes a weighted aggregate', () {
    final program = Catalog.program('nust-cs');
    final result = MeritEngine.evaluate(
      program,
      MeritInput(
        background: 'Pre-Engineering',
        testId: 'net',
        matricO: '1040',
        matricT: '1100',
        interO: '990',
        interT: '1100',
        testO: '170',
        testT: '200',
      ),
    );
    expect(result.errors, isEmpty);
    expect(result.aggregate, isNotNull);
    expect(result.aggregate!, greaterThan(70));
  });

  test('merit engine rejects marks above the total', () {
    final result = MeritEngine.evaluate(
      Catalog.program('nust-cs'),
      MeritInput(
        background: 'Pre-Engineering',
        testId: 'net',
        matricO: '1200',
        matricT: '1100',
        interO: '990',
        interT: '1100',
        testO: '170',
        testT: '200',
      ),
    );
    expect(result.errors, isNotEmpty);
    expect(result.aggregate, isNull);
  });
}
