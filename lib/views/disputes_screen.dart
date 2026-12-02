import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../models/compliance_dispute.dart';
import '../widgets/app_svg.dart';
import '../widgets/status_pill.dart';

/// Compliance & Levy Disputes Screen
class DisputesScreen extends StatefulWidget {
  final String? defaultRiderId;
  final String? defaultBikeId;

  const DisputesScreen({
    super.key,
    this.defaultRiderId,
    this.defaultBikeId,
  });

  @override
  State<DisputesScreen> createState() => _DisputesScreenState();
}

class _DisputesScreenState extends State<DisputesScreen> {
  String _selectedStatusFilter = 'ALL';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final union = context.watch<UnionController>();
    final auth = context.watch<AuthController>();

    final allDisputes = union.disputes;
    final filteredDisputes = allDisputes.where((d) {
      final matchesStatus =
          _selectedStatusFilter == 'ALL' || d.status.toUpperCase() == _selectedStatusFilter;
      final matchesQuery = _searchQuery.isEmpty ||
          d.ticketCode.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (d.plateNumber?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (d.riderName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      return matchesStatus && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Disputes & Appeals'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const AppSvg(AppSvgIcon.plusCircle, size: 20, color: AppTheme.primaryGreen),
            tooltip: 'File Appeal',
            onPressed: () => _showNewDisputeSheet(context, union, auth),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            color: isDark ? const Color(0xFF161E2E) : Colors.white,
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search ticket ID, plate, or subject...',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(13),
                      child: AppSvg(AppSvgIcon.search, size: 18),
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip('ALL', 'All (${allDisputes.length})'),
                      const SizedBox(width: 8),
                      _filterChip('OPEN', 'Open (${allDisputes.where((d) => d.isOpen).length})'),
                      const SizedBox(width: 8),
                      _filterChip('IN_REVIEW', 'In Review'),
                      const SizedBox(width: 8),
                      _filterChip(
                          'RESOLVED', 'Resolved (${allDisputes.where((d) => d.isResolved).length})'),
                      const SizedBox(width: 8),
                      _filterChip('REJECTED', 'Rejected'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filteredDisputes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppSvg(
                          AppSvgIcon.shieldCheck,
                          size: 48,
                          color: isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No disputes found',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showNewDisputeSheet(context, union, auth),
                          icon: const AppSvg(AppSvgIcon.plus, size: 16, color: Colors.white),
                          label: const Text('File Appeal'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: filteredDisputes.length,
                    itemBuilder: (context, index) => _buildDisputeCard(
                      context,
                      filteredDisputes[index],
                      union,
                      auth,
                      isDark,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewDisputeSheet(context, union, auth),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        icon: const AppSvg(AppSvgIcon.plus, size: 18, color: Colors.white),
        label: const Text('File Dispute', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _filterChip(String statusKey, String label) {
    final isSelected = _selectedStatusFilter == statusKey;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedStatusFilter = statusKey);
      },
      selectedColor: AppTheme.primaryGreen,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
      ),
    );
  }

  Widget _buildDisputeCard(
    BuildContext context,
    ComplianceDispute dispute,
    UnionController union,
    AuthController auth,
    bool isDark,
  ) {
    final dateFormat = DateFormat('dd MMM yyyy • HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isDark ? const Color(0xFF161E2E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        dispute.ticketCode,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (dispute.plateNumber != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          dispute.plateNumber!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                StatusPill(status: dispute.status),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              dispute.subject,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              dispute.description,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
              ),
            ),
            if (dispute.resolutionNotes != null && dispute.resolutionNotes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSvg(AppSvgIcon.checkCircle, size: 16, color: AppTheme.primaryGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Resolution:',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(dispute.resolutionNotes!, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Divider(height: 1, color: isDark ? const Color(0xFF273244) : const Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${dispute.riderName ?? "Rider"} • ${dateFormat.format(dispute.createdAt)}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                if ((auth.isAdmin || auth.isExecutive) && dispute.isOpen)
                  TextButton.icon(
                    onPressed: () => _showResolveDisputeDialog(context, dispute, union),
                    icon: const AppSvg(AppSvgIcon.gavel, size: 15, color: AppTheme.goldenAmber),
                    label: const Text('Resolve'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.goldenAmber,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showNewDisputeSheet(BuildContext context, UnionController union, AuthController auth) {
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? selectedRiderId =
        widget.defaultRiderId ?? auth.currentRider?.id ?? union.riders.first.id;
    String? selectedBikeId = widget.defaultBikeId ?? auth.currentBike?.id ?? union.bikes.first.id;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'File Dispute or Appeal',
                          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          icon: const AppSvg(AppSvgIcon.close, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRiderId,
                      decoration: const InputDecoration(labelText: 'Rider'),
                      items: union.riders
                          .map((r) => DropdownMenuItem(
                                value: r.id,
                                child: Text('${r.fullName} (${r.riderCode})'),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setSheetState(() {
                          selectedRiderId = val;
                          final matchBike = union.bikes.firstWhere(
                            (b) => b.riderId == val,
                            orElse: () => union.bikes.first,
                          );
                          selectedBikeId = matchBike.id;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedBikeId,
                      decoration: const InputDecoration(labelText: 'Motorcycle Plate'),
                      items: union.bikes
                          .map((b) => DropdownMenuItem(
                                value: b.id,
                                child: Text('${b.plateNumber} • ${b.model}'),
                              ))
                          .toList(),
                      onChanged: (val) => setSheetState(() => selectedBikeId = val),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: subjectCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        hintText: 'e.g. Duplicate daily levy collected',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Details',
                        hintText: 'Describe what happened and attach any receipt code...',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (subjectCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter subject and details.')),
                          );
                          return;
                        }
                        union.submitDispute(
                          riderId: selectedRiderId!,
                          bikeId: selectedBikeId!,
                          subject: subjectCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Appeal submitted.'),
                            backgroundColor: AppTheme.primaryGreen,
                          ),
                        );
                      },
                      child: const Text('Submit Appeal'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showResolveDisputeDialog(
      BuildContext context, ComplianceDispute dispute, UnionController union) {
    final resolutionCtrl = TextEditingController();
    String selectedStatus = 'RESOLVED';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Resolve ${dispute.ticketCode}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(dispute.subject, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: const InputDecoration(labelText: 'Outcome'),
                      items: const [
                        DropdownMenuItem(value: 'RESOLVED', child: Text('RESOLVED - Approved')),
                        DropdownMenuItem(value: 'REJECTED', child: Text('REJECTED - Upheld')),
                      ],
                      onChanged: (val) => setDialogState(() => selectedStatus = val!),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: resolutionCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Resolution Notes',
                        hintText: 'Enter decision notes...',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (resolutionCtrl.text.trim().isEmpty) return;
                    union.resolveDispute(
                      disputeId: dispute.id,
                      status: selectedStatus,
                      resolutionNotes: resolutionCtrl.text.trim(),
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${dispute.ticketCode} marked $selectedStatus.'),
                        backgroundColor: AppTheme.primaryGreen,
                      ),
                    );
                  },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
