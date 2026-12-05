// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';
import 'package:utils/data_structures.dart' show Queue;

void main() {
  var rawInput = Utils.readToString("../inputs/day05.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = List<Opperation>;

InputType parseInput(String input) {
  final parts = input.split(RegExp(r'[\[\] ]+'));
  final middle = parts.sublist(1, parts.length - 1);
  return middle.map(parseOperation).toList();
}

Opperation parseOperation(String op) {
  if (op[0] == '*') return Multiply(op[1]);
  if (op[0] == '/') return Divide(op[1]);
  if (op[0] == 'o') return ToOctal();
  if (op[0] == 'b') return Backspace();
  if (op.length > 1 && op[1] == '-') {
    var parts = op.split('->');
    return Swap(parts[0], parts[1]);
  }
  var num = int.tryParse(op[0]);
  if (num != null) return Append(op[0]);
  throw ArgumentError('Unknown operation: ${op}');
}

String solvePart1(InputType input) {
  Set<int> results = {};
  for (var i = 0; i < input.length; i++) {
    for (var j = 0; j < input.length; j++) {
      for (var k = 0; k < input.length; k++) {
        results.add(getResultOfOperations(input[i], input[j], input[k]));
      }
    }
  }
  return results.sum().toString();
}

String solvePart2(InputType input) {
  Set<int> results = {0};
  Queue<int> queue = Queue()..push(0);
  while (queue.isNotEmpty) {
    final current = queue.pop();
    for (var op in input) {
      final next = op.applyWithBound(current);
      if (results.add(next)) queue.push(next);
    }
  }
  return results.sum().toString();
}

int getResultOfOperations(Opperation o1, Opperation o2, Opperation o3) {
  var result = o1.applyTo(0);
  result = o2.applyTo(result);
  result = o3.applyTo(result);
  return result;
}

abstract class Opperation {
  int applyTo(int input);
  int applyWithBound(int input) {
    final result = applyTo(input);
    if (result >= 10000) return input;
    return result;
  }
}

class Append extends Opperation {
  final int toAppend;
  Append(String S) : toAppend = int.parse(S);

  @override
  int applyTo(int input) {
    return (input * 10) + toAppend;
  }
}

class Multiply extends Opperation {
  final int toMultiply;
  Multiply(String S) : toMultiply = int.parse(S);

  @override
  int applyTo(int input) {
    if (input == 0) return 0;
    return input * toMultiply;
  }
}

class Divide extends Opperation {
  final int toDivide;
  Divide(String S) : toDivide = int.parse(S);

  @override
  int applyTo(int input) {
    if (input == 0) return 0;
    return input ~/ toDivide;
  }
}

class Swap extends Opperation {
  final String from;
  final String to;
  Swap(this.from, this.to);

  @override
  int applyTo(int input) {
    final inputStr = input.toString();
    return int.parse(inputStr.replaceAll(from, to));
  }
}

class ToOctal extends Opperation {
  @override
  int applyTo(int input) {
    return int.parse(input.toRadixString(8));
  }
}

class Backspace extends Opperation {
  @override
  int applyTo(int input) {
    return input ~/ 10;
  }
}
