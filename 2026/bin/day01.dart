// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';

void main() {
  var rawInput = Utils.readToString("../inputs/day01.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = List<int>;

InputType parseInput(String input) {
  return input.splitNewLine().map((line) => int.parse(line)).toList();
}

String solvePart1(InputType input) {
  Map<int, int> counts = {};
  for (var number in input) {
    counts.increment(number);
  }
  var sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  var topThree = sorted.take(3).fold<int>(1, (sum, e) => sum * e.key);
  return topThree.toString();
}

String solvePart2(InputType input) {
  Map<int, int> counts = {};
  for (var number in input) {
    counts.increment(number);
  }
  var sorted = counts.entries.toList()
    ..sort((a, b) => a.value.compareTo(b.value));
  var bottomThree = sorted.take(3).fold<int>(1, (sum, e) => sum * e.key);
  return bottomThree.toString();
}
