import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/data/service/spending_limit_service.dart';
import 'package:dompetlog/presentation/home_screen/widget/app_drawer.dart';
import 'package:dompetlog/presentation/home_screen/widget/balance_card.dart';
import 'package:dompetlog/presentation/home_screen/widget/home_quick_actions.dart';
import 'package:dompetlog/presentation/home_screen/widget/section_header.dart';
import 'package:dompetlog/presentation/widgets/profile_avatar_image.dart';
import 'package:dompetlog/presentation/widgets/transaction_item_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<TransactionMap> _transactions = [];
  double _balance = 0.0;
  bool _isLoading = true;

  String _remainingLimitText = '--%';
  bool _isLimitWarning = false;
  int _todayTransactionCount = 0;
  double _storagePercentage = 100.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await TransactionRepository.instance.executeDueAutoTransactions();
    final rows = await TransactionRepository.instance.getAllTransactions();
    final summary = await TransactionRepository.instance.getSummary();
    final currentBalance =
        AppPreferences.initialBalance + (summary['balance'] ?? 0.0);

    await _refreshQuickMetrics(currentBalance, allTransactions: rows);

    if (!mounted) return;
    setState(() {
      _transactions = rows.take(10).toList();
      _balance = currentBalance;
      _isLoading = false;
    });
  }

  String _currentYearMonth(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    return '${date.year}-$m';
  }

  String _todayIsoString(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  Future<void> _refreshQuickMetrics(
    double currentBalance, {
    List<TransactionMap>? allTransactions,
  }) async {
    final now = DateTime.now();

    // 1. Sisa persentase batas pengeluaran
    final limitStatus = await SpendingLimitService.instance.getCurrentStatus();
    String remainingText = '--%';
    bool warning = false;
    if (limitStatus.isEnabled && limitStatus.limitAmount > 0) {
      final usedPct = limitStatus.percentage;
      final remPct = (100.0 - usedPct).clamp(0.0, 100.0);
      remainingText = '${remPct.toStringAsFixed(0)}%';
      warning = usedPct >= 80.0;
    }

    // 2. Jumlah transaksi hari ini
    final transactions = allTransactions ??
        await TransactionRepository.instance.getAllTransactions();
    final todayStr = _todayIsoString(now);
    final todayCount = transactions.where((trx) {
      final rawDate = (trx['date'] ?? '').toString();
      return rawDate.startsWith(todayStr);
    }).length;

    // 3. Persentase penyimpanan dihitung dari tanggal 1 tiap bulan
    final currentMonth = _currentYearMonth(now);
    final savedMonth = AppPreferences.monthlyBaselineMonth;
    double baseline = AppPreferences.monthlyBaselineAmount;

    if (savedMonth != currentMonth) {
      // Awal bulan baru: baseline di-reset ke 0 dulu meski saldo aktual sudah ada
      baseline = 0.0;
      await AppPreferences.setMonthlyBaselineMonth(currentMonth);
      await AppPreferences.setMonthlyBaselineAmount(0.0);
    }

    if (currentBalance > baseline && currentBalance > 0) {
      // Dana masuk melebihi baseline yang tercatat -> baseline naik & jadi 100%
      baseline = currentBalance;
      await AppPreferences.setMonthlyBaselineAmount(baseline);
    }

    double storagePct = 0.0;
    if (baseline > 0 && currentBalance > 0) {
      storagePct = ((currentBalance / baseline) * 100.0).clamp(0.0, 100.0);
    } else {
      storagePct = 0.0;
    }

    if (!mounted) return;
    setState(() {
      _remainingLimitText = remainingText;
      _isLimitWarning = warning;
      _todayTransactionCount = todayCount;
      _storagePercentage = storagePct;
    });
  }

  Future<void> _showEditInitialBalanceDialog() async {
    final controller = TextEditingController(
      text: AppPreferences.initialBalance > 0
          ? AppPreferences.initialBalance.toInt().toString()
          : '',
    );

    final double? newInitial = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Atur Saldo Penyimpanan',
          style: TextStyle(
            color: Color(0xFF1A1D26),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan nominal uang penyimpanan awalmu. Setiap pemasukan dan pengeluaran akan otomatis menambah atau mengurangi saldo ini.',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: '800000',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF8E95A2)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final clean =
                  controller.text.replaceAll(RegExp(r'[^0-9]'), '');
              final val = double.tryParse(clean) ?? 0.0;
              Navigator.of(ctx).pop(val);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF437BF3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newInitial != null) {
      await AppPreferences.setInitialBalance(newInitial);
      _loadData();
    }
  }

  String _formatCurrency(
    double value, {
    bool withSign = false,
    bool isIncome = false,
  }) {
    final bool isNegative = value < 0;
    final int absVal = value.abs().round();
    final String formatted = absVal.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );

    if (withSign) {
      return '${isIncome ? '+' : '-'} Rp $formatted';
    }
    return '${isNegative ? '-' : ''}Rp $formatted';
  }

  String _formatDisplayDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;

    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final String day = parsed.day.toString().padLeft(2, '0');
    final String month = months[parsed.month - 1];
    return '$day $month ${parsed.year}';
  }

  Future<void> _navigateAndRefresh(String route) async {
    await context.push(route);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final String userName = AppPreferences.userName;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColor.white,
      endDrawer: const AppDrawer(),
      onEndDrawerChanged: (isOpened) {
        if (!isOpened) {
          _loadData();
        }
      },
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateAndRefresh('/transaction/add'),
        backgroundColor: const Color(0xFF437BF3),
        foregroundColor: AppColor.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.add_rounded,
          size: 30,
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF437BF3),
          backgroundColor: AppColor.white,
          edgeOffset: 0,
          onRefresh: _loadData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Bagian Header, Kartu Saldo, Quick Actions, dan Judul Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Profil & Hamburger Menu
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFF1F3F6),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.05),
                                width: 1,
                              ),
                            ),
                            child: ClipOval(
                              child: ProfileAvatarImage(
                                imagePath: AppPreferences.profileImage,
                                isCustomFile: AppPreferences.isCustomPhoto,
                                size: 48,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Hello, $userName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF8E95A2),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Welcome Back!',
                                  style: TextStyle(
                                    color: Color(0xFF1A1D26),
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () {
                                _scaffoldKey.currentState?.openEndDrawer();
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.03),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.menu_rounded,
                                  color: Color(0xFF6B7280),
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Kartu Saldo Dinamis dari SQLite
                      BalanceCard(
                        balance: _formatCurrency(_balance),
                        onTap: _showEditInitialBalanceDialog,
                      ),

                      const SizedBox(height: 16),

                      // 4 Tombol Cepat: Sisa Limit, Hari Ini, Simpanan %, Kalkulator
                      HomeQuickActions(
                        remainingLimitText: _remainingLimitText,
                        isLimitWarning: _isLimitWarning,
                        todayTransactionCount: _todayTransactionCount,
                        storagePercentage: _storagePercentage,
                      ),

                      const SizedBox(height: 20),

                      // Header Section Transaksi Terakhir
                      SectionHeader(
                        title: 'Transaksi terakhir',
                        actionText: 'Semua',
                        onActionTap: () => _navigateAndRefresh('/transaction'),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Konten Daftar Transaksi (Maksimal 10 item)
              if (_isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF437BF3),
                    ),
                  ),
                )
              else if (_transactions.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 48,
                            color: Colors.black.withValues(alpha: 0.16),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum ada transaksi',
                            style: TextStyle(
                              color: Color(0xFF1A1D26),
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Ketuk tombol + di kanan bawah untuk mencatat pemasukan atau pengeluaran pertamamu.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF8E95A2),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
                  sliver: SliverList.separated(
                    itemCount: _transactions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final tx = _transactions[index];
                      final int id = tx['id'] as int;
                      final bool isIncome = tx['type'] == 'income';
                      final double amount = (tx['amount'] as num).toDouble();

                      return TransactionItemCard(
                        itemKey: ValueKey(id),
                        title: tx['title'] as String,
                        date: _formatDisplayDate(tx['date'] as String),
                        amount: _formatCurrency(
                          amount,
                          withSign: true,
                          isIncome: isIncome,
                        ),
                        category: tx['category'] as String,
                        imageAsset: tx['icon_path'] as String,
                        bgColor: Color(tx['color_hex'] as int),
                        isIncome: isIncome,
                        onTap: () => _navigateAndRefresh('/transaction/$id'),
                        onEdit: () => _navigateAndRefresh('/transaction/$id'),
                        onDelete: () async {
                          await TransactionRepository.instance
                              .deleteTransaction(id);
                          _loadData();
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}