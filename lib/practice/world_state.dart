part of 'practice.dart';

/// The content pack determines assessment eligibility. Injecting this adapter
/// lets widget tests exercise player transitions without a platform channel.
class WorldMedia {
  const WorldMedia();
  bool available(String text) => hasClip(text);
  bool get verified => verifiedWorldAudio;
  bool get preview => previewAudio;
  Future<bool> play(BuildContext context, String text, {bool slow = false}) =>
      playClip(context, text, slow: slow);
  Future<void> stop() => stopClip();
}

class _Response {
  const _Response(this.main, this.detail, this.assisted);
  final int main, detail;
  final bool assisted;

  int score(Passage clip) =>
      (main == clip.main.key ? 1 : 0) + (detail == clip.detail.key ? 1 : 0);

  String encode() => '$main,$detail,${assisted ? 1 : 0}';

  static _Response? decode(String value) {
    final parts = value.split(',').map(int.tryParse).toList();
    if (parts.length != 3 ||
        parts.any((v) => v == null || v < 0 || v > 2) ||
        parts.last! > 1) {
      return null;
    }
    return _Response(parts[0]!, parts[1]!, parts[2] != 0);
  }
}

enum _Form {
  a,
  b;

  String get label => name.toUpperCase();
  String get id => 'checkpoint-$name-v1';
  String clipId(int i) => '$id-$i';
  Passage clip(int i) => checkpoints[index * 4 + i];
  String resultKey(int i) => 'result-${clipId(i)}';
  bool used(VocoStore store) => store.get('heard-${clipId(0)}').isNotEmpty;
  bool paused(VocoStore store) => store.get('$id-paused') == '1';
  List<_Response> answers(VocoStore store) {
    final result = <_Response>[];
    for (var i = 0; i < 4; i++) {
      final response = _Response.decode(store.get(resultKey(i)));
      if (response == null) break;
      result.add(response);
    }
    return result;
  }
}

class _Breakdown {
  const _Breakdown(this.form, this.answers);
  final _Form form;
  final List<_Response> answers;

  (int, int) tally(bool helped) {
    int correct = 0, total = 0;
    for (final (i, answer) in answers.indexed) {
      if (answer.assisted != helped) continue;
      correct += answer.score(form.clip(i));
      total += 2;
    }
    return (correct, total);
  }

  String describe(bool helped) {
    final (right, total) = tally(helped);
    return total == 0 ? 'No answers yet' : '$right/$total correct';
  }
}
