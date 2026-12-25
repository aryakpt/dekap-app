import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

abstract final class DekapPalette {
  static const clay50 = Color(0xFFFBF3EF);
  static const clay100 = Color(0xFFF6E3D9);
  static const clay200 = Color(0xFFEDC6B3);
  static const clay300 = Color(0xFFE2A386);
  static const clay400 = Color(0xFFD4815E);
  static const clay500 = Color(0xFFC2643F);
  static const clay600 = Color(0xFFA9502F);
  static const clay700 = Color(0xFF8C4026);
  static const clay800 = Color(0xFF6E331F);
  static const clay900 = Color(0xFF532819);
  static const clay950 = Color(0xFF2E150D);
  static const sand0 = Color(0xFFFFFFFF);
  static const sand50 = Color(0xFFFAF6F1);
  static const sand100 = Color(0xFFF3ECE4);
  static const sand200 = Color(0xFFE8DED3);
  static const sand300 = Color(0xFFD5C7B9);
  static const sand400 = Color(0xFFB5A495);
  static const sand500 = Color(0xFF918072);
  static const sand600 = Color(0xFF726357);
  static const sand700 = Color(0xFF574B42);
  static const sand800 = Color(0xFF3D342E);
  static const sand850 = Color(0xFF2E2621);
  static const sand900 = Color(0xFF241D19);
  static const sand950 = Color(0xFF1A1512);
  static const sage50 = Color(0xFFF1F5F1);
  static const sage100 = Color(0xFFDFE8DF);
  static const sage200 = Color(0xFFC0D2C1);
  static const sage300 = Color(0xFF9DB89F);
  static const sage400 = Color(0xFF7C9C7F);
  static const sage500 = Color(0xFF5F7D63);
  static const sage600 = Color(0xFF4C6650);
  static const sage700 = Color(0xFF3D5240);
  static const sage800 = Color(0xFF304033);
  static const sage900 = Color(0xFF243027);
  static const sage950 = Color(0xFF141B16);
  static const green50 = Color(0xFFEEF7F0);
  static const green100 = Color(0xFFD6EDDC);
  static const green300 = Color(0xFF86C79A);
  static const green400 = Color(0xFF5DB077);
  static const green600 = Color(0xFF2F7A47);
  static const green700 = Color(0xFF25643A);
  static const green900 = Color(0xFF163D23);
  static const green950 = Color(0xFF0D2415);
  static const amber50 = Color(0xFFFDF6E7);
  static const amber100 = Color(0xFFFAE8BF);
  static const amber300 = Color(0xFFF0C062);
  static const amber400 = Color(0xFFE6A93A);
  static const amber600 = Color(0xFF9A6206);
  static const amber700 = Color(0xFF7D4F05);
  static const amber900 = Color(0xFF4A2F04);
  static const amber950 = Color(0xFF2C1C02);
  static const red50 = Color(0xFFFCF0EF);
  static const red100 = Color(0xFFF8DAD7);
  static const red300 = Color(0xFFEE9890);
  static const red400 = Color(0xFFE5746A);
  static const red600 = Color(0xFFB3362B);
  static const red700 = Color(0xFF962A21);
  static const red900 = Color(0xFF5C1A14);
  static const red950 = Color(0xFF360F0B);
  static const blue50 = Color(0xFFEEF4F9);
  static const blue100 = Color(0xFFD5E4F0);
  static const blue300 = Color(0xFF8DB5D6);
  static const blue400 = Color(0xFF6699C4);
  static const blue600 = Color(0xFF2F6690);
  static const blue700 = Color(0xFF255275);
  static const blue900 = Color(0xFF163147);
  static const blue950 = Color(0xFF0D1D2A);
  static const blackA50 = Color(0x801A1512);
}

abstract final class DekapSpace {
  static const double s0 = 0;
  static const double half = 2;
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;
  static const double s12 = 48;
  static const double s16 = 64;
  static const double s20 = 80;

  static const double insetXs = s1;
  static const double insetSm = s2;
  static const double insetMd = s4;
  static const double insetLg = s6;
  static const double stackXs = s1;
  static const double stackSm = s2;
  static const double stackMd = s4;
  static const double stackLg = s6;
  static const double inlineXs = s1;
  static const double inlineSm = s2;
  static const double inlineMd = s3;
  static const double section = s8;
  static const double screenX = s4;
}

abstract final class DekapRadius {
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xl2 = 28;
  static const double xl3 = 36;
  static const double full = 999;

  static const double control = md;
  static const double card = xl2;
  static const double sheet = xl3;
  static const double pill = full;
  static const double button = xl2;
  static const double badge = full;
  static const double chip = full;
}

abstract final class DekapBorderWidth {
  static const double thin = 1;
  static const double thick = 2;
}

abstract final class DekapSize {
  static const double iconXs = 16;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 32;
  static const double controlSm = 40;
  static const double controlMd = 48;
  static const double controlLg = 56;
  static const double touchMin = 48;
  static const double navHeight = 64;
  static const double topbarHeight = 56;
  static const double fab = 56;
  static const double avatarSm = 32;
  static const double avatarMd = 40;
  static const double contentMax = 600;
}

abstract final class DekapOpacity {
  static const double disabled = 0.48;
  static const double scrim = 0.5;
  static const double pressedOverlay = 0.12;
}

abstract final class DekapDuration {
  static const instant = Duration(milliseconds: 0);
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
  static const slower = Duration(milliseconds: 700);
  static const stagger = Duration(milliseconds: 70);
}

abstract final class DekapEasing {
  static const standard = Cubic(0.2, 0, 0, 1);
  static const enter = Cubic(0, 0, 0.2, 1);
  static const exit = Cubic(0.4, 0, 1, 1);
}

abstract final class DekapBreakpoint {
  static const double sm = 375;
  static const double md = 768;
  static const double lg = 1024;
  static const double xl = 1440;
}

abstract final class DekapShadow {
  static const sm = <BoxShadow>[
    BoxShadow(
        color: Color(0x0F2A211C),
        offset: Offset(0, 1),
        blurRadius: 2,
        spreadRadius: 0),
    BoxShadow(
        color: Color(0x142A211C),
        offset: Offset(0, 1),
        blurRadius: 3,
        spreadRadius: 0)
  ];
  static const md = <BoxShadow>[
    BoxShadow(
        color: Color(0x142A211C),
        offset: Offset(0, 4),
        blurRadius: 10,
        spreadRadius: 0)
  ];
  static const lg = <BoxShadow>[
    BoxShadow(
        color: Color(0x1F2A211C),
        offset: Offset(0, 10),
        blurRadius: 28,
        spreadRadius: 0)
  ];

  static const nav = <BoxShadow>[
    BoxShadow(
        color: Color(0x142A211C),
        offset: Offset(0, -4),
        blurRadius: 20,
        spreadRadius: 0)
  ];

  static const card = md;
  static const sheet = lg;
}
