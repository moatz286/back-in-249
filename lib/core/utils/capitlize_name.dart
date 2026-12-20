/// First visible character of [s]. An emoji or a styled letter such as 𝑴 is
/// two UTF-16 units, so `s[0]` would cut it in half and Flutter then refuses to
/// draw it ("string is not well-formed UTF-16"). Empty string for empty input;
/// a lone surrogate in the data itself is shown as '?'.
String firstChar(String s) {
  if (s.isEmpty) return '';
  final first = s.runes.first;
  if (first >= 0xD800 && first <= 0xDFFF) return '?';
  return String.fromCharCode(first);
}

/// Upper-cases the first character of [word] and lower-cases the rest.
String capitalizeWord(String word) => word.isEmpty
    ? ''
    : firstChar(word).toUpperCase() +
        String.fromCharCodes(word.runes.skip(1)).toLowerCase();

String capitalizeName(String name) =>
    name.split(' ').map(capitalizeWord).join(' ');
