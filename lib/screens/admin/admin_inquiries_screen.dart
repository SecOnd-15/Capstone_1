import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/inquiry_store.dart';

class AdminInquiriesScreen extends StatefulWidget {
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final VoidCallback? onBack;
  const AdminInquiriesScreen({super.key, this.scaffoldKey, this.onBack});

  @override
  State<AdminInquiriesScreen> createState() => _AdminInquiriesScreenState();
}

class _AdminInquiriesScreenState extends State<AdminInquiriesScreen> {
  InquiryStatusType? _filterStatus;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: InquiryStore.instance,
      builder: (context, _) {
        final store = InquiryStore.instance;
        final allInquiries = store.inquiries;
        final filteredList = _filterStatus == null
            ? allInquiries
            : allInquiries.where((i) => i.status == _filterStatus).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: const Color(0xFF0F4E31),
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: (widget.onBack != null || Navigator.canPop(context))
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    onPressed: () {
                      if (widget.onBack != null) {
                        widget.onBack!();
                      } else if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  )
                : null,
            title: const Text(
              'Visitor Inquiries & Leads',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          body: Column(
            children: [
              // Metric summary cards
              Container(
                color: const Color(0xFF0F4E31),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    _buildSummaryCard(
                      'Total Inquiries',
                      '${allInquiries.length}',
                      Icons.mail_outline_rounded,
                      Colors.white,
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      'New Inquiries',
                      '${store.pendingCount}',
                      Icons.mark_email_unread_rounded,
                      const Color(0xFFFBBF24),
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      'Quoted/Booked',
                      '${allInquiries.where((i) => i.status == InquiryStatusType.quoted || i.status == InquiryStatusType.booked).length}',
                      Icons.task_alt_rounded,
                      const Color(0xFF4ADE80),
                    ),
                  ],
                ),
              ),

              // Filter Chips
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: Colors.white,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All (${allInquiries.length})', null),
                      const SizedBox(width: 8),
                      _buildFilterChip('New', InquiryStatusType.newInquiry),
                      const SizedBox(width: 8),
                      _buildFilterChip('In Progress', InquiryStatusType.inProgress),
                      const SizedBox(width: 8),
                      _buildFilterChip('Quoted', InquiryStatusType.quoted),
                      const SizedBox(width: 8),
                      _buildFilterChip('Booked', InquiryStatusType.booked),
                      const SizedBox(width: 8),
                      _buildFilterChip('Closed', InquiryStatusType.closed),
                    ],
                  ),
                ),
              ),

              // List
              Expanded(
                child: filteredList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_rounded, size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text(
                              'No inquiries found under this filter',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final item = filteredList[index];
                          return _buildInquiryCard(context, item);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(String title, String count, IconData icon, Color countColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(height: 6),
            Text(
              count,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: countColor,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, InquiryStatusType? status) {
    final isSelected = _filterStatus == status;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11.5,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? Colors.white : const Color(0xFF374151),
        ),
      ),
      selected: isSelected,
      selectedColor: const Color(0xFF0F4E31),
      backgroundColor: const Color(0xFFF3F4F6),
      onSelected: (val) {
        setState(() => _filterStatus = status);
      },
    );
  }

  Widget _buildInquiryCard(BuildContext context, InquiryEntry item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.status == InquiryStatusType.newInquiry
              ? const Color(0xFFF59E0B)
              : const Color(0xFFE5E7EB),
          width: item.status == InquiryStatusType.newInquiry ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Ref & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEDF5F0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.campaign_rounded, size: 16, color: Color(0xFF0F4E31)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.inquiryRef,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F4E31),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.statusDisplay,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.statusColor,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 20, color: Color(0xFFF3F4F6)),

            // Visitor info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF0F4E31),
                  child: Text(
                    item.visitorName.isNotEmpty ? item.visitorName.substring(0, 1).toUpperCase() : 'V',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.visitorName,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => _showStatusUpdateModal(context, item, startInEditMode: true),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit_outlined, size: 12, color: Color(0xFF1565C0)),
                                  SizedBox(width: 3),
                                  Text(
                                    'Edit',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1565C0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${item.email} • ${item.phone}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      if (item.placeOfOrigin.isNotEmpty) ...[
                        Text(
                          '📍 ${item.placeOfOrigin}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Interest Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bookmark_outline_rounded, size: 15, color: Color(0xFF0F4E31)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${item.interestTopic} • ${item.estimatedGuests} Guests • Date: ${item.preferredDate}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (item.sourceAdvertisement.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '📢 Source: ${item.sourceAdvertisement}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10.5,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],

            if (item.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  '“${item.message}”',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF92400E),
                    height: 1.35,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (item.status == InquiryStatusType.newInquiry) ...[
                  OutlinedButton(
                    onPressed: () => _confirmMarkInProgress(context, item),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1565C0),
                      side: const BorderSide(color: Color(0xFF1565C0)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Mark In Progress', style: TextStyle(fontSize: 11.5)),
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton.icon(
                  onPressed: () => _showStatusUpdateModal(context, item),
                  icon: const Icon(Icons.edit_note_rounded, size: 16, color: Colors.white),
                  label: const Text('Update / Quote', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F4E31),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmMarkInProgress(BuildContext context, InquiryEntry item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.pending_actions_rounded,
                color: Color(0xFF1565C0),
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Mark In Progress?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to change the status of ${item.inquiryRef} to In Progress?',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF4B5563),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Visitor: ${item.visitorName}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Topic: ${item.interestTopic}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              InquiryStore.instance.updateStatus(item.id, InquiryStatusType.inProgress);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Inquiry ${item.inquiryRef} marked as In Progress'),
                  backgroundColor: const Color(0xFF1565C0),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Yes, Progress',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModalTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 11.5, color: Color(0xFF9CA3AF)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF0F4E31), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF0F4E31)),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
      ],
    );
  }

  void _showStatusUpdateModal(BuildContext context, InquiryEntry item, {bool startInEditMode = false}) {
    bool isEditing = startInEditMode;
    InquiryStatusType selected = item.status;
    final noteCtrl = TextEditingController(text: item.adminResponse ?? '');

    // Form controllers for editing inquiry details
    final emailCtrl = TextEditingController(text: item.email);
    final phoneCtrl = TextEditingController(text: item.phone);
    final originCtrl = TextEditingController(text: item.placeOfOrigin);
    final dateCtrl = TextEditingController(text: item.preferredDate);
    final msgCtrl = TextEditingController(text: item.message);
    int editGuests = item.estimatedGuests >= 6 ? item.estimatedGuests : 6;
    String selectedTopic = item.interestTopic;

    const topicOptions = [
      'Tree-to-Bar Workshop & Tour',
      'Morning Brew & Birding',
      'Farm Walk & Canopy Tour',
      'Bulk Artisan Tablea & Nibs Order',
      'Educational / School Tour',
      'Agroforestry Research Visit',
      'Custom Group Event',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.90,
            ),
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Header with Title & Edit Toggle beside Name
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
                                  'Manage Inquiry: ${item.inquiryRef}',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F4E31),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: item.statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.statusDisplay,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: item.statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Visitor: ${item.visitorName}',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // EDIT BUTTON BESIDE NAME
                                InkWell(
                                  onTap: () => setModalState(() => isEditing = !isEditing),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isEditing
                                          ? const Color(0xFF0F4E31).withValues(alpha: 0.1)
                                          : const Color(0xFF1565C0).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isEditing ? const Color(0xFF0F4E31) : const Color(0xFF1565C0),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isEditing ? Icons.visibility_outlined : Icons.edit_outlined,
                                          size: 13,
                                          color: isEditing ? const Color(0xFF0F4E31) : const Color(0xFF1565C0),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isEditing ? 'View Summary' : 'Edit Details',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isEditing ? const Color(0xFF0F4E31) : const Color(0xFF1565C0),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF6B7280)),
                        onPressed: () => Navigator.pop(ctx),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Full Information OR Edit Form
                  if (!isEditing) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Full Inquiry Information',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow('Topic', selectedTopic, Icons.bookmark_outline_rounded),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(child: _buildInfoRow('Guests', '$editGuests Guests (Min 6)', Icons.group_outlined)),
                              Expanded(child: _buildInfoRow('Preferred Date', dateCtrl.text.isNotEmpty ? dateCtrl.text : item.preferredDate, Icons.calendar_today_outlined)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(child: _buildInfoRow('Phone', phoneCtrl.text.isNotEmpty ? phoneCtrl.text : item.phone, Icons.phone_outlined)),
                              Expanded(child: _buildInfoRow('Origin', originCtrl.text.isNotEmpty ? originCtrl.text : 'Not specified', Icons.location_on_outlined)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _buildInfoRow('Email', emailCtrl.text.isNotEmpty ? emailCtrl.text : item.email, Icons.email_outlined),
                          if (item.sourceAdvertisement.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _buildInfoRow('Campaign', item.sourceAdvertisement, Icons.campaign_outlined),
                          ],
                          if (msgCtrl.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7).withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFFDE68A)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Visitor Note / Message:',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF92400E),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '“${msgCtrl.text}”',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11.5,
                                      color: Color(0xFF78350F),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else ...[
                    // Edit Form
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.edit_note_rounded, size: 18, color: Color(0xFF1565C0)),
                                  SizedBox(width: 6),
                                  Text(
                                    'Adjust Inquiry Requirements',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E40AF),
                                    ),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: () => setModalState(() => isEditing = false),
                                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                child: const Text('Cancel', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _buildModalTextField(
                                  controller: phoneCtrl,
                                  label: 'Contact Phone',
                                  hint: '+63 ...',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildModalTextField(
                                  controller: emailCtrl,
                                  label: 'Email',
                                  hint: 'email@example.com',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildModalTextField(
                            controller: originCtrl,
                            label: 'Place of Origin',
                            hint: 'City / Province',
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Interest Topic / Package',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFD1D5DB)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: topicOptions.contains(selectedTopic) ? selectedTopic : topicOptions.first,
                                isExpanded: true,
                                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Color(0xFF1F2937)),
                                items: topicOptions.map((t) => DropdownMenuItem(value: t, child: Text(t, overflow: TextOverflow.ellipsis))).toList(),
                                onChanged: (val) {
                                  if (val != null) setModalState(() => selectedTopic = val);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Guests (Min. 6)',
                                      style: TextStyle(fontFamily: 'Poppins', fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: const Color(0xFFD1D5DB)),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          IconButton(
                                            icon: Icon(
                                              Icons.remove_circle_outline,
                                              size: 18,
                                              color: editGuests > 6 ? const Color(0xFF0F4E31) : Colors.grey.shade400,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: editGuests > 6 ? () => setModalState(() => editGuests--) : null,
                                          ),
                                          Text(
                                            '$editGuests',
                                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w700),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add_circle_outline, size: 18, color: Color(0xFF0F4E31)),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () => setModalState(() => editGuests++),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildModalTextField(
                                  controller: dateCtrl,
                                  label: 'Preferred Date',
                                  hint: 'e.g. Nov 15, 2026',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildModalTextField(
                            controller: msgCtrl,
                            label: 'Message / Special Requests',
                            hint: 'Additional notes or requirements...',
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Update Status Chips
                  const Text('Update Status', style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: InquiryStatusType.values.map((st) {
                      final isSel = selected == st;
                      return ChoiceChip(
                        label: Text(
                          _statusName(st),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11.5,
                            color: isSel ? Colors.white : const Color(0xFF374151),
                          ),
                        ),
                        selected: isSel,
                        selectedColor: const Color(0xFF0F4E31),
                        onSelected: (val) {
                          if (val) setModalState(() => selected = st);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  // Staff Notes / Quotation Details
                  const Text('Staff Notes / Quotation Details', style: TextStyle(fontFamily: 'Poppins', fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 3,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText: 'e.g. Quoted ₱2,100 for 6 pax with complimentary tablea tasting.',
                      contentPadding: const EdgeInsets.all(12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Save & Update Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final updated = item.copyWith(
                          visitorName: item.visitorName,
                          phone: phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : item.phone,
                          email: emailCtrl.text.trim().isNotEmpty ? emailCtrl.text.trim() : item.email,
                          placeOfOrigin: originCtrl.text.trim(),
                          interestTopic: selectedTopic,
                          preferredDate: dateCtrl.text.trim().isNotEmpty ? dateCtrl.text.trim() : item.preferredDate,
                          estimatedGuests: editGuests,
                          message: msgCtrl.text.trim(),
                          status: selected,
                          adminResponse: noteCtrl.text.trim(),
                        );
                        InquiryStore.instance.updateInquiry(updated);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Updated ${item.inquiryRef} successfully!')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F4E31),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Save & Update Inquiry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _statusName(InquiryStatusType status) {
    switch (status) {
      case InquiryStatusType.newInquiry:
        return 'New';
      case InquiryStatusType.inProgress:
        return 'In Progress';
      case InquiryStatusType.quoted:
        return 'Quoted';
      case InquiryStatusType.booked:
        return 'Booked';
      case InquiryStatusType.closed:
        return 'Closed';
    }
  }
}
