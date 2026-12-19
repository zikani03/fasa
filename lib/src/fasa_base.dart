final lineExprLTR = RegExp(
    r'(<|\+|-|>)?\s?((\d*\.?\d{0,3})(k|K|j|J|l|L|pin|n|N|m|M|mita|grand)?)(\s?\w.*$)',
    multiLine: false,
    caseSensitive: false);


final lineExprRTL = RegExp(
    r'(\s?\w.*)\s+(<|\+|-|>)?((\d*\.?\d{0,3})(k|K|j|J|l|L|pin|m|M|n|N|mita|grand)?)$',
    multiLine: false,
    caseSensitive: false);   

String expandShorthand2(String input) {
  return input.replaceAllMapped(shorthandRegExp, (Match match) {
    return _expandShorthandMatch(match);
  });
}

final Map<String, double> shorthandMultipliers = {
  'j': 1000, // typo-tolerance for k
  'k': 1000,
  'l': 1000, // typo-tolerance for k
  'pin': 1000,
  'grand': 1000,
  'm': 1000000,
  'n': 1000000, // typo-tolerance for m
  'mita': 1000000,
  'b': 1000000000,
};

final shorthandRegExp = RegExp(
    '([0-9]+\\.?[0-9]*)(${shorthandMultipliers.keys.join('|')})\\b',
    caseSensitive: false);

String _expandShorthandMatch(Match match) {
  double num = double.parse(match.group(1)!);
  String suffix = match.group(2)!.toLowerCase();

  double multiplier = shorthandMultipliers[suffix]!;
  double result = num * multiplier;

  // Format output: remove trailing .0 if it's a whole number
  return result % 1 == 0 ? result.toInt().toString() : result.toString();
}

/// Expands shorthand notation only in the leading token (the amount token)
/// leaving the rest of the input e.g. the description untouched.
/// e.g. "3k 3m metal" becomes "3000 3m metal" instead of "3000 3000000 metal"
String expandShorthandLeading(String input) {
  var match = RegExp(r'^(\S+)([\s\S]*)$').firstMatch(input);
  if (match == null) {
    return input;
  }
  return _expandShorthandToken(match.group(1)!) + (match.group(2) ?? '');
}

/// Expands shorthand notation only in the trailing token (the amount token)
/// leaving the rest of the input e.g. the description untouched.
/// e.g. "metal 3k" becomes "metal 3000" instead of expanding "m" in "metal"
String expandShorthandTrailing(String input) {
  var match = RegExp(r'^([\s\S]*\s)(\S+)$').firstMatch(input);
  if (match == null) {
    return _expandShorthandToken(input);
  }
  return match.group(1)! + _expandShorthandToken(match.group(2)!);
}

String _expandShorthandToken(String token) {
  return token.replaceAllMapped(shorthandRegExp, (Match match) {
    return _expandShorthandMatch(match);
  });
}