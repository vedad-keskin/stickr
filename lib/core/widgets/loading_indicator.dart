import 'package:flutter/material.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';

class LoadingIndicator extends StatefulWidget {
  final String message;
  const LoadingIndicator({super.key, this.message = 'Loading...'});

  @override
  State<LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<LoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RotationTransition(
            turns: _controller,
            child: const Icon(
              Icons.collections_bookmark,
              size: 48,
              color: AppColors.pitchGreenGlow,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr(widget.message),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
