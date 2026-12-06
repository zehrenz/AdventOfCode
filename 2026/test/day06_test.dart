import '../bin/day06.dart' hide main;
import 'package:test/expect.dart';
import 'package:test/scaffolding.dart';

import 'package:utils/dart_utils.dart';
import 'package:utils/data_structures/grid.dart' show Grid;

enum Part { ONE, TWO }

const String DAY = '06';
KnownCoordinates exampleKnown = {
  1: Point(11, 20),
  2: Point(10, 22),
  3: Point(12, 20),
};
void main() {
  test('rotates grids clockwise', () {
    final odd = Grid<int>.fromArrays([
      [1, 2, 3],
      [4, 5, 6],
      [7, 8, 9],
    ]);
    rotateGrid(odd);
    expect(odd.toList(), [7, 4, 1, 8, 5, 2, 9, 6, 3]);
    for (var i = 0; i < 3; i++) {
      rotateGrid(odd);
    }
    expect(odd.toList(), [1, 2, 3, 4, 5, 6, 7, 8, 9]);
  });

  if (DAY.isEmpty) {
    throw Exception("Please set the DAY constant to the day being tested.");
  }
  for (var (part, file, expected) in [
    (Part.ONE, 'A', "6"),
    (Part.TWO, 'A', "12,22"),
  ])
    group("Check sample input $file passes for part", () {
      late var input;
      setUp(() {
        input = parseInput(
          Utils.readToString('../test_inputs/day$DAY-$file.txt'),
        );
      });
      test(part == Part.ONE ? "1" : "2", () {
        if (part == Part.ONE)
          expect(solvePart1(input), expected.toString());
        else
          expect(solvePart2(input, exampleKnown, 7), expected.toString());
      });
    });

  group("Check actual input passes for part", () {
    late var input;
    setUp(() {
      input = parseInput(Utils.readToString('../inputs/day$DAY.txt'));
    });
    const part1Answer = "1480";
    const part2Answer = "38,37";
    test("1", () {
      expect(solvePart1(input), part1Answer);
    }, skip: part1Answer.isEmpty);
    test("2", () {
      expect(solvePart2(input), part2Answer);
    }, skip: part2Answer.isEmpty);
  });
}
