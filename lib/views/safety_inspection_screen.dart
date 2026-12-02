import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../models/safety_inspection.dart';
import '../widgets/app_svg.dart';
import '../widgets/status_pill.dart';
import 'bike_detail_screen.dart';

/// Safety Inspection & Roadworthiness Check Screen
class SafetyInspectionScreen extends StatefulWidget {
  final String? preselectedBikeId;

  const SafetyInspectionScreen({super.key, this.preselectedBikeId});

  @override
  State<SafetyInspectionScreen> createState() => _SafetyInspectionScreenState();
}

class _SafetyInspectionScreenState extends State<SafetyInspectionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedBikeId;
  bool _brakesOk = true;
  bool _lightsOk = true;
  bool _tiresOk = true;
  bool _helmetGearOk = true;
  String _decisionStatus = 'PASSED';
  final TextEditingController _remarksController = TextEditingController();
  String _historyFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _selectedBikeId = widget.preselectedBikeId;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _updateDecisionStatus() {
    setState(() {
      _decisionStatus =
          (_brakesOk && _lightsOk && _tiresOk && _helmetGearOk) ? 'PASSED' : 'FLAGGED';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final union = context.watch<UnionController>();
    final auth = context.watch<AuthController>();

    final allBikes = union.bikes;
    if (_selectedBikeId == null && allBikes.isNotEmpty) {
      _selectedBikeId = allBikes.first.id;
    }

    final currentBike = allBikes.firstWhere(
      (b) => b.id == _selectedBikeId,
      orElse: () => allBikes.first,
    );

    final allInspections = union.inspections;
    final filteredInspections = allInspections.where((i) {
      if (_historyFilter == 'ALL') return true;
      return i.status.toUpperCase() == _historyFilter;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Safety Inspections'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryGreen,
          labelColor: AppTheme.primaryGreen,
          unselectedLabelColor: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          tabs: const [
            Tab(icon: AppSvg(AppSvgIcon.shieldCheck, size: 18), text: 'Conduct Check'),
            Tab(icon: AppSvg(AppSvgIcon.clock, size: 18), text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: isDark ? const Color(0xFF161E2E) : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Select Motorcycle',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedBikeId,
                          isExpanded: true,
                          items: allBikes.map((b) {
                            return DropdownMenuItem(
                              value: b.id,
                              child: Text(
                                '${b.plateNumber} • ${b.model} (${b.riderName ?? "Unassigned"})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedBikeId = val),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Status: ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                                StatusPill(status: currentBike.inspectionStatus),
                              ],
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BikeDetailScreen(bike: currentBike),
                                  ),
                                );
                              },
                              child: const Text('Bike Details'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Card(
                  color: isDark ? const Color(0xFF161E2E) : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '4-Point Safety Checklist',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        _checklistSwitch(
                          icon: AppSvgIcon.gauge,
                          title: '1. Dual Braking System',
                          subtitle: 'Front and rear brakes hold firmly',
                          value: _brakesOk,
                          onChanged: (val) {
                            _brakesOk = val;
                            _updateDecisionStatus();
                          },
                        ),
                        const Divider(),
                        _checklistSwitch(
                          icon: AppSvgIcon.lightbulb,
                          title: '2. Headlights & Signals',
                          subtitle: 'Headbeam, brake light, and indicators',
                          value: _lightsOk,
                          onChanged: (val) {
                            _lightsOk = val;
                            _updateDecisionStatus();
                          },
                        ),
                        const Divider(),
                        _checklistSwitch(
                          icon: AppSvgIcon.tire,
                          title: '3. Tyre Tread & Pressure',
                          subtitle: 'Minimum 2mm tread depth without damage',
                          value: _tiresOk,
                          onChanged: (val) {
                            _tiresOk = val;
                            _updateDecisionStatus();
                          },
                        ),
                        const Divider(),
                        _checklistSwitch(
                          icon: AppSvgIcon.helmet,
                          title: '4. Dual Certified Helmets',
                          subtitle: 'Rider and passenger helmets present',
                          value: _helmetGearOk,
                          onChanged: (val) {
                            _helmetGearOk = val;
                            _updateDecisionStatus();
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Card(
                  color: isDark ? const Color(0xFF161E2E) : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Inspection Verdict',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _verdictChip('PASSED', AppTheme.primaryGreen, AppSvgIcon.checkCircle),
                            const SizedBox(width: 8),
                            _verdictChip(
                                'FLAGGED', AppTheme.statusFlagged, AppSvgIcon.alertTriangle),
                            const SizedBox(width: 8),
                            _verdictChip('PENDING', AppTheme.statusPending, AppSvgIcon.clock),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _remarksController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Inspector Notes',
                            hintText: 'e.g. Rear tyre tread low, needs replacement',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                ElevatedButton.icon(
                  onPressed: () {
                    final inspectorName = auth.currentProfile?.fullName ?? 'Safety Inspector';
                    final inspectorId = auth.currentProfile?.id;

                    union.recordSafetyInspection(
                      bikeId: currentBike.id,
                      brakesOk: _brakesOk,
                      lightsOk: _lightsOk,
                      tiresOk: _tiresOk,
                      helmetGearOk: _helmetGearOk,
                      status: _decisionStatus,
                      remarks: _remarksController.text.trim().isEmpty
                          ? null
                          : _remarksController.text.trim(),
                      inspectorProfileId: inspectorId,
                      inspectorName: inspectorName,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('Inspection saved for ${currentBike.plateNumber}: $_decisionStatus'),
                        backgroundColor: _decisionStatus == 'PASSED'
                            ? AppTheme.primaryGreen
                            : AppTheme.statusFlagged,
                      ),
                    );

                    _remarksController.clear();
                    _tabController.animateTo(1);
                  },
                  icon: const AppSvg(AppSvgIcon.checkCircle, size: 18, color: Colors.white),
                  label: Text('Record Inspection (${currentBike.plateNumber})'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _decisionStatus == 'PASSED'
                        ? AppTheme.primaryGreen
                        : (_decisionStatus == 'FLAGGED'
                            ? AppTheme.statusFlagged
                            : AppTheme.goldenAmber),
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _historyFilterChip('ALL', 'All (${allInspections.length})'),
                      const SizedBox(width: 8),
                      _historyFilterChip(
                          'PASSED', 'Passed (${allInspections.where((i) => i.isPassed).length})'),
                      const SizedBox(width: 8),
                      _historyFilterChip(
                          'FLAGGED', 'Flagged (${allInspections.where((i) => i.isFlagged).length})'),
                      const SizedBox(width: 8),
                      _historyFilterChip(
                          'PENDING', 'Pending (${allInspections.where((i) => i.isPending).length})'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: filteredInspections.isEmpty
                    ? const Center(
                        child: Text(
                          'No inspection records found.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredInspections.length,
                        itemBuilder: (context, index) =>
                            _inspectionRecordCard(filteredInspections[index], isDark),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _checklistSwitch({
    required AppSvgIcon icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          AppSvg(icon, color: value ? AppTheme.primaryGreen : AppTheme.statusFlagged, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: AppTheme.primaryGreen,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _verdictChip(String status, Color color, AppSvgIcon icon) {
    final isSelected = _decisionStatus == status;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _decisionStatus = status),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade400,
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              AppSvg(icon, color: isSelected ? color : Colors.grey.shade600, size: 18),
              const SizedBox(height: 4),
              Text(
                status,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                  color: isSelected ? color : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _historyFilterChip(String filterKey, String label) {
    final isSelected = _historyFilter == filterKey;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _historyFilter = filterKey);
      },
      selectedColor: AppTheme.primaryGreen,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
      ),
    );
  }

  Widget _inspectionRecordCard(SafetyInspection insp, bool isDark) {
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
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        insp.plateNumber ?? 'BIKE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      insp.inspectionCode,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ],
                ),
                StatusPill(status: insp.status),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _miniCheck('Brakes', insp.brakesOk),
                const SizedBox(width: 12),
                _miniCheck('Lights', insp.lightsOk),
                const SizedBox(width: 12),
                _miniCheck('Tires', insp.tiresOk),
                const SizedBox(width: 12),
                _miniCheck('Helmet', insp.helmetGearOk),
              ],
            ),
            if (insp.remarks != null && insp.remarks!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                insp.remarks!,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Divider(height: 1, color: isDark ? const Color(0xFF273244) : const Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  insp.inspectorName ?? 'Station Officer',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                Text(
                  dateFormat.format(insp.inspectedAt),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniCheck(String label, bool isOk) {
    return Row(
      children: [
        AppSvg(
          isOk ? AppSvgIcon.checkCircle : AppSvgIcon.xCircle,
          size: 13,
          color: isOk ? AppTheme.primaryGreen : AppTheme.statusFlagged,
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
