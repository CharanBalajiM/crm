import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:sba_crm/widgets/fade_in_slide.dart';
import 'dart:async';
import 'package:sba_crm/services/firestore_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  StreamSubscription? _customersSub;
  StreamSubscription? _ordersSub;

  int _customersCount = 0;
  int _designingCount = 0;
  int _printingCount = 0;
  int _deliveredCount = 0;
  int _yetToBillCount = 0;
  int _yetToPayCount = 0;
  int _activeOrdersCount = 0;
  List<double> _sparklineData = const [0.8, 0.7, 0.45, 0.6, 0.15];
  double _percentageChange = 0.0;

  late AnimationController _chartAnimationController;
  late Animation<double> _chartAnimation;

  @override
  void initState() {
    super.initState();
    _chartAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _chartAnimation = CurvedAnimation(
      parent: _chartAnimationController,
      curve: Curves.easeOutBack,
    );
    _customersSub = FirestoreService().getCustomersStream().listen((customers) {
      if (mounted) {
        setState(() {
          _customersCount = customers.length;
        });
      }
    });
    _ordersSub = FirestoreService().getOrdersStream().listen((orders) {
      if (mounted) {
        int designing = 0;
        int printing = 0;
        int delivered = 0;
        int yetToBill = 0;
        int yetToPay = 0;

        int activeOrders = 0;
        for (var o in orders) {
          final status = o['status'];
          if (status == 'Designing') designing++;
          if (status == 'Printing') printing++;
          if (status == 'Delivered') {
            delivered++;
            yetToBill++;
          }
          if (status == 'Billed') yetToPay++;
          if (status != 'Cancelled' && status != 'Paid') {
            activeOrders++;
          }
        }

        final months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        final dates = List.generate(5, (index) {
          final day = DateTime.now().subtract(Duration(days: 4 - index));
          return '${day.day} ${months[day.month - 1]} ${day.year}';
        });

        final counts = List.generate(5, (index) => 0);
        for (var o in orders) {
          final dateStr = o['date'] ?? '';
          for (int i = 0; i < 5; i++) {
            if (dateStr.contains(dates[i])) {
              counts[i]++;
            }
          }
        }

        double maxCount = counts.reduce((a, b) => a > b ? a : b).toDouble();
        if (maxCount == 0) maxCount = 1.0;

        final sparkData = counts.map((c) {
          final fraction = c / maxCount;
          return 0.85 -
              (fraction * 0.7); // scale between 0.15 and 0.85 height fraction
        }).toList();

        final now = DateTime.now();
        final thisMonthStr = months[now.month - 1];
        final thisYearStr = now.year.toString();

        final lastMonthDate = DateTime(now.year, now.month - 1);
        final lastMonthStr = months[lastMonthDate.month - 1];
        final lastMonthYearStr = lastMonthDate.year.toString();

        int thisMonthCount = 0;
        int lastMonthCount = 0;
        for (var o in orders) {
          final dateStr = o['date'] ?? '';
          debugPrint(
            'MoM DBG: order_id=${o['id']} dateStr=$dateStr thisMonthStr=$thisMonthStr lastMonthStr=$lastMonthStr',
          );
          if (dateStr.contains(thisMonthStr) && dateStr.contains(thisYearStr)) {
            thisMonthCount++;
          } else if (dateStr.contains(lastMonthStr) &&
              dateStr.contains(lastMonthYearStr)) {
            lastMonthCount++;
          }
        }
        debugPrint(
          'MoM DBG RESULT: thisMonthCount=$thisMonthCount lastMonthCount=$lastMonthCount',
        );

        double pctChange = 0.0;
        if (lastMonthCount > 0) {
          pctChange =
              ((thisMonthCount - lastMonthCount) / lastMonthCount) * 100;
        } else if (thisMonthCount > 0) {
          pctChange = 100.0;
        }

        setState(() {
          _designingCount = designing;
          _printingCount = printing;
          _deliveredCount = delivered;
          _yetToBillCount = yetToBill;
          _yetToPayCount = yetToPay;
          _activeOrdersCount = activeOrders;
          _sparklineData = sparkData;
          _percentageChange = pctChange;
        });
        _chartAnimationController.forward(from: 0.0);
      }
    });
  }

  @override
  void dispose() {
    _customersSub?.cancel();
    _ordersSub?.cancel();
    _chartAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Primary KPI Card (Premium Analytics Card with Sparkline)
            FadeInSlide(
              delay: const Duration(milliseconds: 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome Charan!',
                    style: const TextStyle(
                      fontSize: SizeConstants.textLarge,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                      color: ColorConstant.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Monitor and track your business activities here',
                    style: const TextStyle(
                      fontSize: SizeConstants.textVSmall,
                      color: ColorConstant.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FadeInSlide(
              delay: const Duration(milliseconds: 100),
              child: _buildPrimaryKPICard(),
            ),
            const SizedBox(height: 20),

            // 2. Secondary KPI Grid
            FadeInSlide(
              delay: const Duration(milliseconds: 150),
              child: Text(
                'Quick Glance',
                style: const TextStyle(
                  fontSize: SizeConstants.textMedium,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color: ColorConstant.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeInSlide(
              delay: const Duration(milliseconds: 200),
              child: _buildSecondaryKPIGrid(),
            ),
            const SizedBox(height: 28),

            // 3. Activity Timeline
            FadeInSlide(
              delay: const Duration(milliseconds: 250),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Activity Timeline'),
                  const SizedBox(height: 14),
                  _buildActivityTimeline(),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. Recent Orders
            FadeInSlide(
              delay: const Duration(milliseconds: 300),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Recent Orders'),
                  const SizedBox(height: 14),
                  _buildRecentOrders(),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 5. Recent Customers
            FadeInSlide(
              delay: const Duration(milliseconds: 350),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Recent Customers'),
                  const SizedBox(height: 14),
                  _buildRecentCustomers(),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 6. Portfolio Preview
            FadeInSlide(
              delay: const Duration(milliseconds: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Portfolio Preview'),
                  const SizedBox(height: 14),
                  _buildPortfolioPreview(),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: SizeConstants.textMedium,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
            color: ColorConstant.textPrimary,
          ),
        ),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Row(
            children: [
              Text(
                'See All',
                style: TextStyle(
                  fontSize: SizeConstants.textSemiSmall,
                  fontWeight: FontWeight.bold,
                  color: ColorConstant.primary,
                ),
              ),
              SizedBox(width: 2),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: ColorConstant.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryKPICard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F5E4A), Color(0xFF2E7E65)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1F5E4A).withAlpha(38),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active Orders'.toUpperCase(),
                      style: TextStyle(
                        fontSize: SizeConstants.textSemiTiny,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: Colors.white.withAlpha(179),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _activeOrdersCount.toString(),
                      style: const TextStyle(
                        fontSize: SizeConstants.textXXLarge,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(38),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.trending_up_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Yet to Pay: ${_yetToPayCount.toString()}',
                        style: const TextStyle(
                          fontSize: SizeConstants.textSemiTiny,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Custom Sparkline Representation
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: AnimatedBuilder(
                      animation: _chartAnimation,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: _SparklinePainter(
                            color: _percentageChange >= 0
                                ? Colors.greenAccent.shade100
                                : Colors.redAccent.shade100,
                            data: _sparklineData,
                            animationValue: _chartAnimation.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  _percentageChange >= 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: _percentageChange >= 0
                      ? Colors.greenAccent.shade100
                      : Colors.redAccent.shade100,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  _percentageChange >= 0
                      ? '+${_percentageChange.toStringAsFixed(1)}%'
                      : '${_percentageChange.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: SizeConstants.textVVSmall,
                    fontWeight: FontWeight.bold,
                    color: _percentageChange >= 0
                        ? Colors.greenAccent.shade100
                        : Colors.redAccent.shade100,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryKPIGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: [
        _buildSecondaryStatCard(
          label: 'Customers',
          value: _customersCount.toString(),
          icon: Icons.people_alt_rounded,
          color: Colors.blue,
        ),
        _buildSecondaryStatCard(
          label: 'Designing',
          value: _designingCount.toString(),
          icon: Icons.brush_rounded,
          color: Colors.amber,
        ),
        _buildSecondaryStatCard(
          label: 'Printing',
          value: _printingCount.toString(),
          icon: Icons.print_rounded,
          color: Colors.indigo,
        ),
        _buildSecondaryStatCard(
          label: 'Delivered',
          value: _deliveredCount.toString(),
          icon: Icons.check_circle_rounded,
          color: Colors.green,
        ),
        _buildSecondaryStatCard(
          label: 'Yet to Bill',
          value: _yetToBillCount.toString(),
          icon: Icons.receipt_long_rounded,
          color: Colors.purple,
        ),
        _buildSecondaryStatCard(
          label: 'Yet to Pay',
          value: _yetToPayCount.toString(),
          icon: Icons.hourglass_empty_rounded,
          color: Colors.redAccent,
        ),
      ],
    );
  }

  Widget _buildSecondaryStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    List<Color> gradientColors;
    Color textColor;
    Color borderColor;

    if (color == Colors.blue) {
      gradientColors = const [Color(0xFFF0F6FF), Color(0xFFE0F2FE)];
      textColor = const Color(0xFF1D4ED8);
      borderColor = const Color(0xFFBFDBFE);
    } else if (color == Colors.amber) {
      gradientColors = const [Color(0xFFFFFBEB), Color(0xFFFEF3C7)];
      textColor = const Color(0xFFB45309);
      borderColor = const Color(0xFFFDE68A);
    } else if (color == Colors.indigo) {
      gradientColors = const [Color(0xFFEEF2FF), Color(0xFFE0E7FF)];
      textColor = const Color(0xFF4338CA);
      borderColor = const Color(0xFFC7D2FE);
    } else if (color == Colors.purple) {
      gradientColors = const [Color(0xFFFDF4FF), Color(0xFFFAE8FF)];
      textColor = const Color(0xFF7E22CE);
      borderColor = const Color(0xFFE9D5FF);
    } else if (color == Colors.redAccent) {
      gradientColors = const [Color(0xFFFEF2F2), Color(0xFFFEE2E2)];
      textColor = const Color(0xFFB91C1C);
      borderColor = const Color(0xFFFCA5A5);
    } else if (color == Colors.green) {
      gradientColors = const [Color(0xFFF0FDF4), Color(0xFFDCFCE7)];
      textColor = const Color(0xFF15803D);
      borderColor = const Color(0xFFBBF7D0);
    } else {
      gradientColors = [color.withAlpha(20), color.withAlpha(40)];
      textColor = color;
      borderColor = color.withAlpha(100);
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: textColor.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    style: TextStyle(
                      fontSize: SizeConstants.textTiny,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: textColor.withAlpha(200),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: textColor.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 14, color: textColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: SizeConstants.textLarge,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
    final mockOrders = [
      {
        'customer': 'ABC Engineering College',
        'product': 'Admission Board',
        'quantity': '150 Pieces',
        'status': 'Printing',
        'due': 'Due Tomorrow',
        'amount': '₹45,000',
      },
      {
        'customer': 'Sri Krishna Hospital',
        'product': 'Directional Boards',
        'quantity': '20 Pieces',
        'status': 'Designing',
        'due': 'Due in 3 days',
        'amount': '₹12,500',
      },
      {
        'customer': 'Vignesh School',
        'product': 'No-Parking Sunpacks',
        'quantity': '500 Pieces',
        'status': 'Initiated',
        'due': 'Pending Review',
        'amount': '₹8,000',
      },
    ];

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: mockOrders.length,
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          indent: 70,
          endIndent: 16,
          color: ColorConstant.divider,
        ),
        itemBuilder: (context, index) {
          final order = mockOrders[index];
          Color statusColor;
          switch (order['status']) {
            case 'Initiated':
              statusColor = Colors.indigo;
              break;
            case 'Designing':
              statusColor = Colors.amber;
              break;
            case 'Printing':
              statusColor = Colors.blue;
              break;
            case 'Delivered':
              statusColor = Colors.green;
              break;
            case 'Billed':
              statusColor = Colors.purple;
              break;
            case 'Paid':
              statusColor = Colors.teal;
              break;
            default:
              statusColor = Colors.grey;
          }

          final customerInitials = order['customer']!
              .split(' ')
              .take(2)
              .map((e) => e.isNotEmpty ? e[0] : '')
              .join();

          return InkWell(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 12.0,
                horizontal: 16.0,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        customerInitials,
                        style: TextStyle(
                          fontSize: SizeConstants.textVVSmall,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order['customer']!,
                          style: const TextStyle(
                            fontSize: SizeConstants.textRegular,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        AutoSizeText(
                          '${order['product']!}\n${order['quantity']!}',
                          style: const TextStyle(
                            fontSize: SizeConstants.textSemiSmall,
                            color: ColorConstant.textSecondary,
                          ),
                          maxLines: 2,
                          minFontSize: 10,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        order['amount']!,
                        style: const TextStyle(
                          fontSize: SizeConstants.textVSmall,
                          fontWeight: FontWeight.bold,
                          color: ColorConstant.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              order['status']!,
                              style: TextStyle(
                                fontSize: SizeConstants.textTiny,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentCustomers() {
    final mockCustomers = [
      {
        'name': 'ABC Engineering College',
        'initials': 'AE',
        'category': 'College',
        'ordersCount': '12 Orders',
        'totalBilling': '₹1,80,000',
      },
      {
        'name': 'Sri Krishna Hospital',
        'initials': 'SK',
        'category': 'Hospital',
        'ordersCount': '4 Orders',
        'totalBilling': '₹48,000',
      },
    ];

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: mockCustomers.length,
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          indent: 68,
          endIndent: 16,
          color: ColorConstant.divider,
        ),
        itemBuilder: (context, index) {
          final customer = mockCustomers[index];
          final cat = customer['category']!;
          Color catColor = cat == 'College'
              ? Colors.indigo
              : cat == 'Hospital'
              ? Colors.red
              : cat == 'School'
              ? Colors.teal
              : Colors.blueGrey;

          return InkWell(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 12.0,
                horizontal: 16.0,
              ),
              child: Row(
                children: [
                  // Initials Avatar
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [catColor, catColor.withAlpha(50)],
                      ),
                    ),
                    child: CircleAvatar(
                      backgroundColor: ColorConstant.surface,
                      foregroundColor: catColor,
                      radius: 20,
                      child: Text(
                        customer['initials']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: SizeConstants.textSemiSmall,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Aligned Info & Billing Column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AutoSizeText(
                          customer['name']!,
                          style: const TextStyle(
                            fontSize: SizeConstants.textVSmall,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textPrimary,
                          ),
                          maxLines: 1,
                          minFontSize: 6,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: catColor.withAlpha(20),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: AutoSizeText(
                                cat,
                                style: TextStyle(
                                  fontSize: SizeConstants.textMicro,
                                  fontWeight: FontWeight.bold,
                                  color: catColor,
                                ),
                                maxLines: 1,
                                minFontSize: 5,
                              ),
                            ),
                            AutoSizeText(
                              customer['totalBilling']!,
                              style: const TextStyle(
                                fontSize: SizeConstants.textVSmall,
                                fontWeight: FontWeight.bold,
                                color: ColorConstant.textPrimary,
                              ),
                              maxLines: 1,
                              minFontSize: 6,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 13,
                              color: ColorConstant.textSecondary.withValues(
                                alpha: 0.7,
                              ),
                            ),
                            const SizedBox(width: 4),
                            AutoSizeText(
                              customer['ordersCount']!,
                              style: const TextStyle(
                                fontSize: SizeConstants.textSemiSmall,
                                color: ColorConstant.textSecondary,
                              ),
                              maxLines: 1,
                              minFontSize: 6,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: ColorConstant.textDisabled,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActivityTimeline() {
    final activities = [
      {
        'status': 'Initiated',
        'time': '09:00 AM',
        'desc': 'Order requirements and dimensions finalized',
        'isCompleted': true,
        'actor': 'Arun (Admin)',
      },
      {
        'status': 'Designing',
        'time': '10:30 AM',
        'desc': 'Layout proof generated and approved by principal',
        'isCompleted': true,
        'actor': 'Vikas (Designer)',
      },
      {
        'status': 'Printing',
        'time': '01:15 PM',
        'desc': '150 Sunpack boards printed and packed',
        'isCompleted': true,
        'actor': 'Erode Printers (Vendor)',
      },
      {
        'status': 'Delivered',
        'time': '04:30 PM',
        'desc': 'Boards delivered directly to college campus',
        'isCompleted': true,
        'actor': 'Logistics Team',
      },
      {
        'status': 'Billed',
        'time': '05:00 PM',
        'desc': 'Invoice #SBA-2026-104 emailed to accounts team',
        'isCompleted': true,
        'isActive': true, // Active step
        'actor': 'Accounts',
      },
      {
        'status': 'Paid',
        'time': 'Pending',
        'desc': 'NEFT bank transfer verification pending',
        'isCompleted': false,
        'actor': 'Client Accounts',
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final act = activities[index];
        final isLast = index == activities.length - 1;
        final isCompleted = act['isCompleted'] as bool;
        final isActive = act['isActive'] == true;

        Color getStatusColor(String status) {
          switch (status) {
            case 'Initiated':
              return Colors.indigo;
            case 'Designing':
              return Colors.amber;
            case 'Printing':
              return Colors.blue;
            case 'Delivered':
              return Colors.green;
            case 'Billed':
              return Colors.purple;
            case 'Paid':
              return Colors.teal;
            default:
              return Colors.grey;
          }
        }

        final statusColor = getStatusColor(act['status'] as String);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline vertical line & indicator
              SizedBox(
                width: 32,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    // Incoming line (from top of row to top of circle)
                    if (index > 0)
                      Positioned(
                        top: 0,
                        height: 8,
                        width: 2,
                        child: CustomPaint(
                          painter: _DashedLinePainter(
                            color:
                                (activities[index - 1]['isCompleted'] as bool)
                                ? getStatusColor(
                                    activities[index - 1]['status'] as String,
                                  )
                                : ColorConstant.divider,
                            isDashed:
                                !(activities[index - 1]['isCompleted'] as bool),
                          ),
                        ),
                      ),
                    // Outgoing line (from bottom of circle to bottom of row)
                    if (!isLast)
                      Positioned(
                        top: 28,
                        bottom: 0,
                        width: 2,
                        child: CustomPaint(
                          painter: _DashedLinePainter(
                            color: isCompleted
                                ? statusColor
                                : ColorConstant.divider,
                            isDashed: !isCompleted,
                          ),
                        ),
                      ),
                    // Circle indicator
                    Positioned(
                      top: 8,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: isCompleted ? statusColor : Colors.transparent,
                          border: Border.all(
                            color: isCompleted
                                ? statusColor
                                : ColorConstant.textDisabled,
                            width: 2,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: isCompleted
                            ? const Icon(
                                Icons.check_rounded,
                                size: 11,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Step Card Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Container(
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: ColorConstant.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isActive
                            ? ColorConstant.primary.withAlpha(120)
                            : ColorConstant.border,
                        width: isActive ? 1.5 : 1.0,
                      ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: ColorConstant.primary.withAlpha(12),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withAlpha(26),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    act['status'] as String,
                                    style: TextStyle(
                                      fontSize: SizeConstants.textTiny,
                                      fontWeight: FontWeight.bold,
                                      color: statusColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              act['time'] as String,
                              style: TextStyle(
                                fontSize: SizeConstants.textSemiTiny,
                                fontWeight: FontWeight.bold,
                                color: isCompleted
                                    ? ColorConstant.textSecondary
                                    : ColorConstant.textDisabled,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          act['desc'] as String,
                          style: TextStyle(
                            fontSize: SizeConstants.textSemiSmall,
                            fontWeight: FontWeight.w500,
                            color: isCompleted
                                ? ColorConstant.textPrimary
                                : ColorConstant.textDisabled,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 12,
                              color: isCompleted
                                  ? ColorConstant.textSecondary
                                  : ColorConstant.textDisabled,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              act['actor'] as String,
                              style: TextStyle(
                                fontSize: SizeConstants.textTiny,
                                fontWeight: FontWeight.bold,
                                color: isCompleted
                                    ? ColorConstant.textSecondary
                                    : ColorConstant.textDisabled,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPortfolioPreview() {
    final projects = [
      {
        'customer': 'ABC Engineering College',
        'product': 'Admission Board',
        'date': 'Completed: 20 Jun 2026',
        'tag': 'Sunpack Sign',
      },
      {
        'customer': 'Sri Krishna Hospital',
        'product': 'Directional Signboards',
        'date': 'Completed: 18 Jun 2026',
        'tag': 'Signboard',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return Container(
          decoration: BoxDecoration(
            color: ColorConstant.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ColorConstant.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFF5F2EB), Color(0xFFE8E8E3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(200),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_library_rounded,
                        color: ColorConstant.primary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ColorConstant.primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        project['tag']!,
                        style: const TextStyle(
                          fontSize: SizeConstants.textMicro,
                          fontWeight: FontWeight.bold,
                          color: ColorConstant.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    AutoSizeText(
                      project['customer']!,
                      style: const TextStyle(
                        fontSize: SizeConstants.textVVSmall,
                        fontWeight: FontWeight.bold,
                        color: ColorConstant.textPrimary,
                      ),
                      maxLines: 1,
                      minFontSize: 8,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project['product']!,
                      style: const TextStyle(
                        fontSize: SizeConstants.textTiny,
                        fontWeight: FontWeight.w500,
                        color: ColorConstant.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      project['date']!,
                      style: const TextStyle(
                        fontSize: SizeConstants.textMicro,
                        color: ColorConstant.textDisabled,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Custom Painter for Premium Sparkline graph in the Active Orders card
class _SparklinePainter extends CustomPainter {
  final Color color;
  final List<double> data;
  final double animationValue;

  _SparklinePainter({
    required this.color,
    required this.data,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [color.withAlpha(40), color.withAlpha(0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

    final path = Path();
    final fillPath = Path();

    final activeData = data.length >= 2
        ? data
        : const [0.8, 0.7, 0.45, 0.6, 0.15];
    final double stepX = size.width / (activeData.length - 1);
    final points = List.generate(activeData.length, (i) {
      final targetY = activeData[i];
      const baselineY = 0.85;
      final currentY = baselineY + (targetY - baselineY) * animationValue;
      return Offset(i * stepX, size.height * currentY);
    });

    path.moveTo(points[0].dx, points[0].dy);
    fillPath.moveTo(points[0].dx, points[0].dy);

    for (int i = 1; i < points.length; i++) {
      final prevPoint = points[i - 1];
      final currentPoint = points[i];
      final controlPoint1 = Offset(
        prevPoint.dx + (currentPoint.dx - prevPoint.dx) / 2,
        prevPoint.dy,
      );
      final controlPoint2 = Offset(
        prevPoint.dx + (currentPoint.dx - prevPoint.dx) / 2,
        currentPoint.dy,
      );

      path.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        currentPoint.dx,
        currentPoint.dy,
      );
      fillPath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        currentPoint.dx,
        currentPoint.dy,
      );
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    final glowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(points.last, 4.0, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.color != color ||
        oldDelegate.animationValue != animationValue;
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final bool isDashed;

  _DashedLinePainter({required this.color, required this.isDashed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    if (!isDashed) {
      canvas.drawLine(
        Offset(size.width / 2, 0),
        Offset(size.width / 2, size.height),
        paint,
      );
    } else {
      const double dashHeight = 4.0;
      const double dashSpace = 4.0;
      double startY = 0;
      while (startY < size.height) {
        canvas.drawLine(
          Offset(size.width / 2, startY),
          Offset(size.width / 2, startY + dashHeight),
          paint,
        );
        startY += dashHeight + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
