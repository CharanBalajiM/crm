import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sba_crm/constants/router_constant.dart';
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
  List<Map<String, String>> _orders = [];
  List<Map<String, String>> _customersList = [];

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
          _customersList = customers;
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
          _orders = orders;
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

  String _getStatusLabel(String status, String currentStatus) {
    final workflow = [
      'Initiated',
      'Designing',
      'Printing',
      'Delivered',
      'Billed',
      'Paid',
    ];
    final stepIndex = workflow.indexOf(status);
    final currentIndex = workflow.indexOf(currentStatus);

    if (stepIndex == -1) return status;

    if (currentIndex == -1) {
      if (status == 'Designing') return 'Yet to Design';
      if (status == 'Printing') return 'Yet to Print';
      if (status == 'Delivered') return 'Yet to Deliver';
      if (status == 'Billed') return 'Yet to Bill';
      if (status == 'Paid') return 'Yet to Pay';
      return status;
    }

    if (stepIndex < currentIndex) {
      if (status == 'Designing') return 'Designed';
      if (status == 'Printing') return 'Printed';
      if (status == 'Delivered') return 'Delivered';
      if (status == 'Billed') return 'Billed';
      if (status == 'Paid') return 'Paid';
      return status;
    } else if (stepIndex == currentIndex) {
      if (status == 'Designing') return 'Designing';
      if (status == 'Printing') return 'Printing';
      if (status == 'Delivered') return 'Delivering';
      if (status == 'Billed') return 'Billing';
      if (status == 'Paid') return 'Paid';
      return status;
    } else {
      if (status == 'Designing') return 'Yet to Design';
      if (status == 'Printing') return 'Yet to Print';
      if (status == 'Delivered') return 'Yet to Deliver';
      if (status == 'Billed') return 'Yet to Bill';
      if (status == 'Paid') return 'Yet to Pay';
      return status;
    }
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
    if (_orders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: ColorConstant.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorConstant.border),
        ),
        child: const Center(
          child: Text(
            'No orders found.',
            style: TextStyle(
              color: ColorConstant.textSecondary,
              fontSize: SizeConstants.textVSmall,
            ),
          ),
        ),
      );
    }

    final sortedOrders = List<Map<String, String>>.from(_orders);
    sortedOrders.sort((a, b) {
      final idA =
          int.tryParse((a['id'] ?? '').replaceAll(RegExp(r'\D'), '')) ?? 0;
      final idB =
          int.tryParse((b['id'] ?? '').replaceAll(RegExp(r'\D'), '')) ?? 0;
      return idB.compareTo(idA);
    });

    final recentOrdersList = sortedOrders.take(3).toList();

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recentOrdersList.length,
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          indent: 70,
          endIndent: 16,
          color: ColorConstant.divider,
        ),
        itemBuilder: (context, index) {
          final order = recentOrdersList[index];
          final currentStatus = order['status'] ?? 'Initiated';
          Color statusColor;
          switch (currentStatus) {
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

          final clientName = order['clientName'] ?? '';
          final customerInitials = clientName
              .split(' ')
              .take(2)
              .map((e) => e.isNotEmpty ? e[0] : '')
              .join();

          return InkWell(
            onTap: () {
              context.go(
                '${RouterConstant.orderManagementRoute}?orderId=${Uri.encodeComponent(order['id']!)}',
              );
            },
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
                          clientName,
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
                          '${order['product'] ?? ''}\n${order['qty'] ?? ''} Pieces',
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
                        order['amount'] ?? '₹0',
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
                              currentStatus == 'Delivered'
                                  ? 'Delivering'
                                  : currentStatus,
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
    if (_customersList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: ColorConstant.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorConstant.border),
        ),
        child: const Center(
          child: Text(
            'No customers found.',
            style: TextStyle(
              color: ColorConstant.textSecondary,
              fontSize: SizeConstants.textVSmall,
            ),
          ),
        ),
      );
    }

    final recentCustomersList = _customersList.reversed.take(3).toList();

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: recentCustomersList.length,
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          indent: 68,
          endIndent: 16,
          color: ColorConstant.divider,
        ),
        itemBuilder: (context, index) {
          final customer = recentCustomersList[index];
          final cat = customer['category'] ?? 'Other';
          Color catColor = cat == 'College'
              ? Colors.indigo
              : cat == 'School'
              ? Colors.teal
              : cat == 'Corporate'
              ? Colors.blue
              : Colors.blueGrey;

          final name = customer['name'] ?? '';
          final initials = customer['initials'] ?? 'C';

          return InkWell(
            onTap: () {
              context.go(
                '${RouterConstant.customerManagementRoute}?customerName=${Uri.encodeComponent(name)}',
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 12.0,
                horizontal: 16.0,
              ),
              child: Row(
                children: [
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
                        initials,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: SizeConstants.textSemiSmall,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AutoSizeText(
                          name,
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
                              customer['totalBilling'] ?? '₹0',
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
                              '${customer['ordersCount'] ?? '0'} Orders',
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
    final activeOrders = _orders.where((o) {
      final status = o['status'] ?? 'Initiated';
      return status != 'Paid' && status != 'Cancelled';
    }).toList();

    activeOrders.sort((a, b) {
      final idA = a['id'] ?? '';
      final idB = b['id'] ?? '';
      return idB.compareTo(idA);
    });

    if (activeOrders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: ColorConstant.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorConstant.border),
        ),
        child: const Center(
          child: Text(
            'No active orders found.',
            style: TextStyle(
              color: ColorConstant.textSecondary,
              fontSize: SizeConstants.textVSmall,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 530,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.93),
        itemCount: activeOrders.length,
        itemBuilder: (context, pageIdx) {
          final selectedOrder = activeOrders[pageIdx];

          final orderStatuses = [
            'Initiated',
            'Designing',
            'Printing',
            'Delivered',
            'Billed',
            'Paid',
          ];

          final currentStatus = selectedOrder['status'] ?? 'Initiated';
          final activeIndex = orderStatuses.indexOf(currentStatus);

          Map<String, String> getTimelineDateTime(String status, int index) {
            final savedDateTime = selectedOrder['status_date_$status'];
            if (savedDateTime != null && savedDateTime.isNotEmpty) {
              final parts = savedDateTime.split(', ');
              return {
                'date': parts[0],
                'time': parts.length > 1 ? parts[1] : '—',
              };
            }

            if (index > activeIndex && currentStatus != 'Cancelled') {
              return {'date': '—', 'time': '—'};
            }

            if (status == 'Initiated') {
              return {'date': selectedOrder['date'] ?? '—', 'time': '09:00 AM'};
            }

            return {'date': '—', 'time': '—'};
          }

          final product = selectedOrder['product'] ?? 'Product';
          final qty = selectedOrder['qty'] ?? 'Qty';
          final location = selectedOrder['location'] ?? 'Location';
          final amount = selectedOrder['amount'] ?? '₹0';

          final activities = [
            {
              'status': 'Initiated',
              'desc': 'Order requirements finalized for $product',
              'actor': 'Arun (Admin)',
            },
            {
              'status': 'Designing',
              'desc':
                  'Layout proof generated and approved for design validation',
              'actor': 'Vikas (Designer)',
            },
            {
              'status': 'Printing',
              'desc': '$qty printed, finished, and packed',
              'actor': 'Erode Printers (Vendor)',
            },
            {
              'status': 'Delivered',
              'desc': 'Order dispatched and delivered to location: $location',
              'actor': 'Logistics Team',
            },
            {
              'status': 'Billed',
              'desc': 'Invoice generated for $amount and sent to customer',
              'actor': 'Accounts',
            },
            {
              'status': 'Paid',
              'desc': 'Payment of $amount verified/completed',
              'actor': 'Client Accounts',
            },
          ];

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConstant.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ColorConstant.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card Header: Order info and swipe indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                selectedOrder['id'] ?? 'Order',
                                style: const TextStyle(
                                  fontSize: SizeConstants.textSemiSmall,
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Builder(
                                builder: (context) {
                                  final badgeColor = _getStatusColor(
                                    currentStatus,
                                  );
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeColor.withAlpha(20),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      currentStatus == 'Delivered'
                                          ? 'Delivering'
                                          : currentStatus,
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: badgeColor,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Builder(
                            builder: (context) {
                              final clientName =
                                  selectedOrder['clientName'] ?? 'Client';
                              final customer = _customersList.firstWhere(
                                (c) => c['name'] == clientName,
                                orElse: () => {},
                              );
                              final category = customer['category'] ?? 'Other';
                              final size = _getOrderSize(selectedOrder);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    clientName,
                                    style: const TextStyle(
                                      fontSize: SizeConstants.textVSmall,
                                      color: ColorConstant.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$size • $category',
                                    style: const TextStyle(
                                      fontSize: SizeConstants.textSemiSmall,
                                      color: ColorConstant.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.swap_horizontal_circle_outlined,
                          size: 16,
                          color: ColorConstant.textDisabled,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${pageIdx + 1}/${activeOrders.length}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 20, color: ColorConstant.border),
                // Swipeable timeline steps list
                Expanded(
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activities.length,
                    itemBuilder: (context, index) {
                      final act = activities[index];
                      final statusStr = act['status'] as String;
                      final isLast = index == activities.length - 1;

                      final dt = getTimelineDateTime(statusStr, index);
                      final timeStr = dt['time'] ?? '—';
                      final dateStr = dt['date'] ?? '—';

                      final isCompleted = currentStatus == 'Cancelled'
                          ? false
                          : (activeIndex >= index);
                      final isActive = currentStatus == 'Cancelled'
                          ? false
                          : (activeIndex == index);

                      final statusColor = _getStatusColor(statusStr);

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: 32,
                              child: Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  if (index > 0)
                                    Positioned(
                                      top: 0,
                                      height: 8,
                                      width: 2,
                                      child: CustomPaint(
                                        painter: _DashedLinePainter(
                                          color:
                                              (activeIndex >= index &&
                                                  currentStatus != 'Cancelled')
                                              ? _getStatusColor(
                                                  activities[index -
                                                          1]['status']
                                                      as String,
                                                )
                                              : ColorConstant.divider,
                                          isDashed:
                                              !(activeIndex >= index &&
                                                  currentStatus != 'Cancelled'),
                                        ),
                                      ),
                                    ),
                                  if (!isLast)
                                    Positioned(
                                      top: 28,
                                      bottom: 0,
                                      width: 2,
                                      child: CustomPaint(
                                        painter: _DashedLinePainter(
                                          color:
                                              (activeIndex > index &&
                                                  currentStatus != 'Cancelled')
                                              ? statusColor
                                              : ColorConstant.divider,
                                          isDashed:
                                              !(activeIndex > index &&
                                                  currentStatus != 'Cancelled'),
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    top: 8,
                                    child: TimelineIndicatorRipple(
                                      color: statusColor,
                                      isActive: isActive,
                                      isCompleted: isCompleted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ColorConstant.background,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isActive
                                          ? statusColor.withAlpha(80)
                                          : ColorConstant.border,
                                      width: isActive ? 1.2 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _getStatusLabel(
                                                statusStr,
                                                currentStatus,
                                              ),
                                              style: TextStyle(
                                                fontSize:
                                                    SizeConstants.textTiny,
                                                fontWeight: FontWeight.bold,
                                                color: isCompleted
                                                    ? statusColor
                                                    : ColorConstant
                                                          .textDisabled,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              act['desc'] as String,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize:
                                                    SizeConstants.textMicro,
                                                color:
                                                    ColorConstant.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            timeStr,
                                            style: TextStyle(
                                              fontSize: SizeConstants.textMicro,
                                              fontWeight: FontWeight.bold,
                                              color: isCompleted
                                                  ? ColorConstant.textSecondary
                                                  : ColorConstant.textDisabled,
                                            ),
                                          ),
                                          if (isCompleted && dateStr != '—')
                                            Text(
                                              dateStr,
                                              style: const TextStyle(
                                                fontSize: 8,
                                                color:
                                                    ColorConstant.textSecondary,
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
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getOrderSize(Map<String, String> order) {
    final size = order['size'] ?? '';
    if (size.isNotEmpty) return size;

    final id = order['id'] ?? '';
    if (id == 'ORD-1092') return '2x3(24x36)';
    if (id == 'ORD-1093') return '1.5x2(24x18)';
    if (id == 'ORD-1094') return '2x4';
    if (id == 'ORD-1095') return '1x1';
    if (id == 'ORD-1096') return '2x2 (Square)';
    return '1x1';
  }

  Color _getStatusColor(String status) {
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

class TimelineIndicatorRipple extends StatefulWidget {
  final Color color;
  final bool isActive;
  final bool isCompleted;

  const TimelineIndicatorRipple({
    super.key,
    required this.color,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  State<TimelineIndicatorRipple> createState() =>
      _TimelineIndicatorRippleState();
}

class _TimelineIndicatorRippleState extends State<TimelineIndicatorRipple>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant TimelineIndicatorRipple oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller.repeat();
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: widget.isCompleted ? widget.color : Colors.transparent,
          border: Border.all(
            color: widget.isCompleted
                ? widget.color
                : ColorConstant.textDisabled,
            width: 2,
          ),
          shape: BoxShape.circle,
        ),
        child: widget.isCompleted
            ? const Icon(Icons.check_rounded, size: 11, color: Colors.white)
            : null,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double scale = 1.0 + (_controller.value * 0.8);
        final double opacity = 1.0 - _controller.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: widget.color.withAlpha(120),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withAlpha(100),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                size: 11,
                color: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }
}
