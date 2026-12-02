// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';

void main() {
  var rawInput = Utils.readToString("../inputs/day02.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = String;

InputType parseInput(String input) {
  return input;
}

const String COLORS = "roygbv";
String solvePart1(InputType input) {
  int dist = 0;
  for (final c in input.characters) {
    var inSix = dist % 6;
    var newInSix = COLORS.indexOf(c);
    dist += distToNext(inSix, newInSix);
  }
  return dist.toString();
}

String solvePart2(InputType input) {
  Map<String, int> colorCount = {};
  for (final c in input.characters) {
    colorCount.increment(c);
  }
  int dist = 0;
  int currentChar = 0;
  if (colorCount[COLORS[0]] != null) dist += 6 * colorCount[COLORS[0]]!;
  for (int i = COLORS.length - 1; i > 0; i--) {
    var nextChar = i;
    var charCount = colorCount[COLORS[nextChar]];
    if (charCount != null && charCount > 0) {
      dist += 6 * (charCount - 1);
      dist += distToNext(currentChar, nextChar);
      currentChar = nextChar;
    }
  }
  return dist.toString();
}

// Uses 1 indexing
int distToNext(int currCharIndex, int nextCharIndex) {
  if (currCharIndex < nextCharIndex) {
    return nextCharIndex - currCharIndex;
  } else {
    return 6 - (currCharIndex - nextCharIndex);
  }
}
