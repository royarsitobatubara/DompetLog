import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/core/app_image.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/database/database_helper.dart';
import 'package:dompetlog/data/model/drawer_menu_item.dart';
import 'package:dompetlog/presentation/widgets/profile_avatar_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  static const List<DrawerMenuItem> _menuItems = [
    DrawerMenuItem(
      title: 'Profile',
      icon: Icons.person_outline_rounded,
      route: '/profile',
      iconColor: Color(0xFF437BF3),
      section: 'AKUN',
    ),
    DrawerMenuItem(
      title: 'Pemasukan',
      icon: Icons.arrow_downward_rounded,
      route: '/transaction/income',
      iconColor: Color(0xFF437BF3),
      section: 'TRANSAKSI',
    ),
    DrawerMenuItem(
      title: 'Pengeluaran',
      icon: Icons.arrow_upward_rounded,
      route: '/transaction/outcome',
      iconColor: Color(0xFFEF4444),
      section: 'TRANSAKSI',
    ),
    DrawerMenuItem(
      title: 'Pemasukan Otomatis',
      icon: Icons.autorenew_rounded,
      route: '/auto_income',
      iconColor: Color(0xFF0EA5E9),
      section: 'OTOMATISASI & KONTROL',
    ),
    DrawerMenuItem(
      title: 'Pengeluaran Otomatis',
      icon: Icons.event_repeat_rounded,
      route: '/auto_outcome',
      iconColor: Color(0xFFEE6C00),
      section: 'OTOMATISASI & KONTROL',
    ),
    DrawerMenuItem(
      title: 'Batasi Pengeluaran',
      icon: Icons.shield_outlined,
      route: '/budget_limit',
      iconColor: Color(0xFFF59E0B),
      section: 'OTOMATISASI & KONTROL',
    ),
    DrawerMenuItem(
      title: 'Semua Transaksi',
      icon: Icons.receipt_long_rounded,
      route: '/transaction',
      iconColor: Color(0xFF437BF3),
      section: 'RIWAYAT & LAPORAN',
    ),
    DrawerMenuItem(
      title: 'Laporan Transaksi',
      icon: Icons.bar_chart_rounded,
      route: '/report',
      iconColor: Color(0xFF8B5CF6),
      section: 'RIWAYAT & LAPORAN',
    ),
    DrawerMenuItem(
      title: 'Notifikasi',
      icon: Icons.notifications_none_rounded,
      route: '/notification',
      iconColor: Color(0xFF1A1D26),
      section: 'LAINNYA',
    ),
  ];

  Future<void> _confirmAndResetApp(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFEF4444),
              size: 24,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Reset Semua Data?',
                style: TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Seluruh catatan transaksi, jadwal otomatis, pengaturan profil, dan preferensi akan dihapus permanen seperti aplikasi baru. Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 13.5,
            height: 1.5,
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
              'Hapus Semua',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);

    // 1. Tutup drawer
    navigator.pop();

    // 2. Hapus database SQLite & bersihkan SharedPreferences
    await DatabaseHelper.instance.resetDatabase();
    await AppPreferences.clearAll();

    // 3. Re-inisialisasi database kosong baru agar siap dipakai lagi
    await DatabaseHelper.instance.database;

    // 4. Arahkan kembali ke layar awal (Splash / Starting) dan hapus history rute
    router.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final String userName = AppPreferences.userName;
    final String currentLocation = GoRouterState.of(context).uri.toString();

    return Drawer(
      backgroundColor: AppColor.white,
      width: MediaQuery.of(context).size.width * 0.78,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // 1. Header Profil Pengguna di Atas Drawer
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 20, 16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF1F3F6),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.06),
                      ),
                    ),
                    child: ClipOval(
                      child: ProfileAvatarImage(
                        imagePath: AppPreferences.profileImage,
                        isCustomFile: AppPreferences.isCustomPhoto,
                        size: 50,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF1A1D26),
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'DompetLog Personal',
                          style: TextStyle(
                            color: Color(0xFF8E95A2),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF8E95A2),
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),

            Divider(
              height: 1,
              color: Colors.black.withValues(alpha: 0.06),
            ),

            // 2. Daftar Menu Dinamis + Item Reset Data di Paling Bawah List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                itemCount: _menuItems.length + 1,
                itemBuilder: (context, index) {
                  // Item terakhir: Reset Data Aplikasi (ikut ter-scroll di section LAINNYA)
                  if (index == _menuItems.length) {
                    return _DrawerTile(
                      item: const DrawerMenuItem(
                        title: 'Reset Data Aplikasi',
                        icon: Icons.delete_forever_rounded,
                        route: '',
                        iconColor: Color(0xFFEF4444),
                      ),
                      isActive: false,
                      titleColor: const Color(0xFFEF4444),
                      onTap: () => _confirmAndResetApp(context),
                    );
                  }

                  final item = _menuItems[index];
                  final bool isActive = currentLocation == item.route;

                  final bool showSectionHeader = item.section != null &&
                      (index == 0 ||
                          _menuItems[index - 1].section != item.section);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showSectionHeader)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            12,
                            index == 0 ? 4 : 16,
                            12,
                            6,
                          ),
                          child: Text(
                            item.section!,
                            style: const TextStyle(
                              color: Color(0xFF8E95A2),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      _DrawerTile(
                        item: item,
                        isActive: isActive,
                        onTap: () async {
                          final navigator = Navigator.of(context);
                          final router = GoRouter.of(context);

                          navigator.pop();

                          if (!isActive) {
                            await Future.delayed(
                              const Duration(milliseconds: 230),
                            );
                            router.push(item.route);
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
            ),

            Divider(
              height: 1,
              color: Colors.black.withValues(alpha: 0.06),
            ),

            // 3. Footer Versi Aplikasi
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        AppImage.logo,
                        width: 18,
                        height: 18,
                        cacheWidth: 96,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'DompetLog',
                        style: TextStyle(
                          color: Color(0xFF1A1D26),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'v1.0.0',
                    style: TextStyle(
                      color: Color(0xFF8E95A2),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final DrawerMenuItem item;
  final bool isActive;
  final VoidCallback onTap;
  final Color? titleColor;

  const _DrawerTile({
    required this.item,
    required this.isActive,
    required this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isActive
            ? const Color(0xFF437BF3).withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: item.iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.icon,
                    color: item.iconColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      color: titleColor ??
                          (isActive
                              ? const Color(0xFF437BF3)
                              : const Color(0xFF1A1D26)),
                      fontSize: 14.5,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isActive
                      ? const Color(0xFF437BF3)
                      : const Color(0xFFB0B7C3),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}