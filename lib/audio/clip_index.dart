/// Preserve exact readings. Only tolerate typography variations if there
/// is a single possible recording for the resulting phrase.
class ClipIndex {
  ClipIndex(this._files) {
    for (final entry in _files.entries) {
      final key = _key(entry.key);
      _aliases.update(
        key,
        (value) => value == entry.value ? value : null,
        ifAbsent: () => entry.value,
      );
    }
  }
  final Map<String, String> _files;
  final Map<String, String?> _aliases = {};
  static final _breaks = RegExp(r'[\s/]+');
  static final _edges = RegExp(r'''^[“”"‘’.,?!:;]+|[“”"‘’.,?!:;]+$''');
  static String _key(String text) => text
      .trim()
      .replaceAll(_edges, '')
      .replaceAll('’', "'")
      .replaceAll(_breaks, ' ')
      .toLowerCase();
  String? operator [](String text) =>
      _files[text.trim()] ?? _aliases[_key(text)];
}
