import 'dart:convert';
import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/service/notification_service.dart';
import 'package:dompetlog/presentation/notification_screen/widget/notification_empty_state.dart';
import 'package:dompetlog/presentation/notification_screen/widget/notification_history_tile.dart';
import 'package:dompetlog/presentation/notification_screen/widget/notification_settings_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _notifyWarning80 = true;
  bool _notifyExceeded100 = true;
  List _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final rawList = AppPreferences.inAppNotifications;
    final parsed = [];

    for (final item in rawList) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          parsed.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _notifyWarning80 = AppPreferences.notifyWarning80;
      _notifyExceeded100 = AppPreferences.notifyExceeded100;
      _notifications = parsed;
      _isLoading = false;
    });
  }

  Future<void> _saveNotifications() async {
    final encoded = _notifications.map((e) => jsonEncode(e)).toList();
    await AppPreferences.setInAppNotifications(encoded);
  }

  Future<void> _toggleWarning80(bool value) async {
    setState(() => _notifyWarning80 = value);
    await AppPreferences.setNotifyWarning80(value);
  }

  Future<void> _toggleExceeded100(bool value) async {
    setState(() => _notifyExceeded100 = value);
    await AppPreferences.setNotifyExceeded100(value);
  }

  Future<void> _markAsRead(int index) async {
    if (index < 0 || index >= _notifications.length) return;
    if (_notifications[index]['isRead'] == true) return;

    setState(() {
      _notifications[index]['isRead'] = true;
    });
    await _saveNotifications();
  }

  Future<void> _clearAllNotifications() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_notifications.isEmpty) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Semua Riwayat?',
          style: TextStyle(
            color: Color(0xFF1A1D26),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Semua riwayat notifikasi dalam aplikasi akan dihapus.',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Color(0xFF8E95A2),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _notifications.clear());
    await AppPreferences.setInAppNotifications([]);
  }

  Future<void> _sendTestSystemNotification() async {
    await NotificationService.instance.showSystemAlert(
      title: 'DompetLog • Pengingat Pengeluaran',
      body:
          'Notifikasi sistem HP aktif dan siap memberi tahu saat batas 80% atau 100% tercapai.',
      isCritical: false,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifikasi uji coba dikirim ke status bar HP'),
      ),
    );
  }

  String _formatRelativeTime(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    final parsed = DateTime.tryParse(isoString);
    if (parsed == null) return '';

    final diff = DateTime.now().difference(parsed);
    if (diff.inSeconds < 60) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final day = parsed.day.toString().padLeft(2, '0');
    return '$day ${months[parsed.month - 1]} ${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    final int unreadCount =
        _notifications.where((item) => item['isRead'] != true).length;

    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        context.pop();
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1A1D26),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Notifikasi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Material(
                    color: _notifications.isEmpty
                        ? const Color(0xFFF3F5F9)
                        : const Color(0xFFEF4444).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap:
                          _notifications.isEmpty ? null : _clearAllNotifications,
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.delete_sweep_outlined,
                          color: _notifications.isEmpty
                              ? const Color(0xFFB0B7C3)
                              : const Color(0xFFEF4444),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Konten Utama
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF437BF3),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                      children: [
                        const Text(
                          'PENGATURAN PERINGATAN',
                          style: TextStyle(
                            color: Color(0xFF8E95A2),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 10),
                        NotificationSettingsCard(
                          notifyWarning80: _notifyWarning80,
                          notifyExceeded100: _notifyExceeded100,
                          onChanged80: _toggleWarning80,
                          onChanged100: _toggleExceeded100,
                          onTestNotification: _sendTestSystemNotification,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'RIWAYAT DALAM APLIKASI',
                              style: TextStyle(
                                color: Color(0xFF8E95A2),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            if (unreadCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF437BF3)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '$unreadCount belum dibaca',
                                  style: const TextStyle(
                                    color: Color(0xFF437BF3),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_notifications.isEmpty)
                          const NotificationEmptyState()
                        else
                          ...List.generate(_notifications.length, (index) {
                            final item = _notifications[index];
                            return NotificationHistoryTile(
                              item: item,
                              relativeTime: _formatRelativeTime(
                                item['createdAt'] as String?,
                              ),
                              onTap: () => _markAsRead(index),
                            );
                          }),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}