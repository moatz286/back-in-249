import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

class AppDirection {
  static bool isRTL(BuildContext context) {
    return Bidi.isRtlLanguage(Localizations.localeOf(context).languageCode);
  }

  static TextDirection textDirection(BuildContext context) {
    return isRTL(context) ? TextDirection.rtl : TextDirection.ltr;
  }

  static TextAlign textAlign(BuildContext context) {
    return isRTL(context) ? TextAlign.right : TextAlign.left;
  }

  static TextAlign textAlignReverse(BuildContext context) {
    return isRTL(context) ? TextAlign.left : TextAlign.right;
  }

  static Alignment alignment(BuildContext context) {
    return isRTL(context) ? Alignment.centerRight : Alignment.centerLeft;
  }

  static Alignment alignmentReverse(BuildContext context) {
    return isRTL(context) ? Alignment.centerLeft : Alignment.centerRight;
  }
}