import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';
import 'fab_registry.dart';

class LiquidDialFab extends StatefulWidget {
  final FabConfig? config;

  const LiquidDialFab({super.key, this.config});

  @override
  State<LiquidDialFab> createState() => _LiquidDialFabState();
}

class _LiquidDialFabState extends State<LiquidDialFab>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      value: 0.0,
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInBack,
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.375).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    fabExpandedNotifier.addListener(_onExpandedNotifierChanged);
  }

  void _onExpandedNotifierChanged() {
    if (!fabExpandedNotifier.value && _isExpanded) {
      _collapse();
    }
  }

  @override
  void didUpdateWidget(covariant LiquidDialFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the config changes, collapse the speed dial automatically
    if (widget.config != oldWidget.config) {
      _collapse();
    }
  }

  @override
  void dispose() {
    fabExpandedNotifier.removeListener(_onExpandedNotifierChanged);
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      fabExpandedNotifier.value = _isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  void _collapse() {
    if (_isExpanded) {
      setState(() {
        _isExpanded = false;
        fabExpandedNotifier.value = false;
        _controller.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    if (config == null) return const SizedBox.shrink();

    final hasOptions = config.options != null && config.options!.isNotEmpty;

    return Stack(
      alignment: Alignment.bottomRight,
      clipBehavior: Clip.none,
      children: [

        // Sub-options List (Rendered above the main FAB)
        if (hasOptions)
          ...List.generate(config.options!.length, (index) {
            final option = config.options![index];
            return _buildOptionButton(option, index, config.options!.length);
          }),

        // Primary FAB
        FloatingActionButton(
          heroTag: 'main-fab',
          onPressed: hasOptions ? _toggle : config.onPressed,
          tooltip: config.tooltip,
          backgroundColor: ColorConstant.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: RotationTransition(
            turns: _rotationAnimation,
            child: Icon(
              hasOptions
                  ? (_isExpanded ? Icons.add : config.icon)
                  : config.icon,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionButton(FabOption option, int index, int total) {
    // Staggered translation using the controller value
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double progress = _expandAnimation.value;
        // Vertically offset each item upwards
        final double offset = (total - index) * 65.0 * progress;
        final double opacity = progress.clamp(0.0, 1.0);
        final double scale = 0.5 + (0.5 * progress);

        return Positioned(
          bottom: offset,
          right: 0,
          child: Opacity(
            opacity: opacity,
            child: Transform.scale(
              scale: scale,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Option Label
                  Card(
                    elevation: 2,
                    color: ColorConstant.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: ColorConstant.border),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        option.label,
                        style: const TextStyle(
                          fontSize: SizeConstants.textVVSmall,
                          fontWeight: FontWeight.bold,
                          color: ColorConstant.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Option Button
                  FloatingActionButton.small(
                    heroTag: 'fab-opt-$index',
                    onPressed: () {
                      _collapse();
                      option.onTap();
                    },
                    backgroundColor: option.color,
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    child: Icon(option.icon, size: 20),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
