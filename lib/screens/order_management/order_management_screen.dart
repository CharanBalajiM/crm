// ignore_for_file: deprecated_member_use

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
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path_helper;

class OrderManagementScreen extends StatefulWidget {
  final String? action;
  final String? orderId;
  const OrderManagementScreen({super.key, this.action, this.orderId});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  String? _lastOpenedOrderId;
  List<Map<String, String>> _allOrdersList = [];
  List<Map<String, String>> get _allOrders => _allOrdersList;
  StreamSubscription? _ordersSubscription;

  List<Map<String, String>> _allCustomersList = [];
  StreamSubscription? _customersSubscription;

  List<Map<String, String>> _filteredOrders = [];
  String _selectedStatus = 'All';
  bool _sortNewestFirst = true;
  bool _sanitized = false;
  final TextEditingController _searchController = TextEditingController();
  final List<String> _statuses = [
    'All',
    'Initiated',
    'Designing',
    'Printing',
    'Delivered',
    'Billed',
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
    'Autotop',
  ];

  final GlobalKey<PopupMenuButtonState<String>> _sizeMenuKey = GlobalKey();

  String _selectedCategory = 'All';
  final List<String> _categories = const [
    'All',
    'School',
    'College',
    'Corporate',
    'Other',
  ];
  final GlobalKey<PopupMenuButtonState<String>> _categoryMenuKey = GlobalKey();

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
        _sanitizeOrderIds(orders);

        if (widget.orderId != null &&
            widget.orderId!.isNotEmpty &&
            widget.orderId != _lastOpenedOrderId) {
          final matched = orders.firstWhere(
            (o) =>
                o['id'] == widget.orderId ||
                o['firestore_id'] == widget.orderId,
            orElse: () => {},
          );
          if (matched.isNotEmpty) {
            _lastOpenedOrderId = widget.orderId;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showOrderDetailSheet(matched);
            });
          }
        }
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
    if (widget.orderId != null &&
        widget.orderId!.isNotEmpty &&
        widget.orderId != _lastOpenedOrderId &&
        _allOrdersList.isNotEmpty) {
      final matched = _allOrdersList.firstWhere(
        (o) => o['id'] == widget.orderId || o['firestore_id'] == widget.orderId,
        orElse: () => {},
      );
      if (matched.isNotEmpty) {
        _lastOpenedOrderId = widget.orderId;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showOrderDetailSheet(matched);
        });
      }
    }
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    _customersSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  DateTime _parseDateString(String dateStr) {
    try {
      final parts = dateStr.trim().split(' ');
      if (parts.length < 3) return DateTime.fromMillisecondsSinceEpoch(0);
      final day = int.tryParse(parts[0]) ?? 1;
      final monthStr = parts[1];
      final year = int.tryParse(parts[2]) ?? 2026;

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
      final month = months.indexOf(monthStr) + 1;
      return DateTime(year, month > 0 ? month : 1, day);
    } catch (e) {
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
  }

  void _sanitizeOrderIds(List<Map<String, String>> orders) async {
    if (_sanitized || orders.isEmpty) return;

    bool hasRandomIds = false;
    for (final o in orders) {
      final idStr = o['id'] ?? '';
      final numVal = int.tryParse(idStr.replaceAll(RegExp(r'\D'), '')) ?? 0;
      if (numVal > 10000) {
        hasRandomIds = true;
        break;
      }
    }

    if (!hasRandomIds) {
      _sanitized = true;
      return;
    }

    _sanitized = true;

    final sorted = List<Map<String, String>>.from(orders);
    sorted.sort((a, b) {
      final dateA = _parseDateString(a['date'] ?? '');
      final dateB = _parseDateString(b['date'] ?? '');
      final cmp = dateA.compareTo(dateB);
      if (cmp != 0) return cmp;
      final numA =
          int.tryParse((a['id'] ?? '').replaceAll(RegExp(r'\D'), '')) ?? 0;
      final numB =
          int.tryParse((b['id'] ?? '').replaceAll(RegExp(r'\D'), '')) ?? 0;
      return numA.compareTo(numB);
    });

    for (int i = 0; i < sorted.length; i++) {
      final o = sorted[i];
      final newSeqId = 'ORD-${i + 1}';
      final docId = o['firestore_id'];
      if (docId != null && o['id'] != newSeqId) {
        await FirestoreService().updateOrder(docId, o['id']!, {'id': newSeqId});
      }
    }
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

        final clientName = order['clientName'] ?? '';
        final customer = _allCustomersList.firstWhere(
          (c) => c['name'] == clientName,
          orElse: () => {},
        );
        final clientCategory = customer['category'] ?? '';
        final matchesCategory =
            _selectedCategory == 'All' || clientCategory == _selectedCategory;

        return matchesSearch && matchesStatus && matchesSize && matchesCategory;
      }).toList();

      _filteredOrders.sort((a, b) {
        final idAStr = a['id'] ?? '';
        final idBStr = b['id'] ?? '';
        final idA = int.tryParse(idAStr.replaceAll(RegExp(r'\D'), '')) ?? 0;
        final idB = int.tryParse(idBStr.replaceAll(RegExp(r'\D'), '')) ?? 0;
        return _sortNewestFirst ? idB.compareTo(idA) : idA.compareTo(idB);
      });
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

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'School':
        return Colors.blue;
      case 'College':
        return Colors.orange;
      case 'Corporate':
        return Colors.indigo;
      default:
        return Colors.deepPurple;
    }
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

  String _formatDateTime(DateTime dt) {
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
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute $ampm';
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
    String initialPaid = '';
    String paymentMethod = 'GPay';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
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
                                  hintText: 'e.g. Gandhipuram',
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
                              // Initial Paid Amount (Optional)
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Initial Paid Amount',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            SizeConstants.defaultBorderRadius -
                                                2,
                                          ),
                                        ),
                                      ),
                                      onSaved: (value) {
                                        initialPaid = value != null
                                            ? value.trim().replaceAll(
                                                RegExp(r'[^0-9]'),
                                                '',
                                              )
                                            : '';
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      value: paymentMethod,
                                      decoration: InputDecoration(
                                        labelText: 'Payment Method',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            SizeConstants.defaultBorderRadius -
                                                2,
                                          ),
                                        ),
                                      ),
                                      items:
                                          const [
                                            'GPay',
                                            'Cash',
                                            'NEFT',
                                            'Cheque',
                                          ].map((method) {
                                            return DropdownMenuItem(
                                              value: method,
                                              child: Text(method),
                                            );
                                          }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          paymentMethod = val;
                                        }
                                      },
                                    ),
                                  ),
                                ],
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
                                      int nextNum = 1;
                                      if (_allOrdersList.isNotEmpty) {
                                        for (final o in _allOrdersList) {
                                          final idStr = o['id'] ?? '';
                                          final numVal =
                                              int.tryParse(
                                                idStr.replaceAll(
                                                  RegExp(r'\D'),
                                                  '',
                                                ),
                                              ) ??
                                              0;
                                          if (numVal >= nextNum) {
                                            nextNum = numVal + 1;
                                          }
                                        }
                                      }
                                      final newId = 'ORD-$nextNum';

                                      final nowStr = _formatDateTime(now);
                                      int paidVal =
                                          int.tryParse(initialPaid) ?? 0;
                                      String paidAmountStr =
                                          '₹${paidVal.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}';

                                      String paymentsStr = '';
                                      if (paidVal > 0) {
                                        paymentsStr =
                                            '$paidVal|$nowStr|$paymentMethod';
                                      }

                                      int totalAmountVal =
                                          int.tryParse(
                                            amount.replaceAll(
                                              RegExp(r'[^0-9]'),
                                              '',
                                            ),
                                          ) ??
                                          0;
                                      if (paidVal >= totalAmountVal &&
                                          totalAmountVal > 0) {
                                        status = 'Paid';
                                      }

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
                                        'paidAmount': paidAmountStr,
                                        'payments': paymentsStr,
                                        'status_date_$status': nowStr,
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

  void _showEditOrderSheet(Map<String, String> order) {
    final formKey = GlobalKey<FormState>();
    String? clientName = order['clientName'];
    String selectedType = _getOrderSize(order);

    final qtyParts = (order['qty'] ?? '').split('/');
    String actualQty = qtyParts.isNotEmpty ? qtyParts[0] : '';
    String quotedQty = qtyParts.length > 1 ? qtyParts[1] : '';

    String amount = (order['amount'] ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    String location = order['location'] ?? '';
    String status = order['status'] ?? 'Initiated';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.98,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                // Ensure clientName exists in _allCustomersList
                final customerExists = _allCustomersList.any(
                  (c) => c['name'] == clientName,
                );
                if (!customerExists && _allCustomersList.isNotEmpty) {
                  clientName = _allCustomersList.first['name'];
                } else if (_allCustomersList.isEmpty) {
                  clientName = null;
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
                                    'Edit Order',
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
                                onSaved: (val) => clientName = val,
                              ),
                              const SizedBox(height: 16),
                              // Product / Board Size Type Dropdown
                              DropdownButtonFormField<String>(
                                value: _sizes.contains(selectedType)
                                    ? selectedType
                                    : '1x1',
                                decoration: InputDecoration(
                                  labelText: 'Board/Product Type',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.photo_size_select_large_rounded,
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
                                      initialValue: quotedQty,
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
                                      initialValue: actualQty,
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
                                initialValue: amount,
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
                                initialValue: location,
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
                                value: _statuses.contains(status)
                                    ? status
                                    : 'Initiated',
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
                                onSaved: (val) => status = val ?? 'Initiated',
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (formKey.currentState!.validate()) {
                                      formKey.currentState!.save();
                                      FirestoreService().updateOrder(
                                        order['firestore_id'],
                                        order['id'] ?? '',
                                        {
                                          'clientName': clientName ?? '',
                                          'product': selectedType,
                                          'qty': '$actualQty/$quotedQty',
                                          'amount': amount,
                                          'status': status,
                                          'location': location,
                                          'size': selectedType,
                                        },
                                      );
                                      Navigator.pop(context);
                                      SuccessDialog.show(
                                        context,
                                        'Order updated successfully!',
                                      );
                                    }
                                  },
                                  child: const Text('Update Order'),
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
    );
  }

  void _showOrderDetailSheet(Map<String, String> order) {
    final commentController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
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
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_rounded,
                                        color: ColorConstant.primary,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _showEditOrderSheet(order);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                context.go(
                                  '${RouterConstant.customerManagementRoute}?customerName=${Uri.encodeComponent(order['clientName']!)}',
                                );
                              },
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      order['clientName']!,
                                      style: TextStyle(
                                        fontSize: SizeConstants.textLarge,
                                        fontWeight: FontWeight.bold,
                                        color: ColorConstant.primary,
                                        decoration: TextDecoration.underline,
                                        decorationColor: ColorConstant.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.open_in_new_rounded,
                                      size: 18,
                                      color: ColorConstant.primary,
                                    ),
                                  ],
                                ),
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
                                              ? 'Quoted: ${order['qty']!.split('/')[1]}\nActual: ${order['qty']!.split('/')[0]}'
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
                                    (order['status'] == 'Delivered'
                                            ? 'Delivering'
                                            : order['status']!)
                                        .toUpperCase(),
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
                              order: order,
                              statuses: const [
                                'Cancelled',
                                'Initiated',
                                'Designing',
                                'Printing',
                                'Delivered',
                                'Billed',
                                'Paid',
                              ],
                              onStatusChanged: (newStatus) async {
                                if (newStatus == order['status']) return;

                                int totalVal =
                                    int.tryParse(
                                      order['amount']?.replaceAll(
                                            RegExp(r'[^0-9]'),
                                            '',
                                          ) ??
                                          '',
                                    ) ??
                                    0;
                                int paidVal =
                                    int.tryParse(
                                      order['paidAmount']?.replaceAll(
                                            RegExp(r'[^0-9]'),
                                            '',
                                          ) ??
                                          '',
                                    ) ??
                                    0;
                                int remainingBalance = totalVal - paidVal;

                                if (newStatus == 'Paid' &&
                                    remainingBalance > 0) {
                                  final settle = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogCtx) => AlertDialog(
                                      title: const Text(
                                        'Settle Remaining Balance?',
                                      ),
                                      content: Text(
                                        'This order is not fully paid (Remaining: ₹${remainingBalance.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}).\n\nWould you like to record a payment of ₹${remainingBalance.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")} now to mark it as Paid?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogCtx, false),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogCtx, true),
                                          child: const Text('Settle Balance'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (settle == true) {
                                    final nowStr = _formatDateTime(
                                      DateTime.now(),
                                    );
                                    String newPaymentLog =
                                        '$remainingBalance|$nowStr|Cash';
                                    String updatedPayments =
                                        order['payments'] != null &&
                                            order['payments']!.isNotEmpty
                                        ? '${order['payments']};$newPaymentLog'
                                        : newPaymentLog;

                                    setModalState(() {
                                      order['status'] = 'Paid';
                                      order['paidAmount'] = order['amount']!;
                                      order['payments'] = updatedPayments;
                                      order['status_date_Paid'] = nowStr;
                                    });
                                    setState(() {
                                      _applyFilters();
                                    });
                                    await FirestoreService().updateOrder(
                                      order['firestore_id'],
                                      order['id'] ?? '',
                                      {
                                        'status': 'Paid',
                                        'paidAmount': order['amount']!,
                                        'payments': updatedPayments,
                                        'status_date_Paid': nowStr,
                                      },
                                    );
                                  } else {
                                    setModalState(() {});
                                  }
                                  return;
                                }

                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (dialogCtx) => AlertDialog(
                                    title: const Text('Update Status'),
                                    content: Text(
                                      'Are you sure you want to change the status to $newStatus?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogCtx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogCtx, true),
                                        child: const Text('Confirm'),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirmed == true) {
                                  final nowStr = _formatDateTime(
                                    DateTime.now(),
                                  );
                                  setModalState(() {
                                    order['status'] = newStatus;
                                    order['status_date_$newStatus'] = nowStr;
                                  });
                                  setState(() {
                                    _applyFilters();
                                  });
                                  await FirestoreService().updateOrder(
                                    order['firestore_id'],
                                    order['id'] ?? '',
                                    {
                                      'status': newStatus,
                                      'status_date_$newStatus': nowStr,
                                    },
                                  );
                                } else {
                                  setModalState(() {});
                                }
                              },
                              getStatusColor: _getStatusColor,
                            ),
                            const SizedBox(height: 24),
                            // Payment Summary Section
                            Builder(
                              builder: (context) {
                                int totalVal =
                                    int.tryParse(
                                      order['amount']?.replaceAll(
                                            RegExp(r'[^0-9]'),
                                            '',
                                          ) ??
                                          '',
                                    ) ??
                                    0;
                                int paidVal =
                                    int.tryParse(
                                      order['paidAmount']?.replaceAll(
                                            RegExp(r'[^0-9]'),
                                            '',
                                          ) ??
                                          '',
                                    ) ??
                                    0;
                                int remainingBalance = totalVal - paidVal;
                                final paymentsStr = order['payments'] ?? '';
                                final paymentsList = paymentsStr.isNotEmpty
                                    ? paymentsStr
                                          .split(';')
                                          .where((s) => s.isNotEmpty)
                                          .toList()
                                    : <String>[];

                                String formatRupee(int val) {
                                  return '₹${val.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}';
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Payment Summary',
                                          style: TextStyle(
                                            fontSize: SizeConstants.textVSmall,
                                            fontWeight: FontWeight.bold,
                                            color: ColorConstant.textPrimary,
                                          ),
                                        ),
                                        if (remainingBalance > 0)
                                          TextButton.icon(
                                            icon: const Icon(
                                              Icons.add_card_rounded,
                                              size: 16,
                                            ),
                                            label: const Text(
                                              'Record Payment',
                                              style: TextStyle(fontSize: 12),
                                            ),
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  ColorConstant.primary,
                                              padding: EdgeInsets.zero,
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            onPressed: () =>
                                                _showRecordPaymentDialog(
                                                  context,
                                                  setModalState,
                                                  order,
                                                ),
                                          )
                                        else
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green.withAlpha(20),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.green.withAlpha(
                                                  80,
                                                ),
                                              ),
                                            ),
                                            child: const Text(
                                              'FULLY PAID',
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: ColorConstant.background,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: ColorConstant.border,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Total Amount',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: ColorConstant
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    formatRupee(totalVal),
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: ColorConstant
                                                          .textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  const Text(
                                                    'Paid Amount',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: ColorConstant
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    formatRupee(paidVal),
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          remainingBalance == 0
                                                          ? Colors.green
                                                          : Colors.orange,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  const Text(
                                                    'Remaining',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: ColorConstant
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    formatRupee(
                                                      remainingBalance,
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          remainingBalance == 0
                                                          ? ColorConstant
                                                                .textSecondary
                                                          : Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          if (totalVal > 0) ...[
                                            const SizedBox(height: 14),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                value: (paidVal / totalVal)
                                                    .clamp(0.0, 1.0),
                                                backgroundColor:
                                                    ColorConstant.border,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(
                                                      remainingBalance == 0
                                                          ? Colors.green
                                                          : ColorConstant
                                                                .primary,
                                                    ),
                                                minHeight: 6,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (paymentsList.isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Payment History',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ListView.separated(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: paymentsList.length,
                                        separatorBuilder: (context, index) =>
                                            const SizedBox(height: 8),
                                        itemBuilder: (context, idx) {
                                          final parts = paymentsList[idx].split(
                                            '|',
                                          );
                                          final amt =
                                              int.tryParse(parts[0]) ?? 0;
                                          final date = parts.length > 1
                                              ? parts[1]
                                              : '—';
                                          final method = parts.length > 2
                                              ? parts[2]
                                              : 'GPay';

                                          return GestureDetector(
                                            onLongPress: () => _deletePayment(
                                              context,
                                              idx,
                                              paymentsList,
                                              order,
                                              setModalState,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: ColorConstant.background,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: ColorConstant.border,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 6,
                                                              vertical: 2,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: ColorConstant
                                                              .primary
                                                              .withAlpha(15),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                4,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          method,
                                                          style: const TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: ColorConstant
                                                                .primary,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 10),
                                                      Text(
                                                        date,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          color: ColorConstant
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Text(
                                                    '+ ${formatRupee(amt)}',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 28),
                            // Design Attachments
                            _buildAttachmentSection(
                              context: context,
                              setModalState: setModalState,
                              order: order,
                              label: 'Design Attachments',
                              addButtonLabel: 'Add Design',
                              fieldKey: 'images',
                            ),
                            const SizedBox(height: 20),
                            // Print Attachments
                            _buildAttachmentSection(
                              context: context,
                              setModalState: setModalState,
                              order: order,
                              label: 'Print Attachments',
                              addButtonLabel: 'Add Print',
                              fieldKey: 'print_attachments',
                            ),
                            const SizedBox(height: 20),
                            // Delivery Attachments
                            _buildAttachmentSection(
                              context: context,
                              setModalState: setModalState,
                              order: order,
                              label: 'Delivery Attachments',
                              addButtonLabel: 'Add Delivery',
                              fieldKey: 'delivery_attachments',
                            ),
                            const SizedBox(height: 20),
                            // Bill Attachments
                            _buildAttachmentSection(
                              context: context,
                              setModalState: setModalState,
                              order: order,
                              label: 'Bill Attachments',
                              addButtonLabel: 'Add Bill',
                              fieldKey: 'bill_attachments',
                            ),
                            const SizedBox(height: 20),
                            // Payment Attachments
                            _buildAttachmentSection(
                              context: context,
                              setModalState: setModalState,
                              order: order,
                              label: 'Payment Attachments',
                              addButtonLabel: 'Add Payment',
                              fieldKey: 'payment_attachments',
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
                                        final commentRaw = entry.value;
                                        final parts = commentRaw.split('|');
                                        final commentText = parts[0];
                                        final commentTime = parts.length > 1
                                            ? parts[1]
                                            : '';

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
                                                      child: const Text(
                                                        'Cancel',
                                                      ),
                                                    ),
                                                    TextButton(
                                                      onPressed: () async {
                                                        commentsList.removeAt(
                                                          index,
                                                        );
                                                        final updatedComments =
                                                            commentsList.join(
                                                              ';',
                                                            );
                                                        setModalState(() {
                                                          order['comments'] =
                                                              updatedComments;
                                                        });
                                                        setState(() {
                                                          order['comments'] =
                                                              updatedComments;
                                                        });
                                                        Navigator.pop(
                                                          dialogCtx,
                                                        );

                                                        await FirestoreService()
                                                            .updateOrder(
                                                              order['firestore_id'],
                                                              order['id'] ?? '',
                                                              {
                                                                'comments':
                                                                    updatedComments,
                                                              },
                                                            );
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
                                              borderRadius:
                                                  BorderRadius.circular(10),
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
                                                    'YOU',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          ColorConstant.primary,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        commentText,
                                                        style: const TextStyle(
                                                          fontSize:
                                                              SizeConstants
                                                                  .textVSmall,
                                                          color: ColorConstant
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                      if (commentTime
                                                          .isNotEmpty) ...[
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        Text(
                                                          commentTime,
                                                          style: const TextStyle(
                                                            fontSize: 8,
                                                            color: ColorConstant
                                                                .textSecondary,
                                                          ),
                                                        ),
                                                      ],
                                                    ],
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
                                              fontSize:
                                                  SizeConstants.textVSmall,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.send_rounded,
                                            color: ColorConstant.primary,
                                          ),
                                          onPressed: () async {
                                            final newComment = commentController
                                                .text
                                                .trim();
                                            if (newComment.isNotEmpty) {
                                              final nowStr = _formatDateTime(
                                                DateTime.now(),
                                              );
                                              final commentWithTime =
                                                  '$newComment|$nowStr';
                                              commentsList.add(commentWithTime);
                                              final updatedComments =
                                                  commentsList.join(';');

                                              setModalState(() {
                                                order['comments'] =
                                                    updatedComments;
                                              });
                                              setState(() {
                                                order['comments'] =
                                                    updatedComments;
                                              });
                                              commentController.clear();

                                              await FirestoreService()
                                                  .updateOrder(
                                                    order['firestore_id'],
                                                    order['id'] ?? '',
                                                    {
                                                      'comments':
                                                          updatedComments,
                                                    },
                                                  );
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
          ),
        );
      },
    );
  }

  void _deletePayment(
    BuildContext context,
    int idx,
    List<String> paymentsList,
    Map<String, String> order,
    StateSetter setModalState,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Payment Record'),
        content: const Text(
          'Are you sure you want to delete this payment history record? This will reduce the total paid amount for this order.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final remainingPayments = List<String>.from(paymentsList);
      remainingPayments.removeAt(idx);
      final updatedPayments = remainingPayments.join(';');

      int newPaidAmt = 0;
      for (var p in remainingPayments) {
        final parts = p.split('|');
        newPaidAmt += int.tryParse(parts[0]) ?? 0;
      }

      final totalAmountVal =
          int.tryParse(
            order['amount']?.replaceAll(RegExp(r'[^0-9]'), '') ?? '',
          ) ??
          0;

      String updatedStatus = order['status'] ?? 'Initiated';
      if (updatedStatus == 'Paid' && newPaidAmt < totalAmountVal) {
        updatedStatus = 'Billed';
      }

      final updatedFields = {
        'payments': updatedPayments,
        'paidAmount': newPaidAmt.toString(),
        'status': updatedStatus,
      };

      await FirestoreService().updateOrder(
        order['firestore_id'],
        order['id'] ?? '',
        updatedFields,
      );

      setModalState(() {
        order['payments'] = updatedPayments;
        order['paidAmount'] = newPaidAmt.toString();
        order['status'] = updatedStatus;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment history record deleted.')),
        );
      }
    }
  }

  void _showRecordPaymentDialog(
    BuildContext context,
    StateSetter setModalState,
    Map<String, String> order,
  ) {
    final formKey = GlobalKey<FormState>();
    String amountStr = '';
    String paymentMethod = 'GPay';

    int totalVal =
        int.tryParse(
          order['amount']?.replaceAll(RegExp(r'[^0-9]'), '') ?? '',
        ) ??
        0;
    int paidVal =
        int.tryParse(
          order['paidAmount']?.replaceAll(RegExp(r'[^0-9]'), '') ?? '',
        ) ??
        0;
    int remainingBalance = totalVal - paidVal;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Record Payment'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Remaining Balance: ₹${remainingBalance.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount Paid (₹)',
                    border: OutlineInputBorder(),
                  ),
                  initialValue: remainingBalance.toString(),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter amount';
                    }
                    final amt = int.tryParse(value.trim()) ?? 0;
                    if (amt <= 0) return 'Amount must be greater than 0';
                    if (amt > remainingBalance) {
                      return 'Cannot exceed remaining balance';
                    }
                    return null;
                  },
                  onSaved: (value) => amountStr = value!.trim(),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: paymentMethod,
                  decoration: const InputDecoration(
                    labelText: 'Payment Method',
                    border: OutlineInputBorder(),
                  ),
                  items: const ['GPay', 'Cash', 'Bank Transfer', 'Cheque'].map((
                    method,
                  ) {
                    return DropdownMenuItem(value: method, child: Text(method));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      paymentMethod = val;
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  Navigator.pop(context);

                  int newPayAmt = int.tryParse(amountStr) ?? 0;
                  int updatedPaidVal = paidVal + newPayAmt;
                  String updatedPaidStr =
                      '₹${updatedPaidVal.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}';

                  final nowStr = _formatDateTime(DateTime.now());
                  String newPaymentLog = '$newPayAmt|$nowStr|$paymentMethod';
                  String updatedPayments =
                      order['payments'] != null && order['payments']!.isNotEmpty
                      ? '${order['payments']};$newPaymentLog'
                      : newPaymentLog;

                  String updatedStatus = order['status'] ?? 'Initiated';
                  if (updatedPaidVal >= totalVal) {
                    updatedStatus = 'Paid';
                  }

                  setModalState(() {
                    order['paidAmount'] = updatedPaidStr;
                    order['payments'] = updatedPayments;
                    order['status'] = updatedStatus;
                    if (updatedStatus == 'Paid') {
                      order['status_date_Paid'] = nowStr;
                    }
                  });

                  setState(() {
                    _applyFilters();
                  });

                  await FirestoreService()
                      .updateOrder(order['firestore_id'], order['id'] ?? '', {
                        'paidAmount': updatedPaidStr,
                        'payments': updatedPayments,
                        'status': updatedStatus,
                        if (updatedStatus == 'Paid') 'status_date_Paid': nowStr,
                      });
                }
              },
              child: const Text('Record'),
            ),
          ],
        );
      },
    );
  }

  void _showAddImageDialog(
    BuildContext context,
    StateSetter setModalState,
    Map<String, String> order,
    String fieldKey,
  ) {
    final typeName = fieldKey == 'images'
        ? 'Design'
        : fieldKey == 'print_attachments'
        ? 'Print'
        : fieldKey == 'bill_attachments'
        ? 'Bill'
        : 'Payment';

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
                'Add $typeName Attachment',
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
                    imageQuality: 70,
                    maxWidth: 1200,
                  );
                  if (image != null) {
                    _addImageToOrder(
                      image.path,
                      setModalState,
                      order,
                      fieldKey,
                    );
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
                    imageQuality: 70,
                    maxWidth: 1200,
                  );
                  if (image != null) {
                    _addImageToOrder(
                      image.path,
                      setModalState,
                      order,
                      fieldKey,
                    );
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
    String fieldKey,
  ) async {
    String finalPath = path;
    try {
      final File tempFile = File(path);
      if (await tempFile.exists()) {
        final appDocDir = await getApplicationDocumentsDirectory();
        final attachmentsDir = Directory('${appDocDir.path}/attachments');
        if (!await attachmentsDir.exists()) {
          await attachmentsDir.create(recursive: true);
        }
        final filename = path_helper.basename(path);
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final File localFile = await tempFile.copy(
          '${attachmentsDir.path}/${timestamp}_$filename',
        );
        finalPath = localFile.path;
      }
    } catch (e) {
      debugPrint('Error copying file to permanent directory: $e');
    }

    final imagesStr = order[fieldKey] ?? '';
    final imagesList = imagesStr.isNotEmpty
        ? imagesStr.split(';').where((s) => s.isNotEmpty).toList()
        : <String>[];
    imagesList.add(finalPath);
    final updated = imagesList.join(';');

    setModalState(() {
      order[fieldKey] = updated;
    });
    setState(() {
      order[fieldKey] = updated;
    });

    await FirestoreService().updateOrder(
      order['firestore_id'],
      order['id'] ?? '',
      {fieldKey: updated},
    );
  }

  Widget _buildAttachmentSection({
    required BuildContext context,
    required StateSetter setModalState,
    required Map<String, String> order,
    required String label,
    required String addButtonLabel,
    required String fieldKey,
  }) {
    final imagesStr = order[fieldKey] ?? '';
    final imagesList = imagesStr.isNotEmpty
        ? imagesStr.split(';').where((s) => s.isNotEmpty).toList()
        : <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: SizeConstants.textVSmall,
            fontWeight: FontWeight.bold,
            color: ColorConstant.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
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
                    fieldKey,
                  ),
                  child: Container(
                    width: 80,
                    height: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: ColorConstant.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ColorConstant.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_photo_alternate_rounded,
                          color: ColorConstant.primary,
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          addButtonLabel,
                          style: const TextStyle(
                            fontSize: 9,
                            color: ColorConstant.textSecondary,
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
                    onTap: () => _showImagePreviewDialog(context, imageUrl),
                    child: Container(
                      width: 80,
                      height: 80,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ColorConstant.border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: imageUrl.startsWith('http')
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.broken_image_rounded,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              )
                            : Image.file(
                                File(imageUrl),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.broken_image_rounded,
                                      color: Colors.grey,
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
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Attachment'),
                            content: const Text(
                              'Are you sure you want to delete this attachment permanently?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          imagesList.removeAt(index);
                          final updated = imagesList.join(';');
                          setModalState(() {
                            order[fieldKey] = updated;
                          });
                          setState(() {
                            order[fieldKey] = updated;
                          });
                          await FirestoreService().updateOrder(
                            order['firestore_id'],
                            order['id'] ?? '',
                            {fieldKey: updated},
                          );
                        }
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
        ),
      ],
    );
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
              child: Row(
                children: [
                  Expanded(
                    child: SearchFilterField(
                      controller: _searchController,
                      hintText: 'Search orders, clients...',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: ColorConstant.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ColorConstant.border),
                    ),
                    child: IconButton(
                      icon: Icon(
                        _sortNewestFirst
                            ? Icons.south_rounded
                            : Icons.north_rounded,
                        color: ColorConstant.primary,
                        size: 20,
                      ),
                      tooltip: _sortNewestFirst
                          ? 'Newest First'
                          : 'Oldest First',
                      onPressed: () {
                        setState(() {
                          _sortNewestFirst = !_sortNewestFirst;
                          _applyFilters();
                        });
                      },
                    ),
                  ),
                ],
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
                  itemCount: _statuses.length + 2,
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

                    if (index == 2) {
                      final hasActiveCategoryFilter =
                          _selectedCategory != 'All';
                      final labelText = hasActiveCategoryFilter
                          ? 'Category: $_selectedCategory'
                          : 'Category';
                      final isSelected = hasActiveCategoryFilter;

                      return PopupMenuButton<String>(
                        key: _categoryMenuKey,
                        onSelected: (category) {
                          setState(() {
                            _selectedCategory = category;
                          });
                          _applyFilters();
                        },
                        itemBuilder: (context) {
                          return _categories.map((category) {
                            return PopupMenuItem<String>(
                              value: category,
                              child: Row(
                                children: [
                                  if (_selectedCategory == category)
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: ColorConstant.primary,
                                    )
                                  else
                                    const SizedBox(width: 18),
                                  const SizedBox(width: 8),
                                  Text(category),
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
                            _categoryMenuKey.currentState?.showButtonMenu();
                          },
                        ),
                      );
                    }

                    final actualIndex = index == 0 ? 0 : index - 2;
                    final status = _statuses[actualIndex];
                    final isSelected = actualIndex == 0
                        ? (_selectedStatus == 'All' &&
                              _selectedSize == 'All' &&
                              _selectedCategory == 'All')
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
                            _selectedCategory = 'All';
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
                                  GlowingStatusBadge(
                                    status: order['status']!,
                                    statusColor: statusColor,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Builder(
                                builder: (context) {
                                  final clientName = order['clientName'] ?? '';
                                  final customer = _allCustomersList.firstWhere(
                                    (c) => c['name'] == clientName,
                                    orElse: () => {},
                                  );
                                  final clientCategory =
                                      customer['category'] ?? '';

                                  return Row(
                                    children: [
                                      Text(
                                        clientName,
                                        style: const TextStyle(
                                          fontSize: SizeConstants.textVSmall,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textPrimary,
                                        ),
                                      ),
                                      if (clientCategory.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getCategoryColor(
                                              clientCategory,
                                            ).withAlpha(15),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            border: Border.all(
                                              color: _getCategoryColor(
                                                clientCategory,
                                              ).withAlpha(60),
                                              width: 0.5,
                                            ),
                                          ),
                                          child: Text(
                                            clientCategory,
                                            style: TextStyle(
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                              color: _getCategoryColor(
                                                clientCategory,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  );
                                },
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
  final Map<String, String> order;
  final List<String> statuses;
  final ValueChanged<String> onStatusChanged;
  final Color Function(String) getStatusColor;

  const StatusDragTrack({
    super.key,
    required this.order,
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

  String _getStatusLabel(String status, String currentStatus) {
    if (status == 'Cancelled') return 'Cancelled';
    if (status == 'Initiated') return 'Initiated';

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
    String status,
    int index,
    int activeIndex,
  ) {
    final savedDateTime = widget.order['status_date_$status'];
    if (savedDateTime != null && savedDateTime.isNotEmpty) {
      final parts = savedDateTime.split(', ');
      return {'date': parts[0], 'time': parts.length > 1 ? parts[1] : '—'};
    }

    if (index > activeIndex) {
      return {'date': '—', 'time': '—'};
    }

    // Fallback for pre-existing orders or 'Initiated' status
    if (status == 'Initiated') {
      return {'date': widget.order['date'] ?? '—', 'time': '09:00 AM'};
    }

    return {'date': '—', 'time': '—'};
  }

  @override
  Widget build(BuildContext context) {
    final currentStatus =
        localStatus ?? (widget.order['status'] ?? 'Initiated');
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
                              localStatus =
                                  widget.order['status'] ?? 'Initiated';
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
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ColorConstant.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ColorConstant.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 16,
                            color: ColorConstant.textSecondary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Status Progression & Timeline',
                            style: TextStyle(
                              fontSize: SizeConstants.textSemiSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24, color: ColorConstant.divider),
                      ...widget.statuses.map((status) {
                        final index = widget.statuses.indexOf(status);
                        final dateTime = _getTimelineDateTime(
                          status,
                          index,
                          activeIndex,
                        );
                        final bool isVisited = index <= activeIndex;
                        final bool isCurrent = status == currentStatus;
                        final String label = _getStatusLabel(
                          status,
                          currentStatus,
                        );
                        final bool hasTime = dateTime['time'] != '—';

                        Color stepColor = isVisited
                            ? widget.getStatusColor(status)
                            : ColorConstant.textDisabled;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: stepColor,
                                  shape: BoxShape.circle,
                                  boxShadow: isCurrent
                                      ? [
                                          BoxShadow(
                                            color: stepColor.withAlpha(80),
                                            blurRadius: 6,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: SizeConstants.textVSmall,
                                    fontWeight: isCurrent
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isCurrent
                                        ? stepColor
                                        : (isVisited
                                              ? ColorConstant.textPrimary
                                              : ColorConstant.textDisabled),
                                  ),
                                ),
                              ),
                              if (isVisited && hasTime)
                                Text(
                                  '${dateTime['date']} at ${dateTime['time']}',
                                  style: const TextStyle(
                                    fontSize: SizeConstants.textTiny,
                                    color: ColorConstant.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class GlowingStatusBadge extends StatefulWidget {
  final String status;
  final Color statusColor;

  const GlowingStatusBadge({
    super.key,
    required this.status,
    required this.statusColor,
  });

  @override
  State<GlowingStatusBadge> createState() => _GlowingStatusBadgeState();
}

class _GlowingStatusBadgeState extends State<GlowingStatusBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        final double value = _glowAnimation.value;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: widget.statusColor.withOpacity(0.12 * value),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: widget.statusColor.withOpacity(0.4 * value),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.statusColor.withOpacity(0.2 * value),
                blurRadius: 4 * value,
                spreadRadius: 0.5 * value,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.status == 'Printing')
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: widget.statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                widget.status == 'Delivered' ? 'Delivering' : widget.status,
                style: TextStyle(
                  fontSize: SizeConstants.textMicro + 1,
                  fontWeight: FontWeight.bold,
                  color: widget.statusColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
