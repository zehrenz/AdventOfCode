// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';
import 'package:utils/data_structures.dart' show Queue;
import 'package:utils/data_structures/sparse_grid.dart' show SparseGrid;

void main() {
  var rawInput = Utils.readToString("../inputs/day07.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

class Instruction {
  String key;
  Type type;
  Point point;
  String? other;
  String? second;

  Instruction({
    required this.key,
    required this.type,
    required this.point,
    this.other,
    this.second,
  });
  @override
  String toString() {
    return 'Instruction(key: $key, type: $type, point: $point, other: $other, second: $second)';
  }
}

typedef InputType = List<Instruction>;

enum Type { AT, DIFF, BETWEEN }

InputType parseInput(String input) {
  return input.splitNewLine().map((line) {
    final parts = line.splitWhitespace();
    switch (parts.length) {
      case 4:
        final ints = parts[3].split(',').map(int.parse).toList();
        return Instruction(
          key: parts[0],
          type: Type.AT,
          point: Point(ints[0], ints[1]),
        );
        break;
      case 5:
        final ints = parts[2].split(',').map(int.parse).toList();
        return Instruction(
          key: parts[0],
          type: Type.DIFF,
          point: Point(ints[0], ints[1]),
          other: parts[4],
        );
        break;
      case 6:
        return Instruction(
          key: parts[0],
          type: Type.BETWEEN,
          point: Point(0, 0),
          other: parts[3],
          second: parts[5],
        );
        break;
      default:
        throw Exception("Unexpected line format: $line");
    }
  }).toList();
}

String solvePart1(InputType input) {
  final entries = input;
  final positions = Map<String, Point>();
  // Initialize positions with AT instructions
  entries.where((e) => e.type == Type.AT).forEach((e) {
    positions[e.key] = e.point;
  });
  var queue = Queue<Instruction>();
  queue.pushAll(entries.where((e) => e.type == Type.DIFF));
  queue.pushAll(entries.where((e) => e.type == Type.BETWEEN));
  while (queue.isNotEmpty && !positions.containsKey("SHOVEL")) {
    final entry = queue.pop();
    if (!handleEntry(entry, positions)) {
      queue.push(entry);
    }
  }
  if (!positions.containsKey("SHOVEL")) {
    throw Exception("Could not determine position of SHOVEL");
  }
  final shovelPos = positions["SHOVEL"]!;
  return "${shovelPos.x},${shovelPos.y}";
}

String solvePart2(InputType input) {
  final entries = input;
  final positions = Map<String, Point>();
  // Initialize positions with AT instructions
  entries.where((e) => e.type == Type.AT).forEach((e) {
    positions[e.key] = e.point;
  });
  // Queue for processing DIFF and BETWEEN instructions
  var queue = Queue<Instruction>();
  queue.pushAll(entries.where((e) => e.type == Type.DIFF));
  queue.pushAll(entries.where((e) => e.type == Type.BETWEEN));
  // Until the queue is empty or we find X
  while (queue.isNotEmpty && !positions.containsKey("X")) {
    final entry = queue.pop();
    print("${queue.length} $entry");
    if (!handleEntry(entry, positions)) {
      queue.push(entry);
    } else {}
  }
  if (!positions.containsKey("X")) {
    throw Exception("Could not determine position of X");
  }
  final xPos = positions["X"]!;
  return "${xPos.x},${xPos.y}";
}

bool handleEntry(Instruction entry, Map<String, Point> positions) {
  switch (entry.type) {
    case Type.DIFF:
      return handleDiff(entry, positions);
    case Type.BETWEEN:
      return handleBetween(entry, positions);
    default:
      return false;
  }
}

bool handleDiff(Instruction entry, Map<String, Point> positions) {
  final a = entry.key;
  final b = entry.other!;
  if (positions.containsKey(b)) {
    positions[a] = positions[b]! + entry.point;
    return true;
  } else if (positions.containsKey(a)) {
    positions[b] = positions[a]! - entry.point;
    return true;
  } else {
    return false;
  }
}

bool handleBetween(Instruction entry, Map<String, Point> positions) {
  final a = entry.key;
  final b = entry.other!;
  final c = entry.second!;
  // if b and c, find a
  if (positions.containsKey(b) && positions.containsKey(c)) {
    positions[a] = (positions[b]! + positions[c]!) ~/ 2;
    return true;
  }
  // if a and c, find b
  else if (positions.containsKey(a) && positions.containsKey(c)) {
    final middlePos = positions[a]!;
    final secondPos = positions[c]!;
    final diff = secondPos - middlePos;
    positions[b] = middlePos - diff;
    return true;
  }
  // if a and b, find c
  else if (positions.containsKey(a) && positions.containsKey(b)) {
    final middlePos = positions[a]!;
    final otherPos = positions[b]!;
    final diff = middlePos - otherPos;
    positions[c] = middlePos + diff;
    return true;
  } else {
    return false;
  }
}
