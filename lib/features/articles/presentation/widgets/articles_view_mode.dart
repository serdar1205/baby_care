import 'package:flutter/material.dart';

enum ArticlesViewMode {
  list,
  grid;

  static ArticlesViewMode fromName(String? value) {
    return ArticlesViewMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ArticlesViewMode.list,
    );
  }
}

abstract final class ArticlesViewLayout {
  static const double gridPadding = 16;
  static const double gridSpacing = 12;
  static const double gridChildAspectRatio = 1.05;

  static const SliverGridDelegateWithFixedCrossAxisCount gridDelegate =
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: gridSpacing,
        crossAxisSpacing: gridSpacing,
        childAspectRatio: gridChildAspectRatio,
      );
}
