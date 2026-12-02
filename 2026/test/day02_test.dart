import '../bin/day02.dart' hide main;
import 'package:test/expect.dart';
import 'package:test/scaffolding.dart';

import 'package:utils/dart_utils.dart';

enum Part { ONE, TWO }

const String DAY = '02';
void main() {
  if (DAY.isEmpty) {
    throw Exception("Please set the DAY constant to the day being tested.");
  }
  for (var (part, file, expected) in [
    (Part.ONE, 'A', "30"),
    (Part.TWO, 'B', "103"),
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
          expect(solvePart2(input), expected.toString());
      });
    });

  group("Check part 1 sample inputs", () {
    for (var (input, expected) in [
      ("obbvb", "16"),
      ("roygbv", "11"),
      ("vbgyor", "30"),
      ("vvvvvv", "35"),
    ]) {
      test("Input $input", () {
        expect(solvePart1(input), expected);
      });
    }
  });

  group("Check part 2 sample inputs", () {
    for (var (input, expected) in [
      ("rybryb", "32"),
      ("vrvbvg", "33"),
      ("groovyyoyo", "55"),
      ("roygbvroygbvroygbv", "103"),
    ]) {
      test("Input $input", () {
        expect(solvePart2(input), expected);
      });
    }
  });

  group("Check actual input passes for part", () {
    late var input;
    setUp(() {
      input = parseInput(Utils.readToString('../inputs/day$DAY.txt'));
    });
    const part1Answer = "3880";
    const part2Answer = "6391";
    test("1", () {
      expect(solvePart1(input), part1Answer);
    }, skip: part1Answer.isEmpty);
    test("2", () {
      expect(solvePart2(input), part2Answer);
    }, skip: part2Answer.isEmpty);
  });
}
