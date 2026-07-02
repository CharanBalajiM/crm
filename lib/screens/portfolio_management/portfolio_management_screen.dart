import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';
import 'package:sba_crm/widgets/search_filter_field.dart';
import 'package:sba_crm/widgets/custom_screen_layout.dart';
import 'package:sba_crm/widgets/fade_in_slide.dart';
import 'package:sba_crm/widgets/scale_on_press.dart';
import 'package:sba_crm/widgets/float_animation.dart';
import 'dart:async';
import 'dart:convert';
import 'package:sba_crm/services/firestore_service.dart';

class PortfolioManagementScreen extends StatefulWidget {
  final String? action;
  const PortfolioManagementScreen({super.key, this.action});

  @override
  State<PortfolioManagementScreen> createState() =>
      _PortfolioManagementScreenState();
}

class _PortfolioManagementScreenState extends State<PortfolioManagementScreen> {
  List<Map<String, String>> _allProjectsList = [];
  List<Map<String, String>> get _allProjects => _allProjectsList;
  List<Map<String, String>> _allOrdersList = [];
  List<Map<String, String>> _allCustomersList = [];
  StreamSubscription? _ordersSubscription;
  StreamSubscription? _customersSubscription;

  final GlobalKey<PopupMenuButtonState<String>> _sizeMenuKey = GlobalKey();
  final GlobalKey<PopupMenuButtonState<String>> _categoryMenuKey = GlobalKey();

  List<Map<String, String>> _filteredProjects = [];
  String _selectedSize = 'All';
  String _selectedCategory = 'All';
  bool _sortNewestFirst = true;
  final TextEditingController _searchController = TextEditingController();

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

  final List<String> _categories = const [
    'All',
    'School',
    'College',
    'Corporate',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _ordersSubscription = FirestoreService().getOrdersStream().listen((orders) {
      if (mounted) {
        setState(() {
          _allOrdersList = orders;
          _allProjectsList = _generateProjectsFromOrders(orders);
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
          _allProjectsList = _generateProjectsFromOrders(_allOrdersList);
        });
        _applyFilters();
      }
    });
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    _customersSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> _generateProjectsFromOrders(
    List<Map<String, String>> orders,
  ) {
    final List<Map<String, String>> projects = [];

    for (final order in orders) {
      final designImages = order['images'] ?? '';
      final printImages = order['print_attachments'] ?? '';

      final List<String> combinedList = [];
      if (designImages.isNotEmpty) {
        combinedList.addAll(designImages.split(';').where((s) => s.isNotEmpty));
      }
      if (printImages.isNotEmpty) {
        combinedList.addAll(printImages.split(';').where((s) => s.isNotEmpty));
      }

      if (combinedList.isNotEmpty) {
        final combinedImagesStr = combinedList.join(';');
        final sizeTag = order['size'] ?? '1x1';

        final clientName = order['clientName'] ?? '';
        final customer = _allCustomersList.firstWhere(
          (c) => c['name'] == clientName,
          orElse: () => {},
        );
        final clientCategory = customer['category'] ?? 'Other';

        projects.add({
          'id': 'PRJ-${order['id']}',
          'customer': order['clientName']!,
          'product': order['product']!,
          'date': order['date']!,
          'tag': sizeTag,
          'category': clientCategory.isNotEmpty ? clientCategory : 'Other',
          'description':
              order['comments'] ??
              'Design showcase for ${order['clientName']} ${order['product']}.',
          'images': combinedImagesStr,
        });
      }
    }

    return projects;
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProjects = _allProjects.where((project) {
        final matchesSearch =
            project['customer']!.toLowerCase().contains(query) ||
            project['product']!.toLowerCase().contains(query);
        final matchesSize =
            _selectedSize == 'All' || project['tag'] == _selectedSize;
        final matchesCategory =
            _selectedCategory == 'All' ||
            project['category'] == _selectedCategory;
        return matchesSearch && matchesSize && matchesCategory;
      }).toList();

      _filteredProjects.sort((a, b) {
        final idAStr = a['id'] ?? '';
        final idBStr = b['id'] ?? '';
        final idA = int.tryParse(idAStr.replaceAll(RegExp(r'\D'), '')) ?? 0;
        final idB = int.tryParse(idBStr.replaceAll(RegExp(r'\D'), '')) ?? 0;
        return _sortNewestFirst ? idB.compareTo(idA) : idA.compareTo(idB);
      });
    });
  }

  Color _getTagColor(String tag) {
    switch (tag) {
      case '1x1':
        return Colors.indigo;
      case '1x1.5':
        return Colors.red;
      case '1.5x2(24x16)':
        return Colors.teal;
      case '1.5x2(24x18)':
        return Colors.amber.shade800;
      case '2x2 (Square)':
        return Colors.blue;
      case '2x2 (Diamond)':
        return Colors.purple;
      case '2x3(24x32)':
        return Colors.green;
      case '2x3(24x36)':
        return Colors.orange;
      case '2x4':
        return Colors.pink;
      case 'Autotop':
        return Colors.deepOrange;
      default:
        return Colors.blueGrey;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'School':
        return Colors.blue;
      case 'College':
        return Colors.purple;
      case 'Corporate':
        return Colors.teal;
      case 'Other':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  Widget _buildImageWidget(String path) {
    if (path.startsWith('data:image/') && path.contains('base64,')) {
      try {
        final base64Str = path.split('base64,')[1];
        final decodedBytes = base64Decode(base64Str);
        return Image.memory(
          decodedBytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(Icons.broken_image_rounded, color: Colors.grey),
            );
          },
        );
      } catch (e) {
        return const Center(
          child: Icon(Icons.broken_image_rounded, color: Colors.grey),
        );
      }
    } else if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.broken_image_rounded, color: Colors.grey),
          );
        },
      );
    } else {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.broken_image_rounded, color: Colors.grey),
          );
        },
      );
    }
  }

  void _showImagePreviewDialog(BuildContext context, String path) {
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
                    child: path.startsWith('http')
                        ? Image.network(path, fit: BoxFit.contain)
                        : Image.file(File(path), fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showProjectDetailSheet(Map<String, String> project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: false,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.98,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                final imagesStr = project['images'] ?? '';
                final imagesList = imagesStr.isNotEmpty
                    ? imagesStr.split(';').where((s) => s.isNotEmpty).toList()
                    : <String>[];

                return Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              color: ColorConstant.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        // Title / Customer Name
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                project['customer']!,
                                style: TextStyle(
                                  fontSize: SizeConstants.textMedium,
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstant.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getTagColor(
                                  project['tag']!,
                                ).withAlpha(20),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                project['tag']!,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _getTagColor(project['tag']!),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          project['product']!,
                          style: TextStyle(
                            fontSize: SizeConstants.textSmall,
                            color: ColorConstant.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.green,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Completed: ${project['date']!}',
                              style: TextStyle(
                                fontSize: SizeConstants.textVSmall,
                                color: ColorConstant.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Image Showcase / Gallery
                        const Text(
                          'Campaign Gallery',
                          style: TextStyle(
                            fontSize: SizeConstants.textVSmall,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 120,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: imagesList.length,
                            itemBuilder: (context, index) {
                              final path = imagesList[index];
                              return GestureDetector(
                                onTap: () =>
                                    _showImagePreviewDialog(context, path),
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: ColorConstant.border,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: _buildImageWidget(path),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Campaign Description
                        const Text(
                          'Campaign Description',
                          style: TextStyle(
                            fontSize: SizeConstants.textVSmall,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: ColorConstant.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: ColorConstant.border),
                          ),
                          child: Text(
                            project['description']!.isNotEmpty
                                ? project['description']!
                                : 'No description provided.',
                            style: TextStyle(
                              fontSize: SizeConstants.textVSmall,
                              color: ColorConstant.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        // Delete Button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (dialogCtx) {
                                  return AlertDialog(
                                    title: const Text('Delete Project'),
                                    content: const Text(
                                      'Are you sure you want to remove this project from the showcase portfolio?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogCtx),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            _allProjects.removeWhere(
                                              (p) => p['id'] == project['id'],
                                            );
                                            _applyFilters();
                                          });
                                          Navigator.pop(
                                            dialogCtx,
                                          ); // close dialog
                                          Navigator.pop(
                                            context,
                                          ); // close details sheet
                                        },
                                        child: const Text(
                                          'Delete',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Delete Project from Showcase'),
                          ),
                        ),
                      ],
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
      title: 'Portfolio',
      subtitle: '${_filteredProjects.length} showcase campaigns',
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Field
            FadeInSlide(
              delay: const Duration(milliseconds: 50),
              child: Row(
                children: [
                  Expanded(
                    child: SearchFilterField(
                      controller: _searchController,
                      hintText: 'Search campaigns or clients...',
                      onChanged: _applyFilters,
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
                        _sortNewestFirst ? Icons.south_rounded : Icons.north_rounded,
                        color: ColorConstant.primary,
                        size: 20,
                      ),
                      tooltip: _sortNewestFirst ? 'Newest First' : 'Oldest First',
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
            // Size & Category Dropdowns
            FadeInSlide(
              delay: const Duration(milliseconds: 100),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // All Reset Chip
                    ChoiceChip(
                      label: Text(
                        'All',
                        style: TextStyle(
                          color:
                              (_selectedSize == 'All' &&
                                  _selectedCategory == 'All')
                              ? Colors.white
                              : ColorConstant.textSecondary,
                          fontWeight:
                              (_selectedSize == 'All' &&
                                  _selectedCategory == 'All')
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: SizeConstants.textSemiSmall,
                        ),
                      ),
                      selected:
                          _selectedSize == 'All' && _selectedCategory == 'All',
                      selectedColor: ColorConstant.primary,
                      backgroundColor: ColorConstant.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color:
                              (_selectedSize == 'All' &&
                                  _selectedCategory == 'All')
                              ? Colors.transparent
                              : ColorConstant.border,
                          width: 1,
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedSize = 'All';
                            _selectedCategory = 'All';
                          });
                          _applyFilters();
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    // Size Dropdown
                    PopupMenuButton<String>(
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
                              _selectedSize != 'All'
                                  ? 'Size: $_selectedSize'
                                  : 'Size',
                              style: TextStyle(
                                color: _selectedSize != 'All'
                                    ? Colors.white
                                    : ColorConstant.textSecondary,
                                fontWeight: _selectedSize != 'All'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: SizeConstants.textSemiSmall,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 18,
                              color: _selectedSize != 'All'
                                  ? Colors.white
                                  : ColorConstant.textSecondary,
                            ),
                          ],
                        ),
                        selected: _selectedSize != 'All',
                        selectedColor: ColorConstant.primary,
                        backgroundColor: ColorConstant.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: _selectedSize != 'All'
                                ? Colors.transparent
                                : ColorConstant.border,
                            width: 1,
                          ),
                        ),
                        onSelected: (_) {
                          _sizeMenuKey.currentState?.showButtonMenu();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Category Dropdown
                    PopupMenuButton<String>(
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
                              _selectedCategory != 'All'
                                  ? 'Category: $_selectedCategory'
                                  : 'Category',
                              style: TextStyle(
                                color: _selectedCategory != 'All'
                                    ? Colors.white
                                    : ColorConstant.textSecondary,
                                fontWeight: _selectedCategory != 'All'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: SizeConstants.textSemiSmall,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 18,
                              color: _selectedCategory != 'All'
                                  ? Colors.white
                                  : ColorConstant.textSecondary,
                            ),
                          ],
                        ),
                        selected: _selectedCategory != 'All',
                        selectedColor: ColorConstant.primary,
                        backgroundColor: ColorConstant.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: _selectedCategory != 'All'
                                ? Colors.transparent
                                : ColorConstant.border,
                            width: 1,
                          ),
                        ),
                        onSelected: (_) {
                          _categoryMenuKey.currentState?.showButtonMenu();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Projects Grid
            _filteredProjects.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const FloatAnimation(
                            child: Icon(
                              Icons.photo_library_outlined,
                              size: 64,
                              color: ColorConstant.textDisabled,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No Campaigns Found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: ColorConstant.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Try adjusting your filters or search keywords.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorConstant.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : FadeInSlide(
                    delay: const Duration(milliseconds: 150),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24.0),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.76,
                          ),
                      itemCount: _filteredProjects.length,
                      itemBuilder: (context, index) {
                        final project = _filteredProjects[index];
                        final imagesStr = project['images'] ?? '';
                        final coverImage = imagesStr.isNotEmpty
                            ? imagesStr.split(';').first
                            : '';

                        return FadeInSlide(
                          delay: Duration(milliseconds: 200 + index * 30),
                          child: ScaleOnPress(
                            onTap: () => _showProjectDetailSheet(project),
                            child: Container(
                              decoration: BoxDecoration(
                                color: ColorConstant.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: ColorConstant.border),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cover Image
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: ColorConstant.background,
                                        border: Border(
                                          bottom: BorderSide(
                                            color: ColorConstant.border,
                                          ),
                                        ),
                                      ),
                                      child: coverImage.isNotEmpty
                                          ? _buildImageWidget(coverImage)
                                          : const Center(
                                              child: Icon(
                                                Icons.image_rounded,
                                                color: Colors.grey,
                                              ),
                                            ),
                                    ),
                                  ),
                                  // Content Block
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _getTagColor(
                                                  project['tag']!,
                                                ).withAlpha(20),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                project['tag']!,
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: _getTagColor(
                                                    project['tag']!,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _getCategoryColor(
                                                  project['category'] ??
                                                      'Other',
                                                ).withAlpha(20),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                project['category'] ?? 'Other',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: _getCategoryColor(
                                                    project['category'] ??
                                                        'Other',
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          project['customer']!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: ColorConstant.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          project['product']!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: ColorConstant.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          project['date']!,
                                          style: TextStyle(
                                            fontSize: 9,
                                            color: ColorConstant.textDisabled,
                                          ),
                                        ),
                                      ],
                                    ),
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
