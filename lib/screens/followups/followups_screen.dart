import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';
import 'package:sba_crm/services/firestore_service.dart';
import 'package:sba_crm/services/notification_service.dart';
import 'package:sba_crm/widgets/fade_in_slide.dart';
import 'package:sba_crm/widgets/custom_screen_layout.dart';
import 'package:sba_crm/widgets/search_filter_field.dart';

class FollowUpsScreen extends StatefulWidget {
  const FollowUpsScreen({super.key});

  @override
  State<FollowUpsScreen> createState() => _FollowUpsScreenState();
}

class _FollowUpsScreenState extends State<FollowUpsScreen> {
  List<Map<String, String>> _allFollowUps = [];
  List<Map<String, String>> _filteredFollowUps = [];
  List<Map<String, String>> _allCustomersList = [];

  StreamSubscription? _followUpsSubscription;
  StreamSubscription? _customersSubscription;

  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'All';
  bool _sortNewestFirst = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);

    // Request permissions for notifications
    NotificationService().requestPermissions();

    _followUpsSubscription = FirestoreService().getFollowUpsStream().listen((
      followups,
    ) {
      if (mounted) {
        setState(() {
          _allFollowUps = followups;
        });
        _applyFilters();
        NotificationService().syncNotifications(followups);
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
  }

  @override
  void dispose() {
    _searchController.dispose();
    _followUpsSubscription?.cancel();
    _customersSubscription?.cancel();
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

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredFollowUps = _allFollowUps.where((item) {
        final matchesSearch =
            (item['customerName'] ?? '').toLowerCase().contains(query) ||
            (item['comments'] ?? '').toLowerCase().contains(query);

        final matchesStatus =
            _selectedStatus == 'All' || item['status'] == _selectedStatus;

        return matchesSearch && matchesStatus;
      }).toList();

      _filteredFollowUps.sort((a, b) {
        final dateA = _parseDateString(a['date'] ?? '');
        final dateB = _parseDateString(b['date'] ?? '');
        final cmp = dateA.compareTo(dateB);
        return _sortNewestFirst ? cmp : -cmp; // ascending/descending by date
      });
    });
  }

  int _getOverdueCount() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _allFollowUps.where((f) {
      if (f['status'] == 'Completed') return false;
      final date = _parseDateString(f['date'] ?? '');
      return date.isBefore(today);
    }).length;
  }

  int _getPendingCount() {
    return _allFollowUps.where((f) => f['status'] == 'Pending').length;
  }

  void _showAddEditSheet([Map<String, String>? existingFollowUp]) {
    final isEdit = existingFollowUp != null;
    final customerController = TextEditingController(
      text: isEdit ? existingFollowUp['customerName'] : '',
    );
    final commentsController = TextEditingController(
      text: isEdit ? existingFollowUp['comments'] : '',
    );

    DateTime selectedDate = isEdit
        ? _parseDateString(existingFollowUp['date'] ?? '')
        : DateTime.now();

    final customers = _allCustomersList.map((c) => c['name'] ?? '').toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          child: StatefulBuilder(
            builder: (context, setModalState) {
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
                  '${selectedDate.day} ${months[selectedDate.month - 1]} ${selectedDate.year}';

              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                behavior: HitTestBehavior.translucent,
                child: Container(
                  decoration: const BoxDecoration(
                    color: ColorConstant.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: 16,
                    left: 20,
                    right: 20,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: ColorConstant.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isEdit ? 'Edit Follow-Up' : 'New Follow-Up',
                          style: const TextStyle(
                            fontSize: SizeConstants.textMedium,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textPrimary,
                          ),
                        ),
                        const Divider(height: 24, color: ColorConstant.border),

                        // Customer Selection
                        const Text(
                          'Customer Name',
                          style: TextStyle(
                            fontSize: SizeConstants.textVSmall,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Autocomplete<String>(
                          initialValue: TextEditingValue(
                            text: customerController.text,
                          ),
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text.isEmpty) {
                              return const Iterable<String>.empty();
                            }
                            return customers.where(
                              (c) => c.toLowerCase().contains(
                                textEditingValue.text.toLowerCase(),
                              ),
                            );
                          },
                          onSelected: (String selection) {
                            customerController.text = selection;
                          },
                          fieldViewBuilder:
                              (
                                context,
                                textController,
                                focusNode,
                                onFieldSubmitted,
                              ) {
                                textController.addListener(() {
                                  customerController.text = textController.text;
                                });
                                return TextField(
                                  controller: textController,
                                  focusNode: focusNode,
                                  style: const TextStyle(
                                    color: ColorConstant.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search/enter customer...',
                                    hintStyle: const TextStyle(
                                      color: ColorConstant.textDisabled,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                      color: ColorConstant.textSecondary,
                                    ),
                                    filled: true,
                                    fillColor: ColorConstant.background,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: ColorConstant.border,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: ColorConstant.primary,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                );
                              },
                        ),
                        const SizedBox(height: 16),

                        // Follow Up Date Picker
                        const Text(
                          'Follow-Up Date',
                          style: TextStyle(
                            fontSize: SizeConstants.textVSmall,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2025),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setModalState(() {
                                selectedDate = picked;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: ColorConstant.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: ColorConstant.border),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  dateStr,
                                  style: const TextStyle(
                                    color: ColorConstant.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Icon(
                                  Icons.calendar_month_rounded,
                                  color: ColorConstant.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Comments
                        const Text(
                          'Comments / Reminders',
                          style: TextStyle(
                            fontSize: SizeConstants.textVSmall,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: commentsController,
                          maxLines: 3,
                          style: const TextStyle(
                            color: ColorConstant.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter call summary, comments...',
                            hintStyle: const TextStyle(
                              color: ColorConstant.textDisabled,
                            ),
                            filled: true,
                            fillColor: ColorConstant.background,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: ColorConstant.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: ColorConstant.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // CTA Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorConstant.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              if (customerController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please select or type a customer name',
                                    ),
                                  ),
                                );
                                return;
                              }

                              final data = {
                                'customerName': customerController.text.trim(),
                                'date': dateStr,
                                'comments': commentsController.text.trim(),
                                'status': isEdit
                                    ? (existingFollowUp['status'] ?? 'Pending')
                                    : 'Pending',
                              };

                              final navigator = Navigator.of(context);

                              if (isEdit) {
                                await FirestoreService().updateFollowUp(
                                  existingFollowUp['firestore_id'],
                                  existingFollowUp['id']!,
                                  data,
                                );
                              } else {
                                int nextNum = 1;
                                if (_allFollowUps.isNotEmpty) {
                                  for (final f in _allFollowUps) {
                                    final fId = f['id'] ?? '';
                                    final val =
                                        int.tryParse(
                                          fId.replaceAll(RegExp(r'\D'), ''),
                                        ) ??
                                        0;
                                    if (val >= nextNum) nextNum = val + 1;
                                  }
                                }
                                data['id'] = 'FLW-$nextNum';
                                data['createdAt'] = DateTime.now()
                                    .toIso8601String();
                                await FirestoreService().addFollowUp(data);
                              }

                              navigator.pop();
                            },
                            child: Text(
                              isEdit ? 'Save Changes' : 'Schedule Follow-Up',
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: SizeConstants.textRegular,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(Map<String, String> followup) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ColorConstant.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Delete Follow-Up',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: ColorConstant.textPrimary,
            ),
          ),
          content: Text(
            'Are you sure you want to permanently delete this follow-up scheduled for ${followup['customerName']}?',
            style: const TextStyle(color: ColorConstant.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: ColorConstant.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final firestoreId = followup['firestore_id'];
                final navigator = Navigator.of(context);
                if (firestoreId != null) {
                  await FirestoreService().deleteFollowUp(firestoreId);
                }
                navigator.pop();
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final overdueCount = _getOverdueCount();
    final pendingCount = _getPendingCount();

    return Scaffold(
      backgroundColor: ColorConstant.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColorConstant.primary,
        onPressed: () => _showAddEditSheet(),
        elevation: 2,
        child: const Icon(Icons.add, color: Colors.black, size: 28),
      ),
      body: CustomScreenLayout(
        title: 'Follow-Ups',
        subtitle: '${_filteredFollowUps.length} scheduled',
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Column(
            children: [
              // KPI Summary Header Cards
              FadeInSlide(
                delay: const Duration(milliseconds: 50),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: overdueCount > 0
                              ? Colors.redAccent.withAlpha(15)
                              : ColorConstant.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: overdueCount > 0
                                ? Colors.redAccent.withAlpha(40)
                                : ColorConstant.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Overdue Alert',
                                  style: TextStyle(
                                    fontSize: SizeConstants.textVSmall,
                                    fontWeight: FontWeight.bold,
                                    color: overdueCount > 0
                                        ? Colors.redAccent
                                        : ColorConstant.textSecondary,
                                  ),
                                ),
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 18,
                                  color: overdueCount > 0
                                      ? Colors.redAccent
                                      : ColorConstant.textDisabled,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$overdueCount',
                              style: TextStyle(
                                fontSize: SizeConstants.textLarge,
                                fontWeight: FontWeight.bold,
                                color: overdueCount > 0
                                    ? Colors.redAccent
                                    : ColorConstant.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pending Action',
                                  style: TextStyle(
                                    fontSize: SizeConstants.textVSmall,
                                    fontWeight: FontWeight.bold,
                                    color: ColorConstant.textSecondary,
                                  ),
                                ),
                                Icon(
                                  Icons.notifications_active_outlined,
                                  size: 18,
                                  color: ColorConstant.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$pendingCount',
                              style: const TextStyle(
                                fontSize: SizeConstants.textLarge,
                                fontWeight: FontWeight.bold,
                                color: ColorConstant.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Search Filter Field and Sort Button
              FadeInSlide(
                delay: const Duration(milliseconds: 100),
                child: Row(
                  children: [
                    Expanded(
                      child: SearchFilterField(
                        controller: _searchController,
                        hintText: 'Search customer, comments...',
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
                            ? 'Ascending (Soonest)'
                            : 'Descending (Farthest)',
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

              // Status Filter Chips
              FadeInSlide(
                delay: const Duration(milliseconds: 150),
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'Pending', 'Completed'].map((status) {
                      final isSelected = _selectedStatus == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(status),
                          selected: isSelected,
                          selectedColor: ColorConstant.primary.withAlpha(40),
                          backgroundColor: ColorConstant.surface,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? ColorConstant.primary
                                : ColorConstant.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: SizeConstants.textVSmall,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? ColorConstant.primary
                                : ColorConstant.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedStatus = status;
                            });
                            _applyFilters();
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Follow Up Cards List
              _filteredFollowUps.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_note_rounded,
                            size: 48,
                            color: ColorConstant.textDisabled,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'No scheduled follow-ups found',
                            style: TextStyle(
                              color: ColorConstant.textSecondary,
                              fontSize: SizeConstants.textVSmall,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _filteredFollowUps.length,
                      itemBuilder: (context, index) {
                        final item = _filteredFollowUps[index];
                        final customerName =
                            item['customerName'] ?? 'Unknown Customer';
                        final dateStr = item['date'] ?? 'Date Not Specified';
                        final comments = item['comments'] ?? '';
                        final isCompleted = item['status'] == 'Completed';

                        final targetDate = _parseDateString(dateStr);
                        final now = DateTime.now();
                        final today = DateTime(now.year, now.month, now.day);
                        final isOverdue =
                            !isCompleted && targetDate.isBefore(today);

                        return FadeInSlide(
                          delay: Duration(milliseconds: 50 * index),
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: isOverdue
                                    ? Colors.redAccent.withAlpha(80)
                                    : (isCompleted
                                          ? Colors.green.withAlpha(40)
                                          : ColorConstant.border),
                                width: isOverdue ? 1.2 : 1.0,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          customerName,
                                          style: const TextStyle(
                                            fontSize: SizeConstants.textRegular,
                                            fontWeight: FontWeight.bold,
                                            color: ColorConstant.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item['id'] ?? '',
                                        style: TextStyle(
                                          fontSize: SizeConstants.textMicro,
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstant.textSecondary
                                              .withAlpha(150),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_month_rounded,
                                        size: 14,
                                        color: isOverdue
                                            ? Colors.redAccent
                                            : (isCompleted
                                                  ? Colors.green
                                                  : ColorConstant.primary),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        dateStr,
                                        style: TextStyle(
                                          fontSize: SizeConstants.textVSmall,
                                          fontWeight: FontWeight.bold,
                                          color: isOverdue
                                              ? Colors.redAccent
                                              : (isCompleted
                                                    ? Colors.green
                                                    : ColorConstant
                                                          .textPrimary),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (isOverdue)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.redAccent.withAlpha(
                                              20,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const Text(
                                            'OVERDUE',
                                            style: TextStyle(
                                              fontSize: 7,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (comments.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      comments,
                                      style: const TextStyle(
                                        fontSize: SizeConstants.textSemiSmall,
                                        color: ColorConstant.textSecondary,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                  const Divider(
                                    height: 24,
                                    color: ColorConstant.border,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Status Toggle Button
                                      InkWell(
                                        onTap: () async {
                                          final nextStatus = isCompleted
                                              ? 'Pending'
                                              : 'Completed';
                                          await FirestoreService()
                                              .updateFollowUp(
                                                item['firestore_id'],
                                                item['id']!,
                                                {'status': nextStatus},
                                              );
                                        },
                                        child: Row(
                                          children: [
                                            Icon(
                                              isCompleted
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                        .radio_button_unchecked_rounded,
                                              color: isCompleted
                                                  ? Colors.green
                                                  : ColorConstant.textSecondary,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              isCompleted
                                                  ? 'Completed'
                                                  : 'Pending',
                                              style: TextStyle(
                                                fontSize:
                                                    SizeConstants.textVSmall,
                                                fontWeight: FontWeight.bold,
                                                color: isCompleted
                                                    ? Colors.green
                                                    : ColorConstant
                                                          .textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Edit and Delete Actions
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 20,
                                              color: ColorConstant.primary,
                                            ),
                                            onPressed: () =>
                                                _showAddEditSheet(item),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 20,
                                              color: Colors.redAccent,
                                            ),
                                            onPressed: () =>
                                                _confirmDelete(item),
                                          ),
                                        ],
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
            ],
          ),
        ),
      ),
    );
  }
}
