import 'dart:convert';
import 'dart:io';

/// Submits an Advent of Code answer for a given year, day, and part.
/// Requires AOC_TOKEN environment variable for authentication.
///
/// Usage:
///   dart run utils:submit <year> <day> <part>
/// Examples:
///   dart run utils:submit 2023 5 1
///   dart run utils:submit 2024 12 2
Future<void> main(List<String> args) => runSubmit(args);

typedef SubmitAnswer =
    Future<({int statusCode, String body})> Function(
      Uri uri,
      String body,
      String token,
      String gitEmail,
    );

String _color(String text, int colorCode) =>
    stdout.supportsAnsiEscapes && !Platform.environment.containsKey('NO_COLOR')
    ? '\x1b[${colorCode}m$text\x1b[0m'
    : text;

Future<void> runSubmit(List<String> args, {SubmitAnswer? submitAnswer}) async {
  if (args.length != 3) {
    stderr.writeln('Usage: dart run utils:submit <year> <day> <part>');
    exitCode = 2;
    return;
  }

  final yearStr = args[0].trim();
  final dayStr = args[1].trim();
  final partStr = args[2].trim();

  final year = int.tryParse(yearStr);
  if (year == null) {
    stderr.writeln('Invalid year: "$yearStr". Year must be an integer.');
    exitCode = 2;
    return;
  }

  final maxDay = year > 2024 ? 12 : 25;

  final day = int.tryParse(dayStr);
  if (day == null || day < 1 || day > maxDay) {
    stderr.writeln(
      'Invalid day: "$dayStr". Day must be an integer between 1 and $maxDay.',
    );
    exitCode = 2;
    return;
  }

  final part = int.tryParse(partStr);
  if (part == null || (part != 1 && part != 2)) {
    stderr.writeln('Invalid part: "$partStr". Part must be 1 or 2.');
    exitCode = 2;
    return;
  }

  // Validate AOC_TOKEN
  final token = Platform.environment['AOC_TOKEN'];
  if (token == null || token.isEmpty) {
    stderr.writeln('Environment variable AOC_TOKEN is not set.');
    exitCode = 2;
    return;
  }

  // Validate git config.email
  ProcessResult gitEmailResult;
  try {
    gitEmailResult = await Process.run('git', ['config', 'user.email']);
  } on ProcessException catch (e) {
    stderr.writeln('Could not run git: ${e.message}');
    exitCode = 1;
    return;
  }
  final gitEmail = gitEmailResult.stdout.toString().trim();
  if (gitEmail.isEmpty) {
    stderr.writeln(
      'git config user.email is not set. This is required for the User-Agent header.',
    );
    exitCode = 2;
    return;
  }

  final dayPadded = day.toString().padLeft(2, '0');
  final scriptPath = '$year/bin/day$dayPadded.dart';
  final testPath = 'test/day${dayPadded}_test.dart';

  // Run tests
  stdout.write('Running tests for day $dayPadded: ');
  ProcessResult testResult;
  try {
    testResult = await Process.run('dart', ['run', '$year/$testPath']);
  } on ProcessException catch (e) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Could not run tests: ${e.message}');
    exitCode = 1;
    return;
  }

  final testOutput = testResult.stdout.toString();
  final testStderr = testResult.stderr.toString();

  if (testResult.exitCode != 0) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Tests failed. Aborting submission.');
    if (testOutput.isNotEmpty) stderr.writeln(testOutput);
    if (testStderr.isNotEmpty) stderr.writeln(testStderr);
    exitCode = 1;
    return;
  }

  stdout.writeln(_color('PASSED', 32));

  // Run the day solution
  stdout.write('Running day $dayPadded: ');
  ProcessResult runResult;
  try {
    runResult = await Process.run('dart', [
      'run',
      scriptPath,
    ], workingDirectory: '.');
  } on ProcessException catch (e) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Could not run day $dayPadded: ${e.message}');
    exitCode = 1;
    return;
  }

  if (runResult.exitCode != 0) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Failed to run day $dayPadded:');
    if (runResult.stdout.toString().isNotEmpty) {
      stderr.writeln(runResult.stdout.toString());
    }
    if (runResult.stderr.toString().isNotEmpty) {
      stderr.writeln(runResult.stderr.toString());
    }
    exitCode = 1;
    return;
  }

  final runOutput = runResult.stdout.toString();

  // Parse the answer for the requested part
  // Output format: "Part 1 (timing): answer"
  final partPattern = RegExp(
    r'^Part ' + part.toString() + r' \([^)]+\): (.*)$',
    multiLine: true,
  );
  final match = partPattern.firstMatch(runOutput);
  if (match == null) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Could not find Part $part answer in output:');
    stderr.writeln(runOutput);
    exitCode = 1;
    return;
  }

  final answer = match.group(1)!.trim();
  if (answer.isEmpty) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Part $part produced an empty answer. Aborting submission.');
    exitCode = 1;
    return;
  }
  stdout.writeln(_color(answer, 94));

  // Check previous wrong guesses
  final guessesDir = Directory('$year/guesses');
  final guessesFile = File('$year/guesses/day$dayPadded.json');

  if (await guessesFile.exists()) {
    final guessesContent = await guessesFile.readAsString();
    final guessesJson = jsonDecode(guessesContent) as Map<String, dynamic>;
    final partKey = 'part$part';
    final previousGuesses =
        (guessesJson[partKey] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    if (previousGuesses.contains(answer)) {
      stderr.writeln(
        'Answer "$answer" was already submitted and is wrong. Aborting.',
      );
      exitCode = 1;
      return;
    }
  }

  // Submit the answer
  stdout.write('Submitting answer: ');

  final uri = Uri.parse('https://adventofcode.com/$year/day/$day/answer');
  final body = 'level=$part&answer=${Uri.encodeQueryComponent(answer)}';

  ({int statusCode, String body}) response;
  try {
    response = await (submitAnswer ?? _submitAnswer)(
      uri,
      body,
      token,
      gitEmail,
    );
  } on HandshakeException catch (e) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('TLS handshake failed: ${e.message}');
    exitCode = 1;
    return;
  } on SocketException catch (e) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Network error: ${e.message}');
    exitCode = 1;
    return;
  } catch (e) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Unexpected error: $e');
    exitCode = 1;
    return;
  }
  final responseBody = response.body;

  // Extract <main> tag content
  final mainMatch = RegExp(
    r'<main[^>]*>([\s\S]*?)</main>',
    caseSensitive: false,
  ).firstMatch(responseBody);

  final mainContent = mainMatch?.group(1) ?? responseBody;

  // Strip HTML tags
  final plainText = mainContent
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  if (response.statusCode != HttpStatus.ok) {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Submission failed: HTTP ${response.statusCode}');
    if (plainText.isNotEmpty) stderr.writeln(plainText);
    exitCode = 1;
  } else if (mainContent.contains("That's the right answer")) {
    stdout.writeln(_color('Got the correct answer!', 32));
  } else if (!mainContent.contains("That's not the right answer")) {
    // The submission was not accepted for an unknown reason
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Submission was not accepted.');
    stderr.writeln('\n--- AoC Response ---\n$plainText');
    exitCode = 1;
  } else {
    stdout.writeln(_color('FAILED', 31));
    stderr.writeln('Wrong answer: "$answer"');

    // Save to guesses file
    try {
      await guessesDir.create(recursive: true);

      Map<String, dynamic> guessesJson = {};
      if (await guessesFile.exists()) {
        final existing = await guessesFile.readAsString();
        guessesJson = jsonDecode(existing) as Map<String, dynamic>;
      }

      final partKey = 'part$part';
      final List<String> partGuesses =
          (guessesJson[partKey] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [];
      partGuesses.add(answer);
      guessesJson[partKey] = partGuesses;

      await guessesFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(guessesJson),
      );
      stdout.writeln('Saved wrong guess to ${guessesFile.path}');
    } on FileSystemException catch (e) {
      stderr.writeln('Could not save wrong guess: ${e.message}');
    } on FormatException catch (e) {
      stderr.writeln('Could not read wrong guesses: ${e.message}');
    }

    stderr.writeln('\n--- AoC Response ---\n$plainText');
    exitCode = 1;
  }
}

Future<({int statusCode, String body})> _submitAnswer(
  Uri uri,
  String body,
  String token,
  String gitEmail,
) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(uri);
    request.headers.set(HttpHeaders.cookieHeader, 'session=$token');
    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'application/x-www-form-urlencoded',
    );
    request.headers.set('User-Agent', gitEmail);
    request.headers.contentLength = utf8.encode(body).length;
    request.write(body);

    final response = await request.close();
    return (
      statusCode: response.statusCode,
      body: await response.transform(utf8.decoder).join(),
    );
  } finally {
    client.close(force: true);
  }
}
