import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class FeasibilityBar extends StatefulWidget {
  final double percentage;
  final double height;
  final bool animate;

  const FeasibilityBar({
    super.key,
    required this.percentage,
    this.height = 10.0,
    this.animate = true,
  });

  @override
  State<FeasibilityBar> createState() => _FeasibilityBarState();
}

class _FeasibilityBarState extends State<FeasibilityBar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    
    _animation = Tween<double>(begin: 0, end: widget.percentage).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(FeasibilityBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percentage != widget.percentage) {
      _animation = Tween<double>(begin: _animation.value, end: widget.percentage).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getColor(double percent) {
    if (percent >= 0.7) return AppColors.primaryGreen;
    if (percent >= 0.4) return AppColors.saffronGold;
    return AppColors.chiliRed;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.textMuted.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(widget.height / 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Stack(
                children: [
                  Container(
                    width: constraints.maxWidth * _animation.value,
                    decoration: BoxDecoration(
                      color: _getColor(widget.percentage),
                      borderRadius: BorderRadius.circular(widget.height / 2),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
