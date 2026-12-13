import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';

const List<Color> _palette = [
  AppColor.primary,
  AppColor.secondary,
  AppColor.warningAccent,
  AppColor.expense,
  AppColor.tertiary,
  AppColor.mutedGray,
];

/// Color for the category at [index] in the sorted list (cycles if longer).
Color analyticsColorAt(int index) => _palette[index % _palette.length];