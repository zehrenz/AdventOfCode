import '../bin/day21.dart' hide main;
import 'package:test/expect.dart';
import 'package:test/scaffolding.dart';

import 'package:utils/dart_utils.dart';

enum Part { ONE, TWO }

const String DAY = '21';
void main() {
  group('rotateGrid', () {
    test('rotates a 2x2 grid clockwise', () {
      expect(
        rotateGrid([
          ['1', '2'],
          ['3', '4'],
        ]),
        [
          ['3', '1'],
          ['4', '2'],
        ],
      );
    });

    test('rotates a 3x3 grid clockwise', () {
      expect(
        rotateGrid([
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ]),
        [
          ['7', '4', '1'],
          ['8', '5', '2'],
          ['9', '6', '3'],
        ],
      );
    });
  });

  if (DAY.isEmpty) {
    throw Exception("Please set the DAY constant to the day being tested.");
  }
  for (var (part, file, expected) in [(Part.ONE, 'A', "12")])
    group("Check sample input $file passes for part", () {
      late var input;
      setUp(() {
        input = parseInput(
          Utils.readToString('../test_inputs/day$DAY-$file.txt'),
        );
      });
      test(part == Part.ONE ? "1" : "2", () {
        if (part == Part.ONE)
          expect(solvePart1(input, 2), expected.toString());
        else
          expect(solvePart2(input), expected.toString());
      });
    });

  group("Check actual input passes for part", () {
    late var input;
    setUp(() {
      input = parseInput(Utils.readToString('../inputs/day$DAY.txt'));
    });
    const part1Answer = "123";
    const part2Answer = "1984683";
    test("1", () {
      expect(solvePart1(input), part1Answer);
    }, skip: part1Answer.isEmpty);
    test("2", () {
      expect(solvePart2(input), part2Answer);
    }, skip: part2Answer.isEmpty);
  });
}
