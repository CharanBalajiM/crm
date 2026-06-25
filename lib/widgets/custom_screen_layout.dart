import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';

class CustomScreenLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;
  final Widget child;

  const CustomScreenLayout({
    super.key,
    required this.title,
    required this.subtitle,
    this.buttonLabel,
    this.onButtonPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: SizeConstants.textLarge,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: SizeConstants.textVSmall,
                            color: ColorConstant.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (buttonLabel != null && onButtonPressed != null) ...[
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: onButtonPressed,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(buttonLabel!),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConstant.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        textStyle: const TextStyle(
                          fontSize: SizeConstants.textVSmall,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              // Content
              child,
            ],
          ),
        ),
      ),
    );
  }
}
