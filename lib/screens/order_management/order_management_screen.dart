import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';
import 'package:sba_crm/widgets/search_filter_field.dart';
import 'package:sba_crm/widgets/custom_screen_layout.dart';
import 'package:sba_crm/widgets/fade_in_slide.dart';
import 'package:sba_crm/widgets/scale_on_press.dart';
import 'package:sba_crm/widgets/float_animation.dart';
import 'package:sba_crm/widgets/success_dialog.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'dart:async';
import 'package:sba_crm/services/firestore_service.dart';

class OrderManagementScreen extends StatefulWidget {
  final String? action;
  const OrderManagementScreen({super.key, this.action});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  List<Map<String, String>> _allOrdersList = [];
  List<Map<String, String>> get _allOrders => _allOrdersList;
  StreamSubscription? _ordersSubscription;

  List<Map<String, String>> _allCustomersList = [];
  StreamSubscription? _customersSubscription;

  List<Map<String, String>> _filteredOrders = [];
  String _selectedStatus = 'All';
  final TextEditingController _searchController = TextEditingController();
  final List<String> _statuses = [
    'All',
    'Initiated',
    'Designing',
    'Printing',
    'Delivered',
    'Paid',
    'Cancelled',
  ];

  String _selectedSize = 'All';
  final List<String> _sizes = const [
    'All',
    '1x1',
    '1x1.5',
    '1.5x2(24x16)',
    '1.5x2(24x18)',
    '2x2 (Square)',
    '2x2 (Diamond)',
    '2x3(24x32)',
    '2x3(24x36)',
    '2x4',
    'autotop',
  ];

  final GlobalKey<PopupMenuButtonState<String>> _sizeMenuKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _ordersSubscription = FirestoreService().getOrdersStream().listen((orders) {
      if (mounted) {
        setState(() {
          _allOrdersList = orders;
        });
        _applyFilters();
      }
    });
    _customersSubscription = FirestoreService().getCustomersStream().listen((
      customers,
    ) {
      if (mounted) {
        setState(() {
          _allCustomersList = customers;
        });
      }
    });
    if (widget.action == 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showAddOrderSheet();
      });
    }
  }

  @override
  void didUpdateWidget(covariant OrderManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.action == 'add' && oldWidget.action != 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showAddOrderSheet();
      });
    }
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    _customersSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredOrders = _allOrders.where((order) {
        final matchesSearch =
            order['clientName']!.toLowerCase().contains(query) ||
            order['product']!.toLowerCase().contains(query) ||
            order['id']!.toLowerCase().contains(query);
        final matchesStatus =
            _selectedStatus == 'All' || order['status'] == _selectedStatus;

        final orderSize = _getOrderSize(order);
        final matchesSize =
            _selectedSize == 'All' || orderSize == _selectedSize;
        return matchesSearch && matchesStatus && matchesSize;
      }).toList();
    });
  }

  String _getOrderSize(Map<String, String> order) {
    final size = order['size'] ?? '';
    if (size.isNotEmpty) return size;

    // Static fallback for hot-reload scenarios where database list memory is cached
    final id = order['id'] ?? '';
    if (id == 'ORD-1092') return '2x3(24x36)';
    if (id == 'ORD-1093') return '1.5x2(24x18)';
    if (id == 'ORD-1094') return '2x4';
    if (id == 'ORD-1095') return '1x1';
    if (id == 'ORD-1096') return '2x2 (Square)';
    return '1x1';
  }

  void _onStatusSelected(String status) {
    setState(() {
      _selectedStatus = status;
    });
    _applyFilters();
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
      case 'Paid':
        return Colors.teal;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  int _getCount(String status) {
    if (status == 'All') return _allOrders.length;
    return _allOrders.where((o) => o['status'] == status).length;
  }

  void _showAddOrderSheet() {
    final formKey = GlobalKey<FormState>();
    String? clientName;
    String selectedType = '1x1';
    String quotedQty = '';
    String actualQty = '';
    String amount = '';
    String location = '';
    String status = 'Initiated';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: false,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.98,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                if (_allCustomersList.isNotEmpty && clientName == null) {
                  clientName = _allCustomersList.first['name'];
                }
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: ColorConstant.surface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 24.0,
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom,
                        ),
                        child: Form(
                          key: formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Add New Order',
                                    style: TextStyle(
                                      fontSize: SizeConstants.textMedium,
                                      fontWeight: FontWeight.bold,
                                      color: ColorConstant.textPrimary,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Client Name Dropdown
                              DropdownButtonFormField<String>(
                                value: clientName,
                                decoration: InputDecoration(
                                  labelText: 'Customer Name',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.business_rounded,
                                  ),
                                ),
                                items: _allCustomersList.isEmpty
                                    ? [
                                        const DropdownMenuItem<String>(
                                          value: null,
                                          enabled: false,
                                          child: Text('No customers found'),
                                        ),
                                      ]
                                    : _allCustomersList.map((customer) {
                                        return DropdownMenuItem<String>(
                                          value: customer['name'],
                                          child: Text(customer['name'] ?? ''),
                                        );
                                      }).toList(),
                                validator: (value) =>
                                    value == null ? 'Select a customer' : null,
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      clientName = val;
                                    });
                                  }
                                },
                                onSaved: (value) => clientName = value,
                              ),
                              const SizedBox(height: 16),
                              // Order Type / Size Dropdown
                              DropdownButtonFormField<String>(
                                value: selectedType,
                                decoration: InputDecoration(
                                  labelText: 'Order Type / Size',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.aspect_ratio_rounded,
                                  ),
                                ),
                                items: _sizes
                                    .where((s) => s != 'All')
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      selectedType = val;
                                    });
                                  }
                                },
                                onSaved: (value) =>
                                    selectedType = value ?? '1x1',
                              ),
                              const SizedBox(height: 16),
                              // Quoted Qty & Actual Qty Row
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Quoted Qty',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            SizeConstants.defaultBorderRadius -
                                                2,
                                          ),
                                        ),
                                      ),
                                      validator: (value) =>
                                          value == null || value.trim().isEmpty
                                          ? 'Enter quoted qty'
                                          : null,
                                      onSaved: (value) =>
                                          quotedQty = value!.trim(),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: TextFormField(
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Actual Qty',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            SizeConstants.defaultBorderRadius -
                                                2,
                                          ),
                                        ),
                                      ),
                                      validator: (value) =>
                                          value == null || value.trim().isEmpty
                                          ? 'Enter actual qty'
                                          : null,
                                      onSaved: (value) =>
                                          actualQty = value!.trim(),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Amount (₹)
                              TextFormField(
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Amount (₹)',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.currency_rupee_rounded,
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter amount'
                                    : null,
                                onSaved: (value) {
                                  final rawVal = value!.replaceAll(
                                    RegExp(r'[^0-9]'),
                                    '',
                                  );
                                  amount =
                                      '₹${rawVal.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
                                },
                              ),
                              const SizedBox(height: 16),
                              // Location / Delivery Address
                              TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Delivery Location',
                                  hintText: 'e.g. Gandhipuram, Coimbatore',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.location_on_rounded,
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter location'
                                    : null,
                                onSaved: (value) => location = value!.trim(),
                              ),
                              const SizedBox(height: 16),
                              // Dropdown Status
                              DropdownButtonFormField<String>(
                                value: status,
                                decoration: InputDecoration(
                                  labelText: 'Order Status',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.info_outline_rounded,
                                  ),
                                ),
                                items: _statuses
                                    .where((s) => s != 'All')
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      status = val;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (formKey.currentState!.validate()) {
                                      formKey.currentState!.save();
                                      final now = DateTime.now();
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
                                      final dateStr =
                                          '${now.day} ${months[now.month - 1]} ${now.year}';
                                      final newId =
                                          'ORD-${now.millisecondsSinceEpoch.toString().substring(7)}';

                                      FirestoreService().addOrder({
                                        'id': newId,
                                        'clientName': clientName ?? '',
                                        'product': selectedType,
                                        'qty': '$actualQty/$quotedQty',
                                        'amount': amount,
                                        'date': dateStr,
                                        'status': status,
                                        'location': location,
                                        'size': selectedType,
                                        'images': '',
                                        'comments': '',
                                      });
                                      Navigator.pop(context);
                                      SuccessDialog.show(
                                        context,
                                        'Order saved successfully!',
                                      );
                                    }
                                  },
                                  child: const Text('Save Order'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    ).then((_) {
      if (mounted) {
        final router = GoRouter.of(context);
        final currentPath = router.routerDelegate.currentConfiguration.uri.path;
        if (currentPath == RouterConstant.orderManagementRoute) {
          context.go(RouterConstant.orderManagementRoute);
        }
      }
    });
  }

  void _showOrderDetailSheet(Map<String, String> order) {
    final commentController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: false,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.98,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                final statusColor = _getStatusColor(order['status']!);

                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: ColorConstant.surface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    padding: const EdgeInsets.all(24.0),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order['id']!,
                                style: const TextStyle(
                                  fontSize: SizeConstants.textMedium,
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstant.textSecondary,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            order['clientName']!,
                            style: TextStyle(
                              fontSize: SizeConstants.textLarge,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order['product']!,
                            style: TextStyle(
                              fontSize: SizeConstants.textMedium,
                              fontWeight: FontWeight.w500,
                              color: ColorConstant.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Stats cards grid
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: ColorConstant.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: ColorConstant.border,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Quantity',
                                        style: TextStyle(
                                          fontSize: SizeConstants.textTiny,
                                          color: ColorConstant.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        order['qty']!.contains('/')
                                            ? 'Actual: ${order['qty']!.split('/')[0]}\nQuoted: ${order['qty']!.split('/')[1]}'
                                            : order['qty']!,
                                        style: const TextStyle(
                                          fontSize: SizeConstants.textTiny,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: ColorConstant.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: ColorConstant.border,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Amount',
                                        style: TextStyle(
                                          fontSize: SizeConstants.textTiny,
                                          color: ColorConstant.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        order['amount']!,
                                        style: const TextStyle(
                                          fontSize: SizeConstants.textVSmall,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: ColorConstant.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: ColorConstant.border,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Status',
                                        style: TextStyle(
                                          fontSize: SizeConstants.textTiny,
                                          color: ColorConstant.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          if (order['status'] == 'Printing')
                                            Container(
                                              width: 6,
                                              height: 6,
                                              margin: const EdgeInsets.only(
                                                right: 4,
                                              ),
                                              decoration: const BoxDecoration(
                                                color: Colors.blue,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          Text(
                                            order['status']!,
                                            style: TextStyle(
                                              fontSize:
                                                  SizeConstants.textVSmall,
                                              fontWeight: FontWeight.bold,
                                              color: statusColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Order Details Section
                          const Text(
                            'Order Information',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_rounded,
                                color: ColorConstant.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Ordered on ${order['date']}',
                                style: const TextStyle(
                                  fontSize: SizeConstants.textVSmall,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                color: ColorConstant.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Deliver to: ${order['location']}',
                                style: const TextStyle(
                                  fontSize: SizeConstants.textVSmall,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.aspect_ratio_rounded,
                                color: ColorConstant.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Size: ${_getOrderSize(order)}',
                                style: const TextStyle(
                                  fontSize: SizeConstants.textVSmall,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Drag to update status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Drag to Update Status',
                                style: TextStyle(
                                  fontSize: SizeConstants.textVSmall,
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withAlpha(20),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: statusColor.withAlpha(80),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  order['status']!.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: SizeConstants.textTiny,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          StatusDragTrack(
                            currentStatus: order['status']!,
                            orderDate: order['date']!,
                            statuses: const [
                              'Cancelled',
                              'Initiated',
                              'Designing',
                              'Printing',
                              'Delivered',
                              'Paid',
                            ],
                            onStatusChanged: (newStatus) {
                              setModalState(() {
                                order['status'] = newStatus;
                              });
                              setState(() {
                                _applyFilters();
                              });
                            },
                            getStatusColor: _getStatusColor,
                          ),
                          const SizedBox(height: 28),
                          // Design Attachments
                          const Text(
                            'Design Attachments',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Builder(
                            builder: (context) {
                              final imagesStr = order['images'] ?? '';
                              final imagesList = imagesStr.isNotEmpty
                                  ? imagesStr
                                        .split(';')
                                        .where((s) => s.isNotEmpty)
                                        .toList()
                                  : <String>[];

                              return SizedBox(
                                height: 80,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: imagesList.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index == imagesList.length) {
                                      return GestureDetector(
                                        onTap: () => _showAddImageDialog(
                                          context,
                                          setModalState,
                                          order,
                                        ),
                                        child: Container(
                                          width: 80,
                                          height: 80,
                                          margin: const EdgeInsets.only(
                                            right: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: ColorConstant.background,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: ColorConstant.border,
                                            ),
                                          ),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons
                                                    .add_photo_alternate_rounded,
                                                color: ColorConstant.primary,
                                                size: 24,
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                'Add Design',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  color: ColorConstant
                                                      .textSecondary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }

                                    final imageUrl = imagesList[index];
                                    return Stack(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _showImagePreviewDialog(
                                            context,
                                            imageUrl,
                                          ),
                                          child: Container(
                                            width: 80,
                                            height: 80,
                                            margin: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: ColorConstant.border,
                                              ),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                              child: imageUrl.startsWith('http')
                                                  ? Image.network(
                                                      imageUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) {
                                                            return const Center(
                                                              child: Icon(
                                                                Icons
                                                                    .broken_image_rounded,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                            );
                                                          },
                                                    )
                                                  : Image.file(
                                                      File(imageUrl),
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) {
                                                            return const Center(
                                                              child: Icon(
                                                                Icons
                                                                    .broken_image_rounded,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                            );
                                                          },
                                                    ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 4,
                                          right: 12,
                                          child: GestureDetector(
                                            onTap: () {
                                              imagesList.removeAt(index);
                                              final updated = imagesList.join(
                                                ';',
                                              );
                                              setModalState(() {
                                                order['images'] = updated;
                                              });
                                              setState(() {
                                                order['images'] = updated;
                                              });
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: const BoxDecoration(
                                                color: Colors.black54,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.close_rounded,
                                                size: 12,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 28),
                          // Comments & Updates
                          const Text(
                            'Comments & Updates',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Builder(
                            builder: (context) {
                              final commentsStr = order['comments'] ?? '';
                              final commentsList = commentsStr.isNotEmpty
                                  ? commentsStr
                                        .split(';')
                                        .where((s) => s.isNotEmpty)
                                        .toList()
                                  : <String>[];

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (commentsList.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8.0,
                                      ),
                                      child: Text(
                                        'No comments yet.',
                                        style: TextStyle(
                                          fontSize: SizeConstants.textVSmall,
                                          color: ColorConstant.textSecondary,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    )
                                  else
                                    ...commentsList.asMap().entries.map((
                                      entry,
                                    ) {
                                      final index = entry.key;
                                      final comment = entry.value;

                                      return GestureDetector(
                                        onLongPress: () {
                                          showDialog(
                                            context: context,
                                            builder: (dialogCtx) {
                                              return AlertDialog(
                                                title: const Text(
                                                  'Delete Comment',
                                                ),
                                                content: const Text(
                                                  'Are you sure you want to delete this comment?',
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          dialogCtx,
                                                        ),
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      commentsList.removeAt(
                                                        index,
                                                      );
                                                      setModalState(() {
                                                        order['comments'] =
                                                            commentsList.join(
                                                              ';',
                                                            );
                                                      });
                                                      setState(() {
                                                        order['comments'] =
                                                            commentsList.join(
                                                              ';',
                                                            );
                                                      });
                                                      Navigator.pop(dialogCtx);
                                                    },
                                                    child: const Text(
                                                      'Delete',
                                                      style: TextStyle(
                                                        color: Colors.red,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: ColorConstant.background,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: ColorConstant.border,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CircleAvatar(
                                                radius: 12,
                                                backgroundColor: ColorConstant
                                                    .primary
                                                    .withAlpha(30),
                                                child: const Text(
                                                  'A',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        ColorConstant.primary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  comment,
                                                  style: const TextStyle(
                                                    fontSize: SizeConstants
                                                        .textVSmall,
                                                    color: ColorConstant
                                                        .textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: commentController,
                                          decoration: InputDecoration(
                                            hintText: 'Add a comment...',
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 10,
                                                ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          style: const TextStyle(
                                            fontSize: SizeConstants.textVSmall,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.send_rounded,
                                          color: ColorConstant.primary,
                                        ),
                                        onPressed: () {
                                          final newComment = commentController
                                              .text
                                              .trim();
                                          if (newComment.isNotEmpty) {
                                            commentsList.add(newComment);
                                            setModalState(() {
                                              order['comments'] = commentsList
                                                  .join(';');
                                            });
                                            setState(() {
                                              order['comments'] = commentsList
                                                  .join(';');
                                            });
                                            commentController.clear();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showAddImageDialog(
    BuildContext context,
    StateSetter setModalState,
    Map<String, String> order,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Container(
          decoration: const BoxDecoration(
            color: ColorConstant.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: ColorConstant.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Add Image Attachment',
                style: TextStyle(
                  fontSize: SizeConstants.textMedium,
                  fontWeight: FontWeight.bold,
                  color: ColorConstant.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: ColorConstant.primary,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  final picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                  );
                  if (image != null) {
                    _addImageToOrder(image.path, setModalState, order);
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: ColorConstant.primary,
                ),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  final picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                  );
                  if (image != null) {
                    _addImageToOrder(image.path, setModalState, order);
                  }
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _addImageToOrder(
    String path,
    StateSetter setModalState,
    Map<String, String> order,
  ) {
    final imagesStr = order['images'] ?? '';
    final imagesList = imagesStr.isNotEmpty
        ? imagesStr.split(';').where((s) => s.isNotEmpty).toList()
        : <String>[];
    imagesList.add(path);
    final updated = imagesList.join(';');

    setModalState(() {
      order['images'] = updated;
    });
    setState(() {
      order['images'] = updated;
    });
  }

  void _showImagePreviewDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(dialogCtx),
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: imageUrl.startsWith('http')
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.broken_image_rounded,
                                  color: Colors.white,
                                ),
                              );
                            },
                          )
                        : Image.file(
                            File(imageUrl),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.broken_image_rounded,
                                  color: Colors.white,
                                ),
                              );
                            },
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

  @override
  Widget build(BuildContext context) {
    return CustomScreenLayout(
      title: 'Orders',
      subtitle: '${_filteredOrders.length} active campaigns',
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInSlide(
              delay: const Duration(milliseconds: 50),
              child: SearchFilterField(
                controller: _searchController,
                hintText: 'Search orders, clients...',
              ),
            ),
            const SizedBox(height: 16),
            // Status Chips Row
            FadeInSlide(
              delay: const Duration(milliseconds: 100),
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _statuses.length + 1,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == 1) {
                      final hasActiveSizeFilter = _selectedSize != 'All';
                      final labelText = hasActiveSizeFilter
                          ? 'Size: $_selectedSize'
                          : 'Size';
                      final isSelected = hasActiveSizeFilter;

                      return PopupMenuButton<String>(
                        key: _sizeMenuKey,
                        onSelected: (size) {
                          setState(() {
                            _selectedSize = size;
                          });
                          _applyFilters();
                        },
                        itemBuilder: (context) {
                          return _sizes.map((size) {
                            return PopupMenuItem<String>(
                              value: size,
                              child: Row(
                                children: [
                                  if (_selectedSize == size)
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: ColorConstant.primary,
                                    )
                                  else
                                    const SizedBox(width: 18),
                                  const SizedBox(width: 8),
                                  Text(size),
                                ],
                              ),
                            );
                          }).toList();
                        },
                        child: ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                labelText,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : ColorConstant.textSecondary,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: SizeConstants.textSemiSmall,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_drop_down_rounded,
                                size: 18,
                                color: isSelected
                                    ? Colors.white
                                    : ColorConstant.textSecondary,
                              ),
                            ],
                          ),
                          selected: isSelected,
                          selectedColor: ColorConstant.primary,
                          backgroundColor: ColorConstant.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.transparent
                                  : ColorConstant.border,
                              width: 1,
                            ),
                          ),
                          onSelected: (_) {
                            _sizeMenuKey.currentState?.showButtonMenu();
                          },
                        ),
                      );
                    }

                    final actualIndex = index > 1 ? index - 1 : index;
                    final status = _statuses[actualIndex];
                    final isSelected = actualIndex == 0
                        ? (_selectedStatus == 'All' && _selectedSize == 'All')
                        : _selectedStatus == status;
                    final statusColor = status == 'All'
                        ? ColorConstant.primary
                        : _getStatusColor(status);

                    return ChoiceChip(
                      label: Text(
                        '$status (${_getCount(status)})',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : ColorConstant.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: SizeConstants.textSemiSmall,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: statusColor,
                      backgroundColor: ColorConstant.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.transparent
                              : ColorConstant.border,
                          width: 1,
                        ),
                      ),
                      onSelected: (_) {
                        if (actualIndex == 0) {
                          setState(() {
                            _selectedStatus = 'All';
                            _selectedSize = 'All';
                          });
                          _applyFilters();
                        } else {
                          _onStatusSelected(status);
                        }
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Orders Cards List
            if (_filteredOrders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FloatAnimation(
                      child: Icon(
                        Icons.assignment_turned_in_rounded,
                        size: 48,
                        color: ColorConstant.textSecondary,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No orders found matching criteria',
                      style: TextStyle(
                        fontSize: SizeConstants.textVSmall,
                        color: ColorConstant.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              FadeInSlide(
                delay: const Duration(milliseconds: 150),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredOrders.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = _filteredOrders[index];
                    final statusColor = _getStatusColor(order['status']!);

                    return FadeInSlide(
                      delay: Duration(milliseconds: 200 + index * 30),
                      child: ScaleOnPress(
                        onTap: () => _showOrderDetailSheet(order),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: ColorConstant.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ColorConstant.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    order['id']!,
                                    style: const TextStyle(
                                      fontSize: SizeConstants.textTiny,
                                      fontWeight: FontWeight.bold,
                                      color: ColorConstant.textSecondary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withAlpha(20),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      children: [
                                        if (order['status'] == 'Printing')
                                          Container(
                                            width: 6,
                                            height: 6,
                                            margin: const EdgeInsets.only(
                                              right: 4,
                                            ),
                                            decoration: const BoxDecoration(
                                              color: Colors.blue,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        Text(
                                          order['status']!,
                                          style: TextStyle(
                                            fontSize:
                                                SizeConstants.textMicro + 1,
                                            fontWeight: FontWeight.bold,
                                            color: statusColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                order['clientName']!,
                                style: const TextStyle(
                                  fontSize: SizeConstants.textVSmall,
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                order['product']!,
                                style: const TextStyle(
                                  fontSize: SizeConstants.textTiny,
                                  color: ColorConstant.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${order['qty']} unit(s)',
                                    style: const TextStyle(
                                      fontSize: SizeConstants.textTiny,
                                      color: ColorConstant.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    order['amount']!,
                                    style: const TextStyle(
                                      fontSize: SizeConstants.textVSmall,
                                      fontWeight: FontWeight.bold,
                                      color: ColorConstant.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class StatusDragTrack extends StatefulWidget {
  final String currentStatus;
  final String orderDate;
  final List<String> statuses;
  final ValueChanged<String> onStatusChanged;
  final Color Function(String) getStatusColor;

  const StatusDragTrack({
    super.key,
    required this.currentStatus,
    required this.orderDate,
    required this.statuses,
    required this.onStatusChanged,
    required this.getStatusColor,
  });

  @override
  State<StatusDragTrack> createState() => _StatusDragTrackState();
}

class _StatusDragTrackState extends State<StatusDragTrack>
    with TickerProviderStateMixin {
  double? dragX;
  String? localStatus;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  late AnimationController _snapController;
  late Animation<double> _snapAnimation;
  double _snapStart = 0.0;
  double _snapTarget = 0.0;
  int _targetIndex = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.0, end: 8.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _snapAnimation = CurvedAnimation(
      parent: _snapController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _snapController.dispose();
    super.dispose();
  }

  Map<String, String> _getTimelineDateTime(
    int index,
    int activeIndex,
    String baseDate,
  ) {
    if (index > activeIndex) {
      return {'date': '—', 'time': '—'};
    }

    final parts = baseDate.split(' ');
    final dayStr = parts.isNotEmpty ? parts[0] : '24';
    final monthStr = parts.length > 1 ? parts[1] : 'Jun';
    final int baseDay = int.tryParse(dayStr) ?? 24;

    int simulatedDay = baseDay - (activeIndex - index);
    if (simulatedDay < 1) {
      simulatedDay = 1;
    }

    final formattedDate = '$simulatedDay $monthStr';

    final times = [
      '09:00 AM',
      '11:30 AM',
      '02:15 PM',
      '04:45 PM',
      '06:30 PM',
      '08:00 PM',
    ];
    final String formattedTime = times[index % times.length];

    return {'date': formattedDate, 'time': formattedTime};
  }

  @override
  Widget build(BuildContext context) {
    final currentStatus = localStatus ?? widget.currentStatus;
    final activeColor = widget.getStatusColor(currentStatus);
    final activeIndex = widget.statuses.indexOf(currentStatus);

    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        final stepWidth = trackWidth / (widget.statuses.length);

        return AnimatedBuilder(
          animation: Listenable.merge([_pulseAnimation, _snapAnimation]),
          builder: (context, child) {
            double thumbPositionX;
            if (_snapController.isAnimating) {
              thumbPositionX =
                  _snapStart +
                  (_snapTarget - _snapStart) * _snapAnimation.value;
            } else {
              thumbPositionX = dragX ?? (stepWidth * (activeIndex + 0.5) - 20);
            }

            return Column(
              children: [
                Container(
                  height: 52,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ColorConstant.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ColorConstant.border),
                  ),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      // Background Track Line
                      Positioned(
                        left: stepWidth * 0.5,
                        right: stepWidth * 0.5,
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: ColorConstant.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Active Progress Line
                      Positioned(
                        left: stepWidth * 0.5,
                        width: (thumbPositionX + 20 - (stepWidth * 0.5)).clamp(
                          0,
                          trackWidth,
                        ),
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: activeColor.withAlpha(120),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Node Dots
                      ...List.generate(widget.statuses.length, (index) {
                        final status = widget.statuses[index];
                        final bool isVisited = index <= activeIndex;
                        final nodeColor = isVisited
                            ? widget.getStatusColor(status)
                            : ColorConstant.textDisabled;

                        return Positioned(
                          left: stepWidth * (index + 0.5) - 6,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: nodeColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        );
                      }),

                      // Draggable Thumb
                      Positioned(
                        left: thumbPositionX,
                        child: GestureDetector(
                          onHorizontalDragStart: (details) {
                            _snapController.stop();
                            setState(() {
                              localStatus = widget.currentStatus;
                              dragX = stepWidth * (activeIndex + 0.5) - 20;
                            });
                          },
                          onHorizontalDragUpdate: (details) {
                            setState(() {
                              dragX = (dragX! + details.delta.dx).clamp(
                                stepWidth * 0.5 - 20,
                                trackWidth - stepWidth * 0.5 - 20,
                              );
                              final double relativeX = dragX! + 20;
                              int closestIndex =
                                  ((relativeX - (stepWidth * 0.5)) / stepWidth)
                                      .round()
                                      .clamp(0, widget.statuses.length - 1);
                              localStatus = widget.statuses[closestIndex];
                            });
                          },
                          onHorizontalDragEnd: (details) {
                            final double relativeX = dragX! + 20;
                            int closestIndex =
                                ((relativeX - (stepWidth * 0.5)) / stepWidth)
                                    .round()
                                    .clamp(0, widget.statuses.length - 1);

                            _snapStart = dragX!;
                            _snapTarget = stepWidth * (closestIndex + 0.5) - 20;
                            _targetIndex = closestIndex;

                            _snapController.forward(from: 0.0).then((_) {
                              widget.onStatusChanged(
                                widget.statuses[_targetIndex],
                              );
                              setState(() {
                                dragX = null;
                                localStatus = null;
                              });
                            });
                          },
                          onHorizontalDragCancel: () {
                            setState(() {
                              dragX = null;
                              localStatus = null;
                            });
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: activeColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: activeColor.withAlpha(100),
                                  blurRadius: 8 + _pulseAnimation.value,
                                  spreadRadius: _pulseAnimation.value * 0.3,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const Icon(
                              Icons.swap_horiz_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Timeline Dates, Status Labels, and Times under nodes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(widget.statuses.length, (index) {
                    final status = widget.statuses[index];
                    final isCurrent = status == currentStatus;
                    final bool isVisited = index <= activeIndex;
                    final dateTime = _getTimelineDateTime(
                      index,
                      activeIndex,
                      widget.orderDate,
                    );

                    return SizedBox(
                      width: stepWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dateTime['date']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 8,
                              color: isVisited
                                  ? ColorConstant.textSecondary
                                  : ColorConstant.textDisabled,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            status,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isCurrent ? 11 : 9.5,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isCurrent
                                  ? widget.getStatusColor(status)
                                  : ColorConstant.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateTime['time']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 8,
                              color: isVisited
                                  ? ColorConstant.textSecondary
                                  : ColorConstant.textDisabled,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
