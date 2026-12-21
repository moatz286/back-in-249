import 'package:back_in_249/core/utils/capitlize_name.dart';
import 'package:flutter_test/flutter_test.dart';

bool wellFormed(String s) {
  for (var i = 0; i < s.length; i++) {
    final u = s.codeUnitAt(i);
    if (u >= 0xD800 && u <= 0xDBFF) {
      if (i + 1 >= s.length) return false;
      final n = s.codeUnitAt(i + 1);
      if (n < 0xDC00 || n > 0xDFFF) return false;
      i++;
    } else if (u >= 0xDC00 && u <= 0xDFFF) {
      return false;
    }
  }
  return true;
}

void main() {
  group('firstChar', () {
    test('plain, empty and Arabic', () {
      expect(firstChar('zizo'), 'z');
      expect(firstChar(''), '');
      expect(firstChar('مزن'), 'م');
    });
    test('never splits a surrogate pair (emoji, styled letters)', () {
      expect(firstChar('😀 hi'), '😀');
      expect(firstChar('𝑴𝒐𝒛𝒂𝒏'), '𝑴');
      expect(wellFormed(firstChar('😀 hi')), isTrue);
      expect(wellFormed(firstChar('𝑴𝒐𝒛𝒂𝒏')), isTrue);
    });
    test('a lone surrogate in the data becomes ?', () {
      expect(firstChar('\uD83D'), '?');
    });
  });

  group('capitalizeName', () {
    test('capitalizes normal names', () {
      expect(capitalizeName('mutaz EISSA'), 'Mutaz Eissa');
    });
    test('keeps names that start with emoji or styled letters well formed', () {
      for (final n in ['😀 sudan', '𝑴𝒐𝒛𝒂𝒏 𝑬𝒊𝒔𝒔𝒂', '🇸🇩 249']) {
        expect(wellFormed(capitalizeName(n)), isTrue, reason: n);
      }
      expect(capitalizeName('😀 sudan'), '😀 Sudan');
    });
  });
}
