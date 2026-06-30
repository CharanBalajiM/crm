import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';
import 'package:sba_crm/widgets/search_filter_field.dart';
import 'package:sba_crm/widgets/custom_screen_layout.dart';
import 'package:sba_crm/widgets/fade_in_slide.dart';
import 'package:sba_crm/widgets/scale_on_press.dart';
import 'package:sba_crm/widgets/float_animation.dart';
import 'package:sba_crm/widgets/success_dialog.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'package:sba_crm/services/firestore_service.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerManagementScreen extends StatefulWidget {
  final String? action;
  const CustomerManagementScreen({super.key, this.action});

  @override
  State<CustomerManagementScreen> createState() =>
      _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends State<CustomerManagementScreen> {
  List<Map<String, String>> _allCustomersList = [];
  List<Map<String, String>> get _allCustomers => _allCustomersList;
  StreamSubscription? _customersSubscription;

  List<Map<String, String>> _filteredCustomers = [];
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = [
    'All',
    'School',
    'College',
    'Hospital',
    'Corporate',
    'Retail',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _customersSubscription = FirestoreService().getCustomersStream().listen((
      customers,
    ) {
      if (mounted) {
        setState(() {
          _allCustomersList = customers;
        });
        _applyFilters();
      }
    });
    if (widget.action == 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showAddCustomerSheet();
      });
    }
  }

  @override
  void didUpdateWidget(covariant CustomerManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.action == 'add' && oldWidget.action != 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showAddCustomerSheet();
      });
    }
  }

  @override
  void dispose() {
    _customersSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCustomers = _allCustomers.where((customer) {
        final matchesSearch =
            customer['name']!.toLowerCase().contains(query) ||
            customer['category']!.toLowerCase().contains(query);
        final matchesCategory =
            _selectedCategory == 'All' ||
            customer['category'] == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _applyFilters();
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'College':
        return Colors.indigo;
      case 'Hospital':
        return Colors.red;
      case 'School':
        return Colors.teal;
      case 'Corporate':
        return Colors.blue;
      case 'Retail':
        return Colors.amber.shade800;
      default:
        return Colors.blueGrey;
    }
  }

  void _showAddCustomerSheet() {
    final formKey = GlobalKey<FormState>();
    String name = '';
    List<Map<String, String>> contacts = [
      {'name': '', 'phone': ''},
    ];
    String email = '';
    String category = 'Corporate';
    String totalBilling = '₹0';
    String ordersCount = '0 Orders';
    String address = '';
    String location = '';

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
                                    'Add New Customer',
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
                              // Customer Name Field
                              TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Customer/Company Name',
                                  hintText: 'e.g., Apex Labs',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.business_rounded,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter customer name';
                                  }
                                  return null;
                                },
                                onSaved: (value) => name = value!.trim(),
                              ),
                              const SizedBox(height: 16),
                              // Dropdown for Category
                              DropdownButtonFormField<String>(
                                value: category,
                                decoration: InputDecoration(
                                  labelText: 'Category',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.category_rounded,
                                  ),
                                ),
                                items: _categories
                                    .where((cat) => cat != 'All')
                                    .map(
                                      (cat) => DropdownMenuItem(
                                        value: cat,
                                        child: Text(cat),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setModalState(() {
                                      category = value;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              // Dynamic Contacts Section
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Contact Numbers',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: SizeConstants.textVSmall,
                                      color: ColorConstant.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...List.generate(contacts.length, (index) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12.0,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              initialValue:
                                                  contacts[index]['name'],
                                              decoration: InputDecoration(
                                                labelText: 'Contact Name',
                                                hintText: 'e.g. Balaji',
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        SizeConstants
                                                                .defaultBorderRadius -
                                                            2,
                                                      ),
                                                ),
                                              ),
                                              onChanged: (val) {
                                                contacts[index]['name'] = val
                                                    .trim();
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: TextFormField(
                                              initialValue:
                                                  contacts[index]['phone'],
                                              keyboardType: TextInputType.phone,
                                              decoration: InputDecoration(
                                                labelText: 'Phone Number',
                                                hintText: 'e.g. 9876543210',
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        SizeConstants
                                                                .defaultBorderRadius -
                                                            2,
                                                      ),
                                                ),
                                              ),
                                              validator: (value) {
                                                if (index == 0 &&
                                                    (value == null ||
                                                        value.trim().isEmpty)) {
                                                  return 'Enter primary number';
                                                }
                                                return null;
                                              },
                                              onChanged: (val) {
                                                contacts[index]['phone'] = val
                                                    .trim();
                                              },
                                            ),
                                          ),
                                          if (contacts.length > 1) ...[
                                            const SizedBox(width: 8),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_rounded,
                                                color: Colors.red,
                                              ),
                                              onPressed: () {
                                                setModalState(() {
                                                  contacts.removeAt(index);
                                                });
                                              },
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  }),
                                  TextButton.icon(
                                    icon: const Icon(
                                      Icons.add_rounded,
                                      color: ColorConstant.primary,
                                    ),
                                    label: const Text(
                                      'Add Contact Number',
                                      style: TextStyle(
                                        color: ColorConstant.primary,
                                      ),
                                    ),
                                    onPressed: () {
                                      setModalState(() {
                                        contacts.add({'name': '', 'phone': ''});
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Email Address (Optional)
                              TextFormField(
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: 'Email Address (Optional)',
                                  hintText: 'name@company.com',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(Icons.email_rounded),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return null;
                                  }
                                  if (!RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                  ).hasMatch(value)) {
                                    return 'Please enter a valid email address';
                                  }
                                  return null;
                                },
                                onSaved: (value) => email = value!.trim(),
                              ),
                              const SizedBox(height: 16),
                              // Address Field (Required)
                              TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Address (Required)',
                                  hintText: 'Street, Suite, Landmark',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.home_work_rounded,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter address';
                                  }
                                  return null;
                                },
                                onSaved: (value) =>
                                    address = value != null ? value.trim() : '',
                              ),
                              const SizedBox(height: 16),
                              // Location Field / Google Maps Integrations
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        labelText: 'Location / Maps link',
                                        hintText: 'Paste link or search coords',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            SizeConstants.defaultBorderRadius -
                                                2,
                                          ),
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.pin_drop_rounded,
                                        ),
                                      ),
                                      onSaved: (value) => location =
                                          value != null ? value.trim() : '',
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: ColorConstant.primary.withAlpha(
                                        20,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.map_rounded,
                                        color: ColorConstant.primary,
                                      ),
                                      onPressed: () async {
                                        final Uri url = Uri.parse(
                                          'https://www.google.com/maps',
                                        );
                                        if (await canLaunchUrl(url)) {
                                          await launchUrl(
                                            url,
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        }
                                      },
                                      tooltip: 'Open Google Maps',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Optional billing information
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Total Billing (Optional)',
                                        hintText: 'e.g. 50000',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            SizeConstants.defaultBorderRadius -
                                                2,
                                          ),
                                        ),
                                      ),
                                      onSaved: (value) {
                                        if (value != null && value.isNotEmpty) {
                                          final numStr = value.replaceAll(
                                            RegExp(r'[^0-9]'),
                                            '',
                                          );
                                          if (numStr.isNotEmpty) {
                                            final numVal =
                                                int.tryParse(numStr) ?? 0;
                                            totalBilling =
                                                '₹${numVal.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: TextFormField(
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Total Orders (Optional)',
                                        hintText: 'e.g. 5',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            SizeConstants.defaultBorderRadius -
                                                2,
                                          ),
                                        ),
                                      ),
                                      onSaved: (value) {
                                        if (value != null && value.isNotEmpty) {
                                          final count =
                                              int.tryParse(value) ?? 0;
                                          ordersCount = '$count Orders';
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (formKey.currentState!.validate()) {
                                      formKey.currentState!.save();

                                      final initials = name
                                          .split(' ')
                                          .take(2)
                                          .map(
                                            (e) => e.isNotEmpty
                                                ? e[0].toUpperCase()
                                                : '',
                                          )
                                          .join();

                                      // Format contacts list into phone string: "Name1: Phone1; Name2: Phone2"
                                      final contactStrings = contacts
                                          .where((c) => c['phone']!.isNotEmpty)
                                          .map(
                                            (c) => c['name']!.isEmpty
                                                ? c['phone']!
                                                : '${c['name']}: ${c['phone']}',
                                          )
                                          .join('; ');

                                      FirestoreService().addCustomer({
                                        'name': name,
                                        'initials': initials.isEmpty
                                            ? 'C'
                                            : initials,
                                        'category': category,
                                        'phone': contactStrings,
                                        'email': email.isEmpty
                                            ? 'Not Specified'
                                            : email,
                                        'ordersCount': ordersCount,
                                        'activeOrders': '0',
                                        'totalBilling': totalBilling,
                                        'address': address,
                                        'location': location.isEmpty
                                            ? 'Not Specified'
                                            : location,
                                      });

                                      setState(() {
                                        _applyFilters();
                                      });
                                      Navigator.pop(context);
                                      SuccessDialog.show(
                                        context,
                                        'Customer saved successfully!',
                                      );
                                    }
                                  },
                                  child: const Text('Save Customer'),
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
        if (currentPath == RouterConstant.customerManagementRoute) {
          context.go(RouterConstant.customerManagementRoute);
        }
      }
    });
  }

  Widget _buildWorkSampleCard(String title, Color color, IconData icon) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withAlpha(150), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(icon, size: 60, color: Colors.white12),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: SizeConstants.textTiny,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPastOrderRow(
    String title,
    String status,
    String date,
    String amount,
    Color statusColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorConstant.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: SizeConstants.textVSmall,
                    color: ColorConstant.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: SizeConstants.textTiny,
                    color: ColorConstant.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: SizeConstants.textVSmall,
                  color: ColorConstant.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: SizeConstants.textMicro,
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCustomerDetailSheet(Map<String, String> customer) {
    final catColor = _getCategoryColor(customer['category']!);
    final commentController = TextEditingController();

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
                final commentsList =
                    customer['comments'] != null &&
                        customer['comments']!.isNotEmpty
                    ? customer['comments']!.split(';')
                    : <String>[];

                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () {
                    FocusScope.of(context).unfocus();
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: ColorConstant.surface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Customer Profile',
                                style: TextStyle(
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
                          Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: catColor.withAlpha(20),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: catColor, width: 2),
                                ),
                                child: Center(
                                  child: Text(
                                    customer['initials']!,
                                    style: TextStyle(
                                      fontSize: SizeConstants.textMedium,
                                      fontWeight: FontWeight.bold,
                                      color: catColor,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customer['name']!,
                                      style: TextStyle(
                                        fontSize: SizeConstants.textMedium,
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
                                        color: catColor.withAlpha(20),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        customer['category']!,
                                        style: TextStyle(
                                          fontSize: SizeConstants.textMicro + 1,
                                          fontWeight: FontWeight.bold,
                                          color: catColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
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
                                      const AutoSizeText(
                                        'Total Billing',
                                        style: TextStyle(
                                          fontSize: SizeConstants.textTiny,
                                          color: ColorConstant.textSecondary,
                                        ),
                                        maxLines: 1,
                                        minFontSize: 6,
                                      ),
                                      const SizedBox(height: 4),
                                      AutoSizeText(
                                        customer['totalBilling']!,
                                        style: const TextStyle(
                                          fontSize: SizeConstants.textVSmall,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textPrimary,
                                        ),
                                        maxLines: 1,
                                        minFontSize: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: InkWell(
                                  onTap:
                                      customer['activeOrders'] == '0' ||
                                          customer['activeOrders'] == null
                                      ? null
                                      : () {
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Opening active orders for ${customer['name']}',
                                              ),
                                            ),
                                          );
                                        },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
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
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Expanded(
                                              child: AutoSizeText(
                                                'Active Orders',
                                                style: TextStyle(
                                                  fontSize:
                                                      SizeConstants.textTiny,
                                                  color: ColorConstant
                                                      .textSecondary,
                                                ),
                                                maxLines: 1,
                                                minFontSize: 6,
                                              ),
                                            ),
                                            if (customer['activeOrders'] !=
                                                    '0' &&
                                                customer['activeOrders'] !=
                                                    null) ...[
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: Color.fromARGB(
                                                    255,
                                                    95,
                                                    215,
                                                    99,
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            AutoSizeText(
                                              customer['activeOrders']!,
                                              style: const TextStyle(
                                                fontSize:
                                                    SizeConstants.textVSmall,
                                                fontWeight: FontWeight.bold,
                                                color: ColorConstant.primary,
                                              ),
                                              maxLines: 1,
                                              minFontSize: 8,
                                            ),
                                            if (customer['activeOrders'] !=
                                                    '0' &&
                                                customer['activeOrders'] !=
                                                    null) ...[
                                              const SizedBox(height: 4),
                                              const Icon(
                                                Icons.chevron_right_rounded,
                                                size: 20,
                                                color:
                                                    ColorConstant.textSecondary,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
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
                                      const AutoSizeText(
                                        'Total Orders',
                                        style: TextStyle(
                                          fontSize: SizeConstants.textTiny,
                                          color: ColorConstant.textSecondary,
                                        ),
                                        maxLines: 1,
                                        minFontSize: 6,
                                      ),
                                      const SizedBox(height: 4),
                                      AutoSizeText(
                                        customer['ordersCount']!.split(' ')[0],
                                        style: const TextStyle(
                                          fontSize: SizeConstants.textVSmall,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textPrimary,
                                        ),
                                        maxLines: 1,
                                        minFontSize: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Comments & Updates',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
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
                            ...commentsList.asMap().entries.map((entry) {
                              final index = entry.key;
                              final comment = entry.value;

                              return GestureDetector(
                                onLongPress: () {
                                  showDialog(
                                    context: context,
                                    builder: (dialogCtx) {
                                      return AlertDialog(
                                        title: const Text('Delete Comment'),
                                        content: const Text(
                                          'Are you sure you want to delete this comment?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dialogCtx),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              commentsList.removeAt(index);
                                              setState(() {
                                                customer['comments'] =
                                                    commentsList.join(';');
                                              });
                                              setModalState(() {});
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
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: ColorConstant.background,
                                    borderRadius: BorderRadius.circular(10),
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
                                        backgroundColor: ColorConstant.primary
                                            .withAlpha(30),
                                        child: const Text(
                                          'A',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: ColorConstant.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          comment,
                                          style: const TextStyle(
                                            fontSize: SizeConstants.textVSmall,
                                            color: ColorConstant.textPrimary,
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
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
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
                                  final newComment = commentController.text
                                      .trim();
                                  if (newComment.isNotEmpty) {
                                    commentsList.add(newComment);
                                    setModalState(() {
                                      customer['comments'] = commentsList.join(
                                        ';',
                                      );
                                    });
                                    setState(() {
                                      customer['comments'] = commentsList.join(
                                        ';',
                                      );
                                    });
                                    commentController.clear();
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Contact & Location Details',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.phone_rounded,
                                color: ColorConstant.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  customer['phone']!.contains(';')
                                      ? customer['phone']!
                                            .split('; ')
                                            .join('\n')
                                      : customer['phone']!,
                                  style: const TextStyle(
                                    fontSize: SizeConstants.textVSmall,
                                    color: ColorConstant.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.email_rounded,
                                color: ColorConstant.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                customer['email']!,
                                style: const TextStyle(
                                  fontSize: SizeConstants.textVSmall,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.home_work_rounded,
                                color: ColorConstant.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  customer['address'] ??
                                      'SF 230, Main Road, Near Junction',
                                  style: const TextStyle(
                                    fontSize: SizeConstants.textVSmall,
                                    color: ColorConstant.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                color: ColorConstant.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: InkWell(
                                  onTap:
                                      (customer['location'] != null &&
                                          (customer['location']!.startsWith(
                                                'http',
                                              ) ||
                                              customer['location']!.contains(
                                                'maps',
                                              )))
                                      ? () async {
                                          final uri = Uri.parse(
                                            customer['location']!,
                                          );
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(
                                              uri,
                                              mode: LaunchMode
                                                  .externalApplication,
                                            );
                                          }
                                        }
                                      : null,
                                  child: Text(
                                    customer['location'] ?? 'Not Specified',
                                    style: TextStyle(
                                      fontSize: SizeConstants.textVSmall,
                                      color:
                                          (customer['location'] != null &&
                                              (customer['location']!.startsWith(
                                                    'http',
                                                  ) ||
                                                  customer['location']!
                                                      .contains('maps')))
                                          ? Colors.blue
                                          : ColorConstant.textPrimary,
                                      decoration:
                                          (customer['location'] != null &&
                                              (customer['location']!.startsWith(
                                                    'http',
                                                  ) ||
                                                  customer['location']!
                                                      .contains('maps')))
                                          ? TextDecoration.underline
                                          : TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(
                                    Icons.phone_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Call'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(
                                    Icons.email_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Email'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Opening chat with ${customer['name']}',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Chat'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueGrey.shade700,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Opening location map for ${customer['name']}',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.map_rounded, size: 16),
                                  label: const Text('Map'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal.shade700,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Past Work Samples',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 100,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _buildWorkSampleCard(
                                  'Banner Design',
                                  Colors.teal,
                                  Icons.photo_size_select_actual_rounded,
                                ),
                                _buildWorkSampleCard(
                                  'Brochure Print',
                                  Colors.indigo,
                                  Icons.menu_book_rounded,
                                ),
                                _buildWorkSampleCard(
                                  'Sunpack Board',
                                  Colors.orange,
                                  Icons.dashboard_rounded,
                                ),
                                _buildWorkSampleCard(
                                  'LED Board',
                                  Colors.purple,
                                  Icons.lightbulb_rounded,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Past Order History',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Column(
                            children: [
                              _buildPastOrderRow(
                                'Flyer Printing & Distribution',
                                'Completed',
                                '12 May 2026',
                                '₹12,500',
                                Colors.green,
                              ),
                              _buildPastOrderRow(
                                'T-Shirt Branding (150 Nos)',
                                'Completed',
                                '05 Apr 2026',
                                '₹45,000',
                                Colors.green,
                              ),
                              _buildPastOrderRow(
                                'Brochure Design & Print',
                                'Cancelled',
                                '10 Jan 2026',
                                '₹5,000',
                                Colors.red,
                              ),
                            ],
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

  @override
  Widget build(BuildContext context) {
    return CustomScreenLayout(
      title: 'Customers',
      subtitle: '${_filteredCustomers.length} active profiles',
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
                hintText: 'Search by client name, category...',
              ),
            ),
            const SizedBox(height: 16),
            // Category Filter Chips
            FadeInSlide(
              delay: const Duration(milliseconds: 100),
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _selectedCategory == cat;
                    final catColor = cat == 'All'
                        ? ColorConstant.primary
                        : _getCategoryColor(cat);

                    return ChoiceChip(
                      label: Text(
                        cat,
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
                      selectedColor: catColor,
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
                      onSelected: (selected) {
                        if (selected) {
                          _onCategorySelected(cat);
                        }
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            _filteredCustomers.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const FloatAnimation(
                            child: Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: ColorConstant.textDisabled,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No customers found',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : FadeInSlide(
                    delay: const Duration(milliseconds: 150),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      clipBehavior: Clip.antiAlias,
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: _filteredCustomers.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          indent: 72,
                          endIndent: 16,
                          color: ColorConstant.divider,
                        ),
                        itemBuilder: (context, index) {
                          final customer = _filteredCustomers[index];
                          final cat = customer['category']!;
                          final catColor = _getCategoryColor(cat);

                          return FadeInSlide(
                            delay: Duration(milliseconds: 200 + index * 30),
                            child: ScaleOnPress(
                              onTap: () => _showCustomerDetailSheet(customer),
                              child: Container(
                                color: Colors.transparent,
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
                                          colors: [
                                            catColor,
                                            catColor.withAlpha(50),
                                          ],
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
                                            fontSize:
                                                SizeConstants.textSemiSmall,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    // Aligned Info & Billing Column
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AutoSizeText(
                                            customer['name']!,
                                            style: const TextStyle(
                                              fontSize:
                                                  SizeConstants.textVSmall,
                                              fontWeight: FontWeight.bold,
                                              color: ColorConstant.textPrimary,
                                            ),
                                            maxLines: 1,
                                            minFontSize: 6,
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 1.5,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: catColor.withAlpha(20),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: AutoSizeText(
                                                  cat,
                                                  style: TextStyle(
                                                    fontSize:
                                                        SizeConstants.textMicro,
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
                                                  fontSize:
                                                      SizeConstants.textVSmall,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      ColorConstant.textPrimary,
                                                ),
                                                maxLines: 1,
                                                minFontSize: 6,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.shopping_bag_outlined,
                                                    size: 13,
                                                    color: ColorConstant
                                                        .textSecondary
                                                        .withValues(alpha: 0.7),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  AutoSizeText(
                                                    customer['ordersCount']!,
                                                    style: const TextStyle(
                                                      fontSize: SizeConstants
                                                          .textSemiSmall,
                                                      color: ColorConstant
                                                          .textSecondary,
                                                    ),
                                                    maxLines: 1,
                                                    minFontSize: 6,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(width: 12),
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
                            ),
                          );
                        },
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
