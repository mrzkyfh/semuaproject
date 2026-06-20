import 'package:flutter/widgets.dart';

/// Design token: Corner radius scale.
///
/// [card] is the workhorse (buttons, cards, inputs, option tiles). [pill]
/// is for fully-rounded chips & progress bars.
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double card = 16;
  static const double pill = 100;

  // Convenience BorderRadius objects to avoid repeating circular() calls.
  static const BorderRadius brSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius brMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius brCard = BorderRadius.all(Radius.circular(card));
  static const BorderRadius brPill = BorderRadius.all(Radius.circular(pill));
}
