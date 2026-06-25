import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';
import 'package:sba_crm/widgets/search_filter_field.dart';
import 'package:sba_crm/widgets/custom_screen_layout.dart';
import 'package:sba_crm/widgets/fade_in_slide.dart';
import 'package:sba_crm/widgets/scale_on_press.dart';
import 'package:sba_crm/widgets/float_animation.dart';
import 'package:sba_crm/widgets/success_dialog.dart';

class PortfolioManagementScreen extends StatefulWidget {
  const PortfolioManagementScreen({super.key});

  @override
  State<PortfolioManagementScreen> createState() =>
      _PortfolioManagementScreenState();
}

class _PortfolioManagementScreenState extends State<PortfolioManagementScreen> {
  final List<Map<String, String>> _allProjects = [
    {
      'id': 'PRJ-001',
      'customer': 'ABC Engineering College',
      'product': 'Admission Board Printing',
      'date': '20 Jun 2026',
      'tag': 'Sunpack Sign',
      'description':
          'Designed and distributed 10,000 premium sunpack admission boards for outdoor campus marketing campaign.',
      'images':
          'https://images.unsplash.com/photo-1626785774573-4b799315345d?w=400&auto=format&fit=crop&q=60;https://images.unsplash.com/photo-1542744094-3a31f103e35f?w=400&auto=format&fit=crop&q=60',
    },
    {
      'id': 'PRJ-002',
      'customer': 'Sri Krishna Hospital',
      'product': 'Directional Signboards',
      'date': '18 Jun 2026',
      'tag': 'Signboard',
      'description':
          'Fabricated high-durability acrylic signboards for hospital building directions and gate signages.',
      'images':
          'https://images.unsplash.com/photo-1542744094-3a31f103e35f?w=400&auto=format&fit=crop&q=60;https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=400&auto=format&fit=crop&q=60',
    },
    {
      'id': 'PRJ-003',
      'customer': 'Kova Brands',
      'product': 'Branded Corporate Clothing',
      'date': '15 Jun 2026',
      'tag': 'Clothing',
      'description':
          'Custom embroidery and screen printing for client employees, delivering 150 customized high-quality cotton T-Shirts.',
      'images':
          'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=400&auto=format&fit=crop&q=60',
    },
    {
      'id': 'PRJ-004',
      'customer': 'Vignesh School',
      'product': 'Prospectus Brochure Design',
      'date': '10 Jun 2026',
      'tag': 'Brochure',
      'description':
          '8-page graphic prospectus design outlining curriculum details and fee structures for academic year admissions.',
      'images':
          'https://images.unsplash.com/photo-1531403009284-440f080d1e12?w=400&auto=format&fit=crop&q=60;https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&auto=format&fit=crop&q=60',
    },
  ];

  List<Map<String, String>> _filteredProjects = [];
  String _selectedTag = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _tags = [
    'All',
    'Sunpack Sign',
    'Signboard',
    'Flyer',
    'Clothing',
    'Brochure',
  ];

  @override
  void initState() {
    super.initState();
    _filteredProjects = List.from(_allProjects);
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
      _filteredProjects = _allProjects.where((project) {
        final matchesSearch =
            project['customer']!.toLowerCase().contains(query) ||
            project['product']!.toLowerCase().contains(query);
        final matchesTag =
            _selectedTag == 'All' || project['tag'] == _selectedTag;
        return matchesSearch && matchesTag;
      }).toList();
    });
  }

  void _onTagSelected(String tag) {
    setState(() {
      _selectedTag = tag;
    });
    _applyFilters();
  }

  Color _getTagColor(String tag) {
    switch (tag) {
      case 'Sunpack Sign':
        return Colors.indigo;
      case 'Signboard':
        return Colors.red;
      case 'Flyer':
        return Colors.teal;
      case 'Clothing':
        return Colors.amber.shade800;
      case 'Brochure':
        return Colors.blue;
      default:
        return Colors.blueGrey;
    }
  }

  Widget _buildImageWidget(String path) {
    if (path.startsWith('http')) {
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
                            itemCount: imagesList.length + 1,
                            itemBuilder: (context, index) {
                              if (index == imagesList.length) {
                                // Add photo option card
                                return GestureDetector(
                                  onTap: () => _showAddPhotoOptions(
                                    context,
                                    setModalState,
                                    project,
                                  ),
                                  child: Container(
                                    width: 120,
                                    height: 120,
                                    margin: const EdgeInsets.only(right: 10),
                                    decoration: BoxDecoration(
                                      color: ColorConstant.background,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: ColorConstant.border,
                                      ),
                                    ),
                                    child: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_a_photo_rounded,
                                          color: ColorConstant.primary,
                                          size: 28,
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          'Add Photo',
                                          style: TextStyle(
                                            fontSize: SizeConstants.textMicro,
                                            fontWeight: FontWeight.bold,
                                            color: ColorConstant.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              final path = imagesList[index];
                              return Stack(
                                children: [
                                  GestureDetector(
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
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 16,
                                    child: GestureDetector(
                                      onTap: () {
                                        imagesList.removeAt(index);
                                        final updated = imagesList.join(';');
                                        setModalState(() {
                                          project['images'] = updated;
                                        });
                                        setState(() {
                                          project['images'] = updated;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 14,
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

  void _showAddPhotoOptions(
    BuildContext context,
    StateSetter setModalState,
    Map<String, String> project,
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
                'Add Photo to Gallery',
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
                    _appendPhotoToProject(image.path, setModalState, project);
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
                    _appendPhotoToProject(image.path, setModalState, project);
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

  void _appendPhotoToProject(
    String path,
    StateSetter setModalState,
    Map<String, String> project,
  ) {
    final imagesStr = project['images'] ?? '';
    final imagesList = imagesStr.isNotEmpty
        ? imagesStr.split(';').where((s) => s.isNotEmpty).toList()
        : <String>[];
    imagesList.add(path);
    final updated = imagesList.join(';');

    setModalState(() {
      project['images'] = updated;
    });
    setState(() {
      project['images'] = updated;
    });
  }

  void _showAddProjectSheet() {
    final formKey = GlobalKey<FormState>();
    String customer = '';
    String product = '';
    String description = '';
    String tag = 'Sunpack Sign';
    List<String> selectedPaths = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.98,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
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
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Add Showcase Project',
                                  style: TextStyle(
                                    fontSize: SizeConstants.textMedium,
                                    fontWeight: FontWeight.bold,
                                    color: ColorConstant.textPrimary,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Customer Name
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Customer Name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Enter customer name'
                                  : null,
                              onSaved: (value) => customer = value!.trim(),
                            ),
                            const SizedBox(height: 16),
                            // Product Name
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Product / Service Name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Enter product name'
                                  : null,
                              onSaved: (value) => product = value!.trim(),
                            ),
                            const SizedBox(height: 16),
                            // Tag Category Dropdown
                            DropdownButtonFormField<String>(
                              value: tag,
                              decoration: InputDecoration(
                                labelText: 'Category Type',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: _tags.where((t) => t != 'All').map((
                                String value,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  tag = val;
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            // Description
                            TextFormField(
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Project Description',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onSaved: (value) =>
                                  description = (value ?? '').trim(),
                            ),
                            const SizedBox(height: 24),
                            // Pick Images Section
                            const Text(
                              'Showcase Photos',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 90,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: selectedPaths.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == selectedPaths.length) {
                                    return GestureDetector(
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          backgroundColor: Colors.transparent,
                                          builder: (sheetCtx) {
                                            return Container(
                                              decoration: const BoxDecoration(
                                                color: ColorConstant.surface,
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                      top: Radius.circular(20),
                                                    ),
                                              ),
                                              padding: const EdgeInsets.all(20),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  ListTile(
                                                    leading: const Icon(
                                                      Icons
                                                          .photo_library_rounded,
                                                      color:
                                                          ColorConstant.primary,
                                                    ),
                                                    title: const Text(
                                                      'Choose from Gallery',
                                                    ),
                                                    onTap: () async {
                                                      Navigator.pop(sheetCtx);
                                                      final picker =
                                                          ImagePicker();
                                                      final XFile?
                                                      image = await picker
                                                          .pickImage(
                                                            source: ImageSource
                                                                .gallery,
                                                          );
                                                      if (image != null) {
                                                        setModalState(() {
                                                          selectedPaths.add(
                                                            image.path,
                                                          );
                                                        });
                                                      }
                                                    },
                                                  ),
                                                  ListTile(
                                                    leading: const Icon(
                                                      Icons.camera_alt_rounded,
                                                      color:
                                                          ColorConstant.primary,
                                                    ),
                                                    title: const Text(
                                                      'Take a Photo',
                                                    ),
                                                    onTap: () async {
                                                      Navigator.pop(sheetCtx);
                                                      final picker =
                                                          ImagePicker();
                                                      final XFile? image =
                                                          await picker
                                                              .pickImage(
                                                                source:
                                                                    ImageSource
                                                                        .camera,
                                                              );
                                                      if (image != null) {
                                                        setModalState(() {
                                                          selectedPaths.add(
                                                            image.path,
                                                          );
                                                        });
                                                      }
                                                    },
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: Container(
                                        width: 90,
                                        height: 90,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          color: ColorConstant.background,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: ColorConstant.border,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.add_photo_alternate_rounded,
                                          color: ColorConstant.primary,
                                          size: 28,
                                        ),
                                      ),
                                    );
                                  }

                                  final path = selectedPaths[index];
                                  return Stack(
                                    children: [
                                      Container(
                                        width: 90,
                                        height: 90,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: ColorConstant.border,
                                          ),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: Image.file(
                                          File(path),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 12,
                                        child: GestureDetector(
                                          onTap: () {
                                            setModalState(() {
                                              selectedPaths.removeAt(index);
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
                            ),
                            const SizedBox(height: 32),
                            // Submit Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorConstant.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    formKey.currentState!.save();

                                    // Generate a fake project entry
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

                                    // If no image is picked, set a beautiful placeholder
                                    final coverPath = selectedPaths.isNotEmpty
                                        ? selectedPaths.join(';')
                                        : 'https://images.unsplash.com/photo-1542744094-3a31f103e35f?w=400&auto=format&fit=crop&q=60';

                                    final newProject = {
                                      'id': 'PRJ-${_allProjects.length + 100}',
                                      'customer': customer,
                                      'product': product,
                                      'date': dateStr,
                                      'tag': tag,
                                      'description': description,
                                      'images': coverPath,
                                    };

                                    setState(() {
                                      _allProjects.insert(0, newProject);
                                      _applyFilters();
                                    });
                                    Navigator.pop(context);
                                    SuccessDialog.show(
                                      context,
                                      'Showcase added to portfolio successfully!',
                                    );
                                  }
                                },
                                child: const Text(
                                  'Add Showcase to Portfolio',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScreenLayout(
      title: 'Portfolio',
      subtitle: '${_filteredProjects.length} showcase campaigns',
      buttonLabel: 'Add Showcase',
      onButtonPressed: _showAddProjectSheet,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Field
            FadeInSlide(
              delay: const Duration(milliseconds: 50),
              child: SearchFilterField(
                controller: _searchController,
                hintText: 'Search campaigns or clients...',
                onChanged: _applyFilters,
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
                  itemCount: _tags.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final tag = _tags[index];
                    final isSelected = tag == _selectedTag;
                    final tagColor = tag == 'All'
                        ? ColorConstant.primary
                        : _getTagColor(tag);

                    return ChoiceChip(
                      label: Text(
                        tag,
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
                      selectedColor: tagColor,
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
                          _onTagSelected(tag);
                        }
                      },
                    );
                  },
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
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getTagColor(
                                              project['tag']!,
                                            ).withAlpha(20),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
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
