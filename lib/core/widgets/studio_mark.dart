import 'package:flutter/material.dart';
import 'package:stickr/core/constants/app_constants.dart';

class StudioMark extends StatelessWidget {
  const StudioMark({super.key, this.height = 22});

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/nightfall-wordmark.png',
    height: height,
    color: AppColors.brandCream,
    semanticLabel: 'Nightfall Studio',
    filterQuality: FilterQuality.high,
  );
}
