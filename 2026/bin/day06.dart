// ignore_for_file: dead_code

import 'package:utils/dart_utils.dart';
import 'package:utils/data_structures.dart' show Queue;
import 'package:utils/data_structures/grid.dart' show Grid;

void main() {
  var rawInput = Utils.readToString("../inputs/day06.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

typedef InputType = Map<int, Set<int>>;

InputType parseInput(String input) {
  final data = <int, Set<int>>{};
  for (var line in input.splitNewLine()) {
    var parts = line.split(RegExp(r'[-,]'));
    var numbers = parts.map((n) => int.parse(n)).toList();
    var key = numbers[0];
    var values = numbers.sublist(1).toSet();
    data.putIfAbsent(key, () => {}).addAll(values);
    for (var value in values) {
      data.putIfAbsent(value, () => {}).add(key);
    }
  }
  return data;
}

String solvePart1(InputType input) {
  final sideLength = input.values.count((s) => s.length == 3) ~/ 4;
  final corners = input.entries
      .where((entry) => entry.value.length == 2)
      .toList();
  final distFromFirstCorner = calculateDistances(
    input,
    corners.first,
    sideLength + 1,
  );
  final distFromSecondCorner = calculateDistances(
    input,
    corners[1],
    sideLength + 1,
  );
  final halfFromFirstCorner = distFromFirstCorner.entries
      .where((e) => e.value == sideLength + 1)
      .map((e) => e.key)
      .toSet();
  final halfFromSecondCorner = distFromSecondCorner.entries
      .where((e) => e.value == sideLength + 1)
      .map((e) => e.key)
      .toSet();
  return (halfFromFirstCorner.firstWhere(
    (e) => halfFromSecondCorner.contains(e),
  )).toString();
}

typedef KnownCoordinates = Map<int, Point>;

final KnownCoordinates DefaultKnown = {
  1: Point(47, 30),
  2: Point(29, 59),
  3: Point(56, 35),
};

String solvePart2(
  InputType input, [
  KnownCoordinates? known = null,
  int valueToFind = 2026,
]) {
  known ??= DefaultKnown;
  final grid = createGrid(input);
  final expectedOrientation = Orientation(known[1]!, known[2]!, known[3]!);
  orientGrid(grid, expectedOrientation);
  final diff = known[1]! - grid.pointOf(1)!;
  final targetPoint = grid.pointOf(valueToFind)! + diff;
  return "${targetPoint.x},${targetPoint.y}";
}

class Orientation {
  final Point ab;
  final Point bc;
  final Point ca;

  Orientation(Point one, Point two, Point three)
    : ab = one - two,
      bc = two - three,
      ca = three - one;
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Orientation &&
        other.ab == ab &&
        other.bc == bc &&
        other.ca == ca;
  }
}

void orientGrid(Grid<int> grid, Orientation expectedOrientation) {
  int step = 0;
  while (step < 8) {
    var actual = Orientation(
      grid.pointOf(1)!,
      grid.pointOf(2)!,
      grid.pointOf(3)!,
    );
    if (actual == expectedOrientation) return;
    step++;
    if (step == 3)
      flipGrid(grid);
    else
      rotateGrid(grid);
  }
  throw Exception("Failed to orient grid");
}

void flipGrid(Grid<int> grid) {
  final size = grid.width;
  for (var y = 0; y < size ~/ 2; y++) {
    for (var x = 0; x < size; x++) {
      final temp = grid.get(x, y);
      grid.set(x, y, grid.get(x, size - 1 - y));
      grid.set(x, size - 1 - y, temp);
    }
  }
}

void rotateGrid(Grid<int> grid) {
  final size = grid.width;
  for (var layer = 0; layer < size ~/ 2; layer++) {
    final last = size - 1 - layer;
    for (var x = layer; x < last; x++) {
      final offset = x - layer;
      final top = grid.get(x, layer);
      grid.set(x, layer, grid.get(layer, last - offset));
      grid.set(layer, last - offset, grid.get(last - offset, last));
      grid.set(last - offset, last, grid.get(last, x));
      grid.set(last, x, top);
    }
  }
}

Grid<int> createGrid(InputType input) {
  final sideLength = (input.values.count((s) => s.length == 3) ~/ 4) + 2;
  final grid = Grid<int>((x, y) => 0, sideLength, sideLength);
  placeEdges(grid, input);
  placeCenters(grid, input);
  return grid;
}

void placeEdges(Grid<int> grid, InputType input) {
  var corner = input.entries.firstWhere((entry) => entry.value.length == 2);
  List<int> edgesInOrder = [corner.key];
  var current = corner.value.first;
  while (current != edgesInOrder.first) {
    final next = input[current]!.firstWhere(
      (neighbor) =>
          neighbor != edgesInOrder.last && input[neighbor]!.length != 4,
    );
    edgesInOrder.add(current);
    current = next;
  }
  var direction = Point.up;
  var currentPos = Point(0, 0);
  var sideLength = edgesInOrder.length ~/ 4;
  for (int i = 0; i < edgesInOrder.length; i++) {
    // Rotate direction at the start of each side
    if (i % sideLength == 0) direction = direction.rotateClockwise();
    // Place the edge at the current position
    grid.setPoint(currentPos, edgesInOrder[i]);
    // Move to the next position
    currentPos += direction;
  }
}

void placeCenters(Grid<int> grid, InputType input) {
  var inners = input.entries.where((entry) => entry.value.length == 4).toList();
  for (int row = 1; row < grid.height - 1; row++) {
    for (int col = 1; col < grid.width - 1; col++) {
      var up = grid.get(col, row - 1);
      var left = grid.get(col - 1, row);
      final currentIndex = inners.indexWhere(
        (entry) => entry.value.contains(up) && entry.value.contains(left),
      );
      if (currentIndex != -1) {
        final currentEntry = inners[currentIndex];
        inners.removeAt(currentIndex);
        grid.setPoint(Point(col, row), currentEntry.key);
      }
    }
  }
}

Map<int, int> calculateDistances(
  InputType input,
  MapEntry<int, Set<int>> start,
  int maxDist,
) {
  final distances = <int, int>{};
  final queue = Queue<(int, int)>();
  distances[start.key] = 0;
  queue.push((start.key, 0));
  while (queue.isNotEmpty) {
    var (current, distance) = queue.pop();
    var newDistance = distance + 1;
    if (newDistance > maxDist) continue;
    for (var neighbor in input[current]!) {
      if (!distances.containsKey(neighbor)) {
        distances[neighbor] = newDistance;
        queue.push((neighbor, newDistance));
      }
    }
  }
  return distances;
}
