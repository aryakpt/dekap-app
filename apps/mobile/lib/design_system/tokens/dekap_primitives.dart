import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

abstract final class DekapPalette {
  static const coral50 = Color(0xFFFFF1F2);
  static const coral100 = Color(0xFFFFD3D6);
  static const coral200 = Color(0xFFFFC4C9);
  static const coral300 = Color(0xFFFD9FA6);
  static const coral400 = Color(0xFFF47C87);
  static const coral500 = Color(0xFFE35D6C);
  static const coral600 = Color(0xFFC73E54);
  static const coral700 = Color(0xFFA3304A);
  static const coral800 = Color(0xFF7A2433);
  static const coral900 = Color(0xFF5F1E2A);
  static const coral950 = Color(0xFF35101A);
  static const cream50 = Color(0xFFFBF6F1);
  static const cream100 = Color(0xFFF4ECE5);
  static const cream200 = Color(0xFFEADFD6);
  static const gray0 = Color(0xFFFFFFFF);
  static const gray50 = Color(0xFFF4F5F8);
  static const gray100 = Color(0xFFECEEF2);
  static const gray200 = Color(0xFFDFE2E9);
  static const gray300 = Color(0xFFC5CAD5);
  static const gray400 = Color(0xFFA0A7B6);
  static const gray500 = Color(0xFF7C8496);
  static const gray600 = Color(0xFF5B6275);
  static const gray700 = Color(0xFF434A5C);
  static const gray800 = Color(0xFF2D3243);
  static const gray850 = Color(0xFF232736);
  static const gray900 = Color(0xFF171A28);
  static const gray950 = Color(0xFF10121C);
  static const lilac100 = Color(0xFFF3D3FC);
  static const lilac200 = Color(0xFFEBC8FA);
  static const lilac400 = Color(0xFFC98BE3);
  static const lilac600 = Color(0xFF8A45A8);
  static const lilac800 = Color(0xFF5B2A73);
  static const lilac900 = Color(0xFF3D2350);
  static const sky100 = Color(0xFFB5DDFE);
  static const sky200 = Color(0xFFB5DDFE);
  static const sky400 = Color(0xFF6FB3EA);
  static const sky600 = Color(0xFF2C6CA3);
  static const sky800 = Color(0xFF1C4870);
  static const sky900 = Color(0xFF1B3A56);
  static const butter100 = Color(0xFFFBE58C);
  static const butter200 = Color(0xFFF7E08A);
  static const butter400 = Color(0xFFE2BE3F);
  static const butter600 = Color(0xFFA87000);
  static const butter800 = Color(0xFF5F4700);
  static const butter900 = Color(0xFF45370A);
  static const mint100 = Color(0xFFC4E8CB);
  static const mint200 = Color(0xFFBCE6C5);
  static const mint400 = Color(0xFF74BF8B);
  static const mint600 = Color(0xFF2F7A4B);
  static const mint800 = Color(0xFF1F5233);
  static const mint900 = Color(0xFF1D402A);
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
  static const red600 = Color(0xFFA3231A);
  static const red700 = Color(0xFF861B13);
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
  static const blackA50 = Color(0x8010121C);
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
  static const double card = xl;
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
  static const double artMd = 72;
  static const double artLg = 88;
  static const double artXl = 112;
  static const double splashMark = 160;
  static const double contentMax = 600;
}

abstract final class DekapOpacity {
  static const double disabled = 0.48;
  static const double scrim = 0.5;
  static const double bannerHalo = 0.45;
  static const double pressedOverlay = 0.12;
}

abstract final class DekapDuration {
  static const instant = Duration(milliseconds: 0);
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
  static const slower = Duration(milliseconds: 700);
  static const splash = Duration(milliseconds: 1200);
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
        color: Color(0x0F171A28),
        offset: Offset(0, 1),
        blurRadius: 2,
        spreadRadius: 0),
    BoxShadow(
        color: Color(0x14171A28),
        offset: Offset(0, 1),
        blurRadius: 3,
        spreadRadius: 0)
  ];
  static const md = <BoxShadow>[
    BoxShadow(
        color: Color(0x14171A28),
        offset: Offset(0, 4),
        blurRadius: 10,
        spreadRadius: 0)
  ];
  static const lg = <BoxShadow>[
    BoxShadow(
        color: Color(0x1F171A28),
        offset: Offset(0, 10),
        blurRadius: 28,
        spreadRadius: 0)
  ];

  static const nav = <BoxShadow>[
    BoxShadow(
        color: Color(0x14171A28),
        offset: Offset(0, -1),
        blurRadius: 8,
        spreadRadius: 0)
  ];

  static const card = <BoxShadow>[
    BoxShadow(
        color: Color(0x125F1E2A),
        offset: Offset(0, 4),
        blurRadius: 16,
        spreadRadius: 0)
  ];
  static const sheet = lg;
}
