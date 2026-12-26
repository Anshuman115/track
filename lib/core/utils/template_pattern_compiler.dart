class TemplatePatternCompiler {
  TemplatePatternCompiler._();

  static final RegExp _placeholderPattern = RegExp(
    r'<([a-zA-Z_][a-zA-Z0-9_]*)>',
  );

  static String compile(String pattern) {
    final normalized = pattern.replaceAll(RegExp(r'\(\?P<'), '(?<').trim();
    if (normalized.isEmpty) return normalized;

    final hasPlaceholder = _hasDslPlaceholder(normalized);
    if (!hasPlaceholder && _looksLikeRegex(normalized)) {
      return normalized;
    }

    return _compileDsl(normalized);
  }

  static bool _hasDslPlaceholder(String pattern) {
    for (final match in _placeholderPattern.allMatches(pattern)) {
      final start = match.start;
      if (start > 0 && pattern[start - 1] == '?') continue;
      return true;
    }
    return false;
  }

  static bool _looksLikeRegex(String pattern) {
    return RegExp(
      r'(\(\?:|\(\?<|\(\?=|\(\?!|\\[dDsSwW.]|\[[^\]]*\]|[+*{}|^$])',
    ).hasMatch(pattern);
  }

  static String _compileDsl(String pattern) {
    final buffer = StringBuffer();
    final usedNames = <String>{};
    var cursor = 0;

    for (final match in _placeholderPattern.allMatches(pattern)) {
      final start = match.start;
      if (start > 0 && pattern[start - 1] == '?') {
        continue;
      }

      final end = match.end;
      if (cursor < start) {
        buffer.write(_compileLiteral(pattern.substring(cursor, start)));
      }
      var regex = _placeholderToRegex(match.group(1)!);
      final groupName = RegExp(r'\(\?<(\w+)>').firstMatch(regex)?.group(1);
      if (groupName != null && !usedNames.add(groupName)) {
        // Dart rejects a repeated group name, so only the first one captures.
        regex = regex.replaceFirst('(?<$groupName>', '(?:');
      }
      buffer.write(regex);
      if (end == pattern.length && regex.endsWith('.+?)')) {
        // A lazy slot with nothing after it would stop at one character.
        buffer.write(r'(?=[.;]\s|[.;]?$)');
      }
      cursor = end;
    }

    if (cursor < pattern.length) {
      buffer.write(_compileLiteral(pattern.substring(cursor)));
    }

    return buffer.toString();
  }

  static String _compileLiteral(String text) {
    final escaped = RegExp.escape(text);
    return escaped
        .replaceAll(RegExp(r'\s+'), r'\s+')
        .replaceAll('Rs\\.', r'Rs\.?')
        .replaceAll('INR\\.', r'INR\.?');
  }

  static String _placeholderToRegex(String rawName) {
    final name = rawName.toLowerCase();
    return switch (name) {
      'amount' => r'\s*(?<amount>\d[\d,]*(?:\.\d+)?)',
      'merchant' => r'\s*(?<merchant>.+?)',
      'currency' => r'\s*(?<currency>[A-Z]{3})',
      'tag' || 'tag4' || 'account' => r'\s*(?<account>[A-Za-z0-9*Xx-]+)',
      'date' => r'\s*(?<date>\d{1,2}[-/ ][A-Za-z0-9:-]+)',
      'time' => r'\s*(?<time>\d{1,2}:\d{2}(?::\d{2})?\s*(?:am|pm|AM|PM)?)',
      'any' => r'\s*(.+?)',
      _ => r'\s*(?<' + rawName + r'>.+?)',
    };
  }
}
