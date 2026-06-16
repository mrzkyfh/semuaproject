import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_shell.dart';
import 'dashboard_screen_new.dart';
import 'kasir_screen_new.dart';
import 'produk_screen_new.dart';
import 'riwayat_screen_new.dart';
import 'laporan_screen_new.dart';
import 'ai_assistant_screen_new.dart';
import 'pengaturan_screen_new.dart';
import 'pengeluaran_screen_new.dart';
import 'bluetooth_screen.dart';

// Bluetooth page wrapper for IndexedStack
class BluetoothContent extends StatelessWidget {
  const BluetoothContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const BluetoothScreen();
  }
}

// ─── Navigation State ─────────────────────────────────────────────────────────

enum AppPage {
  kasir,
  dashboard,
  produk,
  riwayat,
  laporan,
  pengeluaran,
  aiAssistant,
  pengaturan,
  bluetooth,
}

final currentPageProvider = StateProvider<AppPage>((ref) => AppPage.kasir);

// ─── Main Shell ───────────────────────────────────────────────────────────────

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const Map<AppPage, String> _titles = {
    AppPage.kasir: 'Register',
    AppPage.dashboard: 'Dashboard',
    AppPage.produk: 'Produk',
    AppPage.riwayat: 'Riwayat Pesanan',
    AppPage.laporan: 'Laporan',
    AppPage.pengeluaran: 'Pengeluaran',
    AppPage.aiAssistant: 'AI Assistant',
    AppPage.pengaturan: 'Pengaturan',
    AppPage.bluetooth: 'Printer Bluetooth',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPage = ref.watch(currentPageProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 800;
          final isTablet = constraints.maxWidth >= 800 && constraints.maxWidth < 1200;
          
          return Container(
            margin: EdgeInsets.all(isMobile ? 0 : 14),
            decoration: BoxDecoration(
              color: AppColors.panel,
              borderRadius: isMobile ? null : BorderRadius.circular(12),
              border: isMobile ? null : Border.all(color: const Color(0xFFCFE0F5)),
              boxShadow: isMobile ? [] : [
                BoxShadow(
                  color: const Color(0xFF0F1B2D).withOpacity(0.08),
                  blurRadius: 50,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: isMobile ? BorderRadius.zero : BorderRadius.circular(12),
              child: Row(
                children: [
                  if (!isMobile)
                    _Sidebar(
                      currentPage: currentPage,
                      isCondensed: isTablet,
                    ),

                  // ── Workspace ────────────────────────────────────────────────
                  Expanded(
                    child: Column(
                      children: [
                        // Top bar
                        _TopBar(
                          title: _titles[currentPage] ?? 'OmzetAi',
                          userEmail: authState.user?.email,
                          showMenuButton: isMobile,
                          onMenuPressed: () => Scaffold.of(context).openDrawer(),
                          onLogout: () => ref.read(authProvider.notifier).logout(),
                        ),
                        // Content
                        Expanded(
                          child: _PageContent(currentPage: currentPage),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      drawer: AppPageDrawer(currentPage: currentPage),
    );
  }
}

// ─── Sidebar ──────────────────────────────────────────────────────────────────

class _Sidebar extends ConsumerWidget {
  final AppPage currentPage;
  final bool isCondensed;

  const _Sidebar({
    required this.currentPage,
    this.isCondensed = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: isCondensed ? 80 : 258,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FBFF),
        border: Border(right: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        children: [
          // Brand
          Padding(
            padding: EdgeInsets.fromLTRB(isCondensed ? 10 : 26, 22, isCondensed ? 10 : 26, 22),
            child: Row(
              mainAxisAlignment: isCondensed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Text(
                      'O',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
                if (!isCondensed) ...[
                  const SizedBox(width: 10),
                  const Text(
                    'OmzetAi',
                    style: TextStyle(
                      color: Color(0xFF344256),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Main nav
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isCondensed ? 8 : 16),
            child: Column(
              children: [
                _NavItem(
                  icon: Icons.point_of_sale,
                  label: 'Kasir',
                  page: AppPage.kasir,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  page: AppPage.dashboard,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Produk',
                  page: AppPage.produk,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.history,
                  label: 'Riwayat',
                  page: AppPage.riwayat,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.print,
                  label: 'Printer Bluetooth',
                  page: AppPage.bluetooth,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.bar_chart,
                  label: 'Laporan',
                  page: AppPage.laporan,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Pengeluaran',
                  page: AppPage.pengeluaran,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.smart_toy_outlined,
                  label: 'AI Assistant',
                  page: AppPage.aiAssistant,
                  currentPage: currentPage,
                  isCondensed: isCondensed,
                ),
              ],
            ),
          ),

          const Spacer(),

          // Footer nav
          Padding(
            padding: EdgeInsets.fromLTRB(isCondensed ? 8 : 16, 0, isCondensed ? 8 : 16, 8),
            child: _NavItem(
              icon: Icons.settings_outlined,
              label: 'Pengaturan',
              page: AppPage.pengaturan,
              currentPage: currentPage,
              isSubtle: true,
              isCondensed: isCondensed,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(isCondensed ? 8 : 16, 0, isCondensed ? 8 : 16, 22),
            child: _LogoutItem(isCondensed: isCondensed),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends ConsumerWidget {
  final IconData icon;
  final String label;
  final AppPage page;
  final AppPage currentPage;
  final bool isSubtle;
  final bool isCondensed;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.page,
    required this.currentPage,
    this.isSubtle = false,
    this.isCondensed = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = currentPage == page;

    if (isCondensed) {
      return Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => ref.read(currentPageProvider.notifier).state = page,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: isActive ? AppColors.dark : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isActive ? Colors.white : const Color(0xFF41516A),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ref.read(currentPageProvider.notifier).state = page,
        borderRadius: BorderRadius.circular(6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: isSubtle ? 42 : 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isActive ? AppColors.dark : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isActive ? Colors.white : const Color(0xFF41516A),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? Colors.white : const Color(0xFF41516A),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutItem extends ConsumerWidget {
  final bool isCondensed;
  const _LogoutItem({this.isCondensed = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ref.read(authProvider.notifier).logout(),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 42,
          padding: EdgeInsets.symmetric(horizontal: isCondensed ? 0 : 16),
          child: Row(
            mainAxisAlignment: isCondensed ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              const Icon(Icons.logout, size: 20, color: Color(0xFF41516A)),
              if (!isCondensed) ...[
                const SizedBox(width: 12),
                const Text(
                  'Logout',
                  style: TextStyle(
                    color: Color(0xFF41516A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Top Bar ──────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final String title;
  final String? userEmail;
  final VoidCallback onLogout;
  final bool showMenuButton;
  final VoidCallback? onMenuPressed;

  const _TopBar({
    required this.title,
    required this.userEmail,
    required this.onLogout,
    this.showMenuButton = false,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final initials = userEmail != null && userEmail!.isNotEmpty
        ? userEmail!.substring(0, 2).toUpperCase()
        : 'SM';

    return Container(
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          if (showMenuButton) ...[
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: onMenuPressed,
            ),
            const SizedBox(width: 8),
          ],
          // Title section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'OmzetAi - Smart POS System',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF8A94A5),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),

          // Profile section
          IntrinsicWidth(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _IconBtn(icon: Icons.store_outlined),
                const SizedBox(width: 8),
                _IconBtn(icon: Icons.help_outline),
                const SizedBox(width: 12),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      userEmail ?? 'Store Manager',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Inter',
                        color: Color(0xFF334155),
                      ),
                    ),
                    const Text(
                      'Main Branch',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Inter',
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  const _IconBtn({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line),
      ),
      child: Icon(icon, size: 18, color: const Color(0xFF334155)),
    );
  }
}

// ─── Page Content ─────────────────────────────────────────────────────────────

class _PageContent extends StatelessWidget {
  final AppPage currentPage;
  const _PageContent({required this.currentPage});

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      child: Container(
        color: const Color(0xFFF8FBFF),
        child: IndexedStack(
          index: AppPage.values.indexOf(currentPage),
          children: const [
            KasirContent(),
            DashboardContent(),
            ProdukContent(),
            RiwayatContent(),
            LaporanContent(),
            PengeluaranContent(),
            AIAssistantContent(),
            PengaturanContent(),
            BluetoothContent(),
          ],
        ),
      ),
    );
  }
}

class AppPageDrawer extends ConsumerWidget {
  final AppPage currentPage;
  const AppPageDrawer({super.key, required this.currentPage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: const Color(0xFFF8FBFF),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFFF8FBFF),
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'O',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'OmzetAi',
                    style: TextStyle(
                      color: Color(0xFF344256),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _NavItem(
                  icon: Icons.point_of_sale,
                  label: 'Kasir',
                  page: AppPage.kasir,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  page: AppPage.dashboard,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Produk',
                  page: AppPage.produk,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.history,
                  label: 'Riwayat',
                  page: AppPage.riwayat,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.bar_chart,
                  label: 'Laporan',
                  page: AppPage.laporan,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Pengeluaran',
                  page: AppPage.pengeluaran,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.print,
                  label: 'Printer Bluetooth',
                  page: AppPage.bluetooth,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.smart_toy_outlined,
                  label: 'AI Assistant',
                  page: AppPage.aiAssistant,
                  currentPage: currentPage,
                ),
                const SizedBox(height: 4),
                _NavItem(
                  icon: Icons.settings_outlined,
                  label: 'Pengaturan',
                  page: AppPage.pengaturan,
                  currentPage: currentPage,
                  isSubtle: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
