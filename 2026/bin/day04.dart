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
  for (int l = 0; l < code.length; l++) {
    String? check = code[l] == '?' ? null : code[l];
    for (int i = l + length; i < code.length; i += length) {
      String next = code[i];
      if (next == '?') continue;
      if (check == null) {
        check = next;
      } else if (check != next) {
        return false;
      }
    }
  }
  return true;
}
