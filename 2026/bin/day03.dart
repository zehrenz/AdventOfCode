// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';
import 'package:utils/data_structures.dart' show SparseGrid;

void main() {
  var rawInput = Utils.readToString("../inputs/day03.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = SparseGrid<bool>;

InputType parseInput(String input) {
  SparseGrid<bool> grid = SparseGrid(false);
  for (var (y, line) in input.splitNewLine().indexed) {
    for (var (x, char) in line.characters.indexed) {
      if (char == '#') grid.set(x, y, true);
    }
  }
  print(grid.entries().length);
  return grid;
}

String solvePart1(InputType input) {
  int squares = 0;
  for (var topLeft in input.entries()) {
    for (var topRight in input.entries()) {
      if (topLeft.y != topRight.y) continue;
      if (topLeft.x >= topRight.x) continue;
      var sideLenght = topRight.x - topLeft.x;
      if (input.get(topLeft.x, topLeft.y + sideLenght) &&
          input.get(topRight.x, topRight.y + sideLenght)) {
        squares++;
      }
    }
  }
  return squares.toString();
}

String solvePart2(InputType input) {
  int squares = 0;
  for (var topLeft in input.entries()) {
    for (var topRight in input.entries()) {
      if (topLeft.y > topRight.y) continue;
      if (topLeft.x >= topRight.x) continue;
      var xDiff = topRight.x - topLeft.x;
      var yDiff = topRight.y - topLeft.y;
      if (input.get(topLeft.x + yDiff, topLeft.y - xDiff) &&
          input.get(topRight.x + yDiff, topRight.y - xDiff)) {
        squares++;
      }
    }
  }
  return squares.toString();
}
