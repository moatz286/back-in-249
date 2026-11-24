import 'dart:async';

import 'package:flutter/material.dart';

/// Short Sudanese sayings/proverbs shown on the launch screen in place of a
/// flat "Initializing app..." label.
const List<String> sudaneseQuotes = [
  'Sudan: the land of the two Niles.',
  '"He who conceals his illness cannot be cured." — Sudanese proverb',
  '"Unless the pot boils, the meat will not be cooked." — Sudanese proverb',
  '"A single bracelet does not jingle." — Sudanese proverb',
  '"The one who has not traveled does not know the value of people." — Sudanese proverb',
  'Khartoum: where the Blue and White Nile meet.',
  '"Ask the experienced rather than the learned." — Sudanese proverb',
];

/// Cycles through [sudaneseQuotes] with a fade transition every few seconds.
class RotatingSudanQuote extends StatefulWidget {
  const RotatingSudanQuote({super.key, this.style});

  final TextStyle? style;

  @override
  State<RotatingSudanQuote> createState() => _RotatingSudanQuoteState();
}

class _RotatingSudanQuoteState extends State<RotatingSudanQuote> {
  late Timer _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % sudaneseQuotes.length);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: Padding(
        key: ValueKey(_index),
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          sudaneseQuotes[_index],
          textAlign: TextAlign.center,
          style: widget.style,
        ),
      ),
    );
  }
}
