import 'dart:convert';
import 'dart:io';
import 'package:voco/language/content.dart';
import 'package:voco/language/lookup.dart';
import 'package:voco/practice/curriculum.dart';
import 'package:voco/practice/world_content.dart';

Iterable<String> models() sync* {
  for (final word in dictionary) {
    yield word.prompt;
    yield word.term;
    yield word.example;
    yield* word.forms;
  }
  for (final lesson in lessons) {
    yield* [lesson.opening, lesson.model, lesson.example, lesson.response];
  }
  for (final stage in stages) {
    yield stage.transfer;
    yield stage.sample;
    yield stage.question.replaceFirst('___', stage.choices[stage.answer]);
    for (final pattern in stage.patterns) {
      yield pattern.sentence;
    }
    for (final task in stage.situations) {
      for (final prompt in task.prompts) {
        yield prompt.cue;
        yield prompt.model;
      }
    }
  }
  yield* arena;
  for (final drill in [...studio, ...speak]) {
    yield drill.$2;
  }
  for (final scenario in connect) {
    yield scenario.$5;
  }
  for (final passage in [...passages, ...checkpoints]) {
    yield passage.transcript;
  }
}

Set<String> voiceCatalog() {
  final lines = <String>{
    for (final lesson in lessons) lesson.transfer,
    for (final task in speak) task.$1,
    for (final skill in speakingSkills) skill.prompt,
    for (final sound in soundLessons) sound.example,
    for (final scenario in connect) ...[scenario.$1, scenario.$2, scenario.$3],
  };
  for (final model in models()) {
    final groups = model.split(' / ');
    lines.add(groups.join(' ').trim());
    for (final group in groups) {
      lines.add(group.trim());
      lines.addAll(speechUnits(group));
      lines.addAll(
        group
            .split(RegExp(r'\s+'))
            .where((token) => normalizeWord(token).isNotEmpty),
      );
    }
  }
  return lines..remove('');
}

void main() {
  stdout.writeln(
    jsonEncode({
      'lines': voiceCatalog().toList()..sort(),
      'world': [
        for (final passage in [...passages, ...checkpoints]) passage.transcript,
      ],
    }),
  );
}
