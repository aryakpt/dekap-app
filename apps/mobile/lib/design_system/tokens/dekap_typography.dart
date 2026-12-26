import 'package:flutter/painting.dart';

abstract final class DekapType {
  static const display = TextStyle(
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      leadingDistribution: TextLeadingDistribution.even);
  static const h1 = TextStyle(
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      leadingDistribution: TextLeadingDistribution.even);
  static const h2 = TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      leadingDistribution: TextLeadingDistribution.even);
  static const h3 = TextStyle(
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      leadingDistribution: TextLeadingDistribution.even);
  static const title = TextStyle(
      fontSize: 18,
      height: 26 / 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even);
  static const bodyLg = TextStyle(
      fontSize: 18,
      height: 28 / 18,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even);
  static const body = TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even);
  static const bodyStrong = TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even);
  static const bodySm = TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even);
  static const label = TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      leadingDistribution: TextLeadingDistribution.even);
  static const caption = TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      leadingDistribution: TextLeadingDistribution.even);
  static const overline = TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
      leadingDistribution: TextLeadingDistribution.even);
  static const metricHero = TextStyle(
      fontSize: 64,
      height: 1,
      fontWeight: FontWeight.w800,
      letterSpacing: -2,
      leadingDistribution: TextLeadingDistribution.even);
  static const metricXl = TextStyle(
      fontSize: 40,
      height: 48 / 40,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      leadingDistribution: TextLeadingDistribution.even);
  static const metric = TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      leadingDistribution: TextLeadingDistribution.even);
}
