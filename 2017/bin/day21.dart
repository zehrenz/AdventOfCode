// ignore_for_file: dead_code

import 'dart:math';

import 'package:utils/dart_utils.dart';

void main() {
  var rawInput = Utils.readToString("../inputs/day21.txt");
  Utils.runWithTiming(parseInput, solvePart1, solvePart2, rawInput);
}

// Maps each rule pattern hash to its output grid.
typedef InputType = Map<int, Map<int, List<List<String>>>>;

InputType parseInput(String input) {
  final rules = <int, Map<int, List<List<String>>>>{};
  for (final line in input.splitNewLine()) {
    final parts = line.split(' => ');
    final pattern = parts[0].split('/').map((row) => row.characters).toList();
    final output = parts[1].split('/').map((row) => row.characters).toList();
    for (final hash in getAllHashesForGrid(pattern)) {
      rules[pattern.length] ??= {};
      if (rules[pattern.length]!.containsKey(hash)) {
        throw Exception(
          'Invalid input: duplicate rule for hash $hash in pattern ${parts[0]} => ${parts[1]}',
        );
      }
      rules[pattern.length]![hash] = output;
    }
  }
  return rules;
}

List<int> getAllHashesForGrid(List<List<String>> grid) {
  final hashes = <int>{};
  var current = grid;
  for (int i = 0; i < 4; i++) {
    hashes.add(getGridHash(current));
    hashes.add(getGridHash(flipGrid(current)));
    current = rotateGrid(current);
  }
  return hashes.toList();
}

int getGridHash(List<List<String>> grid) {
  int hash = 0;
  for (int r = 0; r < grid.length; r++) {
    for (int c = 0; c < grid[r].length; c++) {
      hash = hash * 2 + (grid[r][c] == '#' ? 1 : 0);
    }
  }
  return hash;
}

// Rotates a square grid 90 degrees clockwise.
List<List<String>> rotateGrid(List<List<String>> grid) {
  return List.generate(
    grid.length,
    (r) => List.generate(grid.length, (c) => grid[grid.length - 1 - c][r]),
  );
}

// Flips a grid vertically.
List<List<String>> flipGrid(List<List<String>> grid) {
  return grid.reversed.toList();
}

final initialGrid = [
  ['.', '#', '.'],
  ['.', '.', '#'],
  ['#', '#', '#'],
];

String solvePart1(InputType input, [int iterations = 5]) {
  var grid = initialGrid;
  for (int i = 0; i < iterations; i++) {
    final blockSize = grid.length % 2 == 0 ? 2 : 3;
    grid = joinGrid(expandGrids(splitGrid(grid, blockSize), input));
  }
  return countPixels(grid).toString();
}

String solvePart2(InputType input) {
  return solvePart1(input, 18);
}

List<List<List<String>>> splitGrid(List<List<String>> grid, int blockSize) {
  return [
    for (int r = 0; r < grid.length; r += blockSize)
      for (int c = 0; c < grid.length; c += blockSize)
        List.generate(blockSize, (i) => grid[r + i].sublist(c, c + blockSize)),
  ];
}

List<List<String>> joinGrid(List<List<List<String>>> blocks) {
  final blockSize = blocks.first.length;
  final blocksPerRow = sqrt(blocks.length).toInt();
  return List.generate(
    blocksPerRow * blockSize,
    (r) => [
      for (int blockCol = 0; blockCol < blocksPerRow; blockCol++)
        ...blocks[(r ~/ blockSize) * blocksPerRow + blockCol][r % blockSize],
    ],
  );
}

List<List<List<String>>> expandGrids(
  List<List<List<String>>> grids,
  InputType rules,
) {
  return [for (final grid in grids) rules[grid.length]![getGridHash(grid)]!];
}

int countPixels(List<List<String>> grid) {
  return grid.fold(
    0,
    (sum, row) => sum + row.where((cell) => cell == '#').length,
  );
}
