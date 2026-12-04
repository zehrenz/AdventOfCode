// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';

void main() {
  var rawInput = Utils.readToString("../inputs/day04.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = List<String>;

InputType parseInput(String input) {
  return input.splitNewLine();
}

String solvePart1(InputType input) {
  var totalCost = 0;
  for (var code in input) {
    totalCost += getShortestValidLength(code);
  }
  return totalCost.toString();
}

String solvePart2(InputType input) {
  final fullCode = input.join();
  final shortestValidLength = getShortestValidLength(fullCode);

  return shortestValidLength.toString();
}

int getShortestValidLength(String code) {
  for (var length = 1; length <= code.length; length++) {
    if (checkWithStringLength(code, length)) {
      return length;
    }
  }
  return code.length;
}

bool checkWithStringLength(String code, int length) {
  List<String?> testChars = List.generate(length, (_) => null);
  for (int i = 0; i < code.length; i += length) {
    for (int j = 0; j < length; j++) {
      if (i + j >= code.length) return true;
      var char = code[i + j];
      if (char == '?') continue;
      if (testChars[j] == null) {
        testChars[j] = char;
      } else if (testChars[j] != char) {
        return false;
      }
    }
  }
  return true;
}
