// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';
import 'package:utils/data_structures.dart';

void main() {
  var rawInput = Utils.readToString("../inputs/day22.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = (SparseGrid<bool>, Point);

InputType parseInput(String input) {
  var lines = input.splitNewLine();
  var grid = SparseGrid<bool>(false);
  for (var y = 0; y < lines.length; y++) {
    for (var x = 0; x < lines[y].length; x++) {
      if (lines[y][x] == '#') {
        grid.set(x, y, true);
      }
    }
  }
  return (grid, Point(lines[0].length ~/ 2, lines.length ~/ 2));
}

String solvePart1(InputType input) {
  var (grid, start) = input;
  var current = start;
  var direction = Point.up;
  var infections = 0;
  for (var i = 0; i < 10000; i++) {
    if (grid.get(current.x, current.y)) {
      direction = direction.rotateClockwise();
      grid.set(current.x, current.y, false);
    } else {
      direction = direction.rotateCounterClockwise();
      grid.set(current.x, current.y, true);
      infections++;
    }
    current += direction;
  }

  return infections.toString();
}

String solvePart2(InputType input) {
  return "";
}
