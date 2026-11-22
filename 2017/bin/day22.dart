// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';
import 'package:utils/data_structures.dart';

void main() {
  var rawInput = Utils.readToString("../inputs/day22.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

enum State { CLEAN, WEAKENED, INFECTED, FLAGGED }

typedef InputType = (SparseGrid<State>, Point);

InputType parseInput(String input) {
  var lines = input.splitNewLine();
  var grid = SparseGrid<State>(State.CLEAN);
  for (var y = 0; y < lines.length; y++) {
    for (var x = 0; x < lines[y].length; x++) {
      if (lines[y][x] == '#') {
        grid.set(x, y, State.INFECTED);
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
    if (grid.get(current.x, current.y) == State.INFECTED) {
      direction = direction.rotateClockwise();
      grid.set(current.x, current.y, State.CLEAN);
    } else {
      direction = direction.rotateCounterClockwise();
      grid.set(current.x, current.y, State.INFECTED);
      infections++;
    }
    current += direction;
  }

  return infections.toString();
}

String solvePart2(InputType input) {
  var (grid, start) = input;
  var current = start;
  var direction = Point.up;
  var infections = 0;
  for (var i = 0; i < 10000000; i++) {
    switch (grid.get(current.x, current.y)) {
      case State.CLEAN:
        direction = direction.rotateCounterClockwise();
        grid.set(current.x, current.y, State.WEAKENED);
        break;
      case State.WEAKENED:
        // Do not turn
        grid.set(current.x, current.y, State.INFECTED);
        infections++;
        break;
      case State.INFECTED:
        direction = direction.rotateClockwise();
        grid.set(current.x, current.y, State.FLAGGED);
        break;
      case State.FLAGGED:
        direction = direction * -1;
        grid.set(current.x, current.y, State.CLEAN);
        break;
    }
    current += direction;
  }

  return infections.toString();
}
