import 'package:flutter/material.dart';

class FabOption {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const FabOption({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });
}

class FabConfig {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final List<FabOption>? options;

  const FabConfig({
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.options,
  });
}

class FabNotifier extends ValueNotifier<FabConfig?> {
  FabNotifier() : super(null);
}

final fabNotifier = FabNotifier();

final fabExpandedNotifier = ValueNotifier<bool>(false);
