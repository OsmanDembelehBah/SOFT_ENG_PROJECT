import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/union_controller.dart';
import '../models/app_notification.dart';
import '../models/union_announcement.dart';
import '../widgets/app_svg.dart';

/// Union Announcements & Alerts Screen
class AnnouncementsScreen extends StatefulWidget {
  final int initialTabIndex;

  const AnnouncementsScreen({super.key, this.initialTabIndex = 0});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPriorityFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final union = context.watch<UnionController>();

    final announcements = union.announcements;
    final filteredAnnouncements = announcements.where((a) {
      if (_selectedPriorityFilter == 'ALL') return true;
      return a.priority.toUpperCase() == _selectedPriorityFilter;
    }).toList();

    final notifications = union.notifications;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Announcements & Alerts'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryGreen,
          labelColor: AppTheme.primaryGreen,
          unselectedLabelColor: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          tabs: [
            Tab(
              icon: const AppSvg(AppSvgIcon.megaphone, size: 18),
              text: 'Notices (${announcements.length})',
            ),
            Tab(
              icon: const AppSvg(AppSvgIcon.bell, size: 18),
              text: 'Alerts (${notifications.length})',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _priorityFilterChip('ALL', 'All'),
                      const SizedBox(width: 8),
                      _priorityFilterChip('URGENT', 'Urgent'),
                      const SizedBox(width: 8),
                      _priorityFilterChip('HIGH', 'High'),
                      const SizedBox(width: 8),
                      _priorityFilterChip('NORMAL', 'Standard'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: filteredAnnouncements.isEmpty
                    ? const Center(
                        child: Text(
                          'No notices in this category.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredAnnouncements.length,
                        itemBuilder: (context, index) =>
                            _announcementCard(filteredAnnouncements[index], isDark),
                      ),
              ),
            ],
          ),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${notifications.where((n) => !n.isRead).length} Unread',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    TextButton(
                      onPressed: () => union.markAllNotificationsRead(),
                      child: const Text('Mark All Read',
                          style: TextStyle(color: AppTheme.primaryGreen)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: notifications.isEmpty
                    ? const Center(
                        child: Text(
                          'No alerts yet.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: notifications.length,
                        itemBuilder: (context, index) =>
                            _notificationCard(context, notifications[index], union, isDark),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priorityFilterChip(String key, String label) {
    final isSelected = _selectedPriorityFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedPriorityFilter = key);
      },
      selectedColor: AppTheme.primaryGreen,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
      ),
    );
  }

  Widget _announcementCard(UnionAnnouncement a, bool isDark) {
    final dateFormat = DateFormat('dd MMM yyyy • HH:mm');
    Color badgeColor;
    switch (a.priority.toUpperCase()) {
      case 'URGENT':
        badgeColor = AppTheme.statusFlagged;
        break;
      case 'HIGH':
        badgeColor = AppTheme.goldenAmber;
        break;
      default:
        badgeColor = AppTheme.primaryGreen;
    }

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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    a.priority.toUpperCase(),
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  dateFormat.format(a.publishedAt),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              a.title,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              a.message,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: isDark ? const Color(0xFF273244) : const Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  a.publisherName ?? 'Union Secretary',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                Text(
                  a.zoneName ?? 'All Stations',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationCard(
      BuildContext context, AppNotification notif, UnionController union, bool isDark) {
    final dateFormat = DateFormat('dd MMM • HH:mm');
    final svgIcon = notif.category == 'PAYMENT'
        ? AppSvgIcon.receipt
        : (notif.category == 'INSPECTION' ? AppSvgIcon.shieldCheck : AppSvgIcon.bell);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: notif.isRead
          ? (isDark ? const Color(0xFF161E2E).withValues(alpha: 0.6) : const Color(0xFFF8FAFC))
          : (isDark ? const Color(0xFF161E2E) : Colors.white),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: notif.isRead
              ? Colors.grey.withValues(alpha: 0.14)
              : AppTheme.primaryGreen.withValues(alpha: 0.14),
          child: AppSvg(
            svgIcon,
            color: notif.isRead ? Colors.grey : AppTheme.primaryGreen,
            size: 18,
          ),
        ),
        title: Text(
          notif.title,
          style: TextStyle(
            fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3),
            Text(
              notif.body,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 4),
            Text(
              dateFormat.format(notif.createdAt),
              style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
        trailing: notif.isRead
            ? null
            : IconButton(
                icon: const AppSvg(AppSvgIcon.check, size: 17, color: AppTheme.primaryGreen),
                tooltip: 'Mark read',
                onPressed: () => union.markNotificationRead(notif.id),
              ),
      ),
    );
  }
}
