// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';

void main() {
  var rawInput = Utils.readToString("../inputs/day08.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = ({String seed, int start, int length});

InputType parseInput(String input) {
  var parts = input.splitNewLine();
  final seed = parts[0].substring(6);
  final start = int.parse(parts[1].substring(16));
  final length = int.parse(parts[2].substring(17));
  return (seed: seed, start: start, length: length);
}

String solvePart1(InputType input) {
  var result = '';
  var actualStart = input.start;
  for (int i = actualStart - 1; i < actualStart - 1 + input.length; i++) {
    var reducedIndex = reduceIndex(i, input.seed);
    // Do something with reducedIndex if needed
    result += input.seed[reducedIndex];
  }
  return result;
}

String solvePart2(InputType input) {
  var result = '';
  var actualStart = input.start + 100000000000000;
  for (int i = actualStart - 1; i < actualStart - 1 + input.length; i++) {
    var reducedIndex = reduceIndex(i, input.seed);
    // Do something with reducedIndex if needed
    result += input.seed[reducedIndex];
  }
  return result;
}

int reduceIndex(int index, String seed) {
  var relativeIndex = index;
  while (relativeIndex >= seed.length) {
    var (n, cumulativeLength) = findNAndSize(relativeIndex, seed.length);
    n--;
    var fromEnd = cumulativeLength - relativeIndex - 1;
    relativeIndex = n + fromEnd;
  }
  return relativeIndex;
}

(int, int) findNAndSize(int index, int startingLength) {
  var cumulativeLength = startingLength;
  var n = 0;
  while (cumulativeLength <= index) {
    n++;
    cumulativeLength += n;
  }
  return (n, cumulativeLength);
}
