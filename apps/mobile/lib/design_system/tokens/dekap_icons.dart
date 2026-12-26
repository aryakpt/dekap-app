import 'package:flutter/widgets.dart';

abstract final class DekapIcons {
  static const _regular = 'Phosphor';
  static const _bold = 'PhosphorBold';
  static const _fill = 'PhosphorFill';

  static const arrowCounterClockwise =
      IconData(0xe038, fontFamily: _regular, matchTextDirection: true);
  static const calendarDots =
      IconData(0xe7b4, fontFamily: _regular, matchTextDirection: true);
  static const calendarDotsFill =
      IconData(0xe7b4, fontFamily: _fill, matchTextDirection: true);
  static const calendarHeartFill =
      IconData(0xe8b0, fontFamily: _fill, matchTextDirection: true);
  static const calendarHeart =
      IconData(0xe8b0, fontFamily: _regular, matchTextDirection: true);
  static const caretRight =
      IconData(0xe13a, fontFamily: _regular, matchTextDirection: true);
  static const chartLineUpFill =
      IconData(0xe156, fontFamily: _fill, matchTextDirection: true);
  static const chartLineUp =
      IconData(0xe156, fontFamily: _regular, matchTextDirection: true);
  static const houseFill =
      IconData(0xe2c2, fontFamily: _fill, matchTextDirection: true);
  static const house =
      IconData(0xe2c2, fontFamily: _regular, matchTextDirection: true);
  static const notePencilFill =
      IconData(0xe34c, fontFamily: _fill, matchTextDirection: true);
  static const palette =
      IconData(0xe6c8, fontFamily: _regular, matchTextDirection: true);
  static const plusBold =
      IconData(0xe3d4, fontFamily: _bold, matchTextDirection: true);
  static const shieldCheckFill =
      IconData(0xe40c, fontFamily: _fill, matchTextDirection: true);
  static const userFill =
      IconData(0xe4c2, fontFamily: _fill, matchTextDirection: true);
  static const user =
      IconData(0xe4c2, fontFamily: _regular, matchTextDirection: true);
}
