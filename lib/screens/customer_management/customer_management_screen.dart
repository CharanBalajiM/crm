import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';

class CustomerManagementScreen extends StatefulWidget {
  const CustomerManagementScreen({super.key});

  @override
  State<CustomerManagementScreen> createState() =>
      _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends State<CustomerManagementScreen> {
  final List<Map<String, String>> _allCustomers = [
    {
      'name': 'ABC Engineering College',
      'initials': 'AE',
      'category': 'College',
      'phone': '+91 98765 43210',
      'email': 'contact@abc.edu',
      'ordersCount': '12 Orders',
      'totalBilling': '₹1,80,000000000',
    },
    {
      'name': 'Sri Krishna Hospital',
      'initials': 'SK',
      'category': 'Hospital',
      'phone': '+91 94432 10987',
      'email': 'info@srikrishna.org',
      'ordersCount': '4 Orders',
      'totalBilling': '₹48,000',
    },
    {
      'name': 'Vignesh School',
      'initials': 'VS',
      'category': 'School',
      'phone': '+91 95001 23456',
      'email': 'admin@vignesh.edu',
      'ordersCount': '8 Orders',
      'activeOrders': '0',
      'totalBilling': '₹62,000',
    },
    {
      'name': 'Kova Brands',
      'initials': 'KB',
      'category': 'Corporate',
      'phone': '+91 99944 55667',
      'email': 'marketing@kova.com',
      'ordersCount': '15 Orders',
      'activeOrders': '3',
      'totalBilling': '₹2,50,000',
    },
    {
      'name': 'Sun Retailers',
      'initials': 'SR',
      'category': 'Retail',
      'phone': '+91 91234 56789',
      'email': 'orders@sunretail.in',
      'ordersCount': '3 Orders',
      'activeOrders': '1',
      'totalBilling': '₹18,000',
    },
  ];

  List<Map<String, String>> _filteredCustomers = [];
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = [
    'All',
    'College',
    'Hospital',
    'School',
    'Corporate',
    'Retail',
  ];

  @override
  void initState() {
    super.initState();
    _filteredCustomers = List.from(_allCustomers);
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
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
    String phone = '';
    String email = '';
    String category = 'Corporate';
    String totalBilling = '₹0';
    String ordersCount = '0 Orders';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorConstant.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 24.0,
              ),
              child: SingleChildScrollView(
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            prefixIcon: const Icon(Icons.business_rounded),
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
                            prefixIcon: const Icon(Icons.category_rounded),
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
                        // Phone Number
                        TextFormField(
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Phone Number',
                            hintText: '+91 XXXXX XXXXX',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SizeConstants.defaultBorderRadius - 2,
                              ),
                            ),
                            prefixIcon: const Icon(Icons.phone_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter phone number';
                            }
                            return null;
                          },
                          onSaved: (value) => phone = value!.trim(),
                        ),
                        const SizedBox(height: 16),
                        // Email Address
                        TextFormField(
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email Address',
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
                              return 'Please enter email address';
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
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Total Billing (₹)',
                                  hintText: 'e.g. 50000',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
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
                                      final numVal = int.tryParse(numStr) ?? 0;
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
                                  labelText: 'Total Orders',
                                  hintText: 'e.g. 5',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      SizeConstants.defaultBorderRadius - 2,
                                    ),
                                  ),
                                ),
                                onSaved: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    final count = int.tryParse(value) ?? 0;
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

                                setState(() {
                                  _allCustomers.insert(0, {
                                    'name': name,
                                    'initials': initials.isEmpty
                                        ? 'C'
                                        : initials,
                                    'category': category,
                                    'phone': phone,
                                    'email': email,
                                    'ordersCount': ordersCount,
                                    'activeOrders': '0',
                                    'totalBilling': totalBilling,
                                  });
                                  _applyFilters();
                                });
                                Navigator.pop(context);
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
            );
          },
        );
      },
    );
  }

  void _showCustomerDetailSheet(Map<String, String> customer) {
    final catColor = _getCategoryColor(customer['category']!);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorConstant.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with close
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
                // Customer Basic Header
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
                // Stats Overview Cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColorConstant.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: ColorConstant.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColorConstant.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: ColorConstant.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AutoSizeText(
                              'Active Orders',
                              style: TextStyle(
                                fontSize: SizeConstants.textTiny,
                                color: ColorConstant.textSecondary,
                              ),
                              maxLines: 1,
                              minFontSize: 6,
                            ),
                            const SizedBox(height: 4),
                            AutoSizeText(
                              customer['activeOrders']!,
                              style: const TextStyle(
                                fontSize: SizeConstants.textVSmall,
                                fontWeight: FontWeight.bold,
                                color: ColorConstant.primary,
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
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColorConstant.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: ColorConstant.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                // Contact Details Section
                Text(
                  'Contact Details',
                  style: TextStyle(
                    fontSize: SizeConstants.textVSmall,
                    fontWeight: FontWeight.bold,
                    color: ColorConstant.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                // Phone item
                Row(
                  children: [
                    const Icon(
                      Icons.phone_rounded,
                      color: ColorConstant.textSecondary,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      customer['phone']!,
                      style: const TextStyle(
                        fontSize: SizeConstants.textVSmall,
                        color: ColorConstant.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Email item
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
                const SizedBox(height: 28),
                // Action Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.phone_rounded, size: 16),
                        label: const Text('Call Client'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.email_outlined, size: 16),
                        label: const Text('Email Client'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with count and Add CTA
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customers',
                    style: TextStyle(
                      fontSize: SizeConstants.textLarge,
                      fontWeight: FontWeight.bold,
                      color: ColorConstant.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_filteredCustomers.length} active profiles',
                    style: TextStyle(
                      fontSize: SizeConstants.textVSmall,
                      color: ColorConstant.textSecondary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _showAddCustomerSheet,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Client'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  textStyle: const TextStyle(
                    fontSize: SizeConstants.textVSmall,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Styled Search Input
          Container(
            decoration: BoxDecoration(
              color: ColorConstant.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ColorConstant.border),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by client name, category...',
                hintStyle: TextStyle(
                  color: ColorConstant.textDisabled,
                  fontSize: SizeConstants.textVSmall,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: ColorConstant.textSecondary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          size: 18,
                          color: ColorConstant.textSecondary,
                        ),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Category Filter Chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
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
          const SizedBox(height: 16),
          // Main Customers Card List
          Expanded(
            child: _filteredCustomers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: ColorConstant.textDisabled,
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
                  )
                : Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    clipBehavior: Clip.antiAlias,
                    child: ListView.separated(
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

                        return InkWell(
                          onTap: () => _showCustomerDetailSheet(customer),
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
                                        fontSize: SizeConstants.textSemiSmall,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Info Column
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AutoSizeText(
                                        customer['name']!,
                                        style: const TextStyle(
                                          fontSize: SizeConstants.textVSmall,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textPrimary,
                                        ),
                                        maxLines: 1,
                                        minFontSize: 11,
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: catColor.withAlpha(20),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              cat,
                                              style: TextStyle(
                                                fontSize:
                                                    SizeConstants.textMicro,
                                                fontWeight: FontWeight.bold,
                                                color: catColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.shopping_bag_outlined,
                                            size: 13,
                                            color: ColorConstant.textSecondary
                                                .withValues(alpha: 0.7),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            customer['ordersCount']!,
                                            style: const TextStyle(
                                              fontSize:
                                                  SizeConstants.textSemiSmall,
                                              color:
                                                  ColorConstant.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Billing Info
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'TOTAL BILLING',
                                      style: TextStyle(
                                        fontSize: SizeConstants.textMicro - 1,
                                        fontWeight: FontWeight.bold,
                                        color: ColorConstant.textSecondary
                                            .withValues(alpha: 0.8),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    AutoSizeText(
                                      maxLines: 1,
                                      customer['totalBilling']!,
                                      style: const TextStyle(
                                        fontSize: SizeConstants.textVSmall,
                                        fontWeight: FontWeight.bold,
                                        color: ColorConstant.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 4),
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
                  ),
          ),
        ],
      ),
    );
  }
}
