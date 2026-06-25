import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';

class PortfolioManagementScreen extends StatelessWidget {
  const PortfolioManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ColorConstant.primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.photo_library_rounded,
                color: ColorConstant.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Portfolio Management',
              style: TextStyle(
                fontSize: SizeConstants.textMedium,
                fontWeight: FontWeight.bold,
                color: ColorConstant.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Review showcase campaigns, creative designs, sunpack board layouts, and print portfolios.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SizeConstants.textVSmall,
                color: ColorConstant.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
