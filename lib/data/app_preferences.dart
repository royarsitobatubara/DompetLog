import 'package:dompetlog/core/app_image.dart';
import 'package:dompetlog/data/model/auto_transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static late SharedPreferences _prefs;

  static const String _keyFirstLaunch = 'is_first_launch';
  static const String _keyUserName = 'user_name';
  static const String _keyHideBalance = 'hide_balance';
  static const String _keyProfileImage = 'profile_image';
  static const String _keyIsCustomPhoto = 'is_custom_photo';
  static const String _keyAutoTransactions = 'auto_transactions';
  static const String _keyInitialBalance = 'initial_balance';
  static const String _keySpendingLimitEnabled = 'spending_limit_enabled';
  static const String _keySpendingLimitAmount = 'spending_limit_amount';
  static const String _keySpendingLimitPeriod = 'spending_limit_period'; // 'daily', 'monthly', 'yearly'
  static const String _keyNotifyWarning80 = 'notify_warning_80';
  static const String _keyNotifyExceeded100 = 'notify_exceeded_100';
  static const String _keyLastAlertSignature = 'last_alert_signature';
  static const String _keyInAppNotifications = 'in_app_notifications';
  static const String _keyMonthlyBaselineMonth = 'monthly_storage_baseline_month';
  static const String _keyMonthlyBaselineAmount = 'monthly_storage_baseline_amount';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static bool get isFirstLaunch => _prefs.getBool(_keyFirstLaunch) ?? true;
  static Future<bool> setFirstLaunch(bool value) =>
      _prefs.setBool(_keyFirstLaunch, value);

  static bool get hideBalance => _prefs.getBool(_keyHideBalance) ?? false;
  static Future<bool> setHideBalance(bool value) =>
      _prefs.setBool(_keyHideBalance, value);

  static String get userName => _prefs.getString(_keyUserName) ?? 'Pengguna';
  static Future<bool> setUserName(String value) =>
      _prefs.setString(_keyUserName, value);

  static double get initialBalance => _prefs.getDouble(_keyInitialBalance) ?? 0.0;
  static Future<bool> setInitialBalance(double value) =>
      _prefs.setDouble(_keyInitialBalance, value);

  static String get profileImage =>
      _prefs.getString(_keyProfileImage) ?? AppImage.profileDefault;
  static bool get isCustomPhoto => _prefs.getBool(_keyIsCustomPhoto) ?? false;
  static Future<void> setProfileImage(
    String path, {
    required bool isCustom,
  }) async {
    await _prefs.setString(_keyProfileImage, path);
    await _prefs.setBool(_keyIsCustomPhoto, isCustom);
  }

  static List<AutoTransactionModel> getAutoTransactions() {
    final String? raw = _prefs.getString(_keyAutoTransactions);
    if (raw == null || raw.isEmpty) return [];
    return AutoTransactionModel.decodeList(raw);
  }
  static Future<void> saveAutoTransactions(
      List<AutoTransactionModel> list) async {
    await _prefs.setString(
      _keyAutoTransactions,
      AutoTransactionModel.encodeList(list),
    );
  }

  static Future<void> clearAll() async {
    await _prefs.clear();
  }

  // Getter & Setter Batas Pengeluaran:
  static bool get spendingLimitEnabled => _prefs.getBool(_keySpendingLimitEnabled) ?? false;
  static Future<bool> setSpendingLimitEnabled(bool value) => _prefs.setBool(_keySpendingLimitEnabled, value);

  static double get spendingLimitAmount => _prefs.getDouble(_keySpendingLimitAmount) ?? 0.0;
  static Future<bool> setSpendingLimitAmount(double value) => _prefs.setDouble(_keySpendingLimitAmount, value);

  static String get spendingLimitPeriod => _prefs.getString(_keySpendingLimitPeriod) ?? 'daily';
  static Future<bool> setSpendingLimitPeriod(String value) => _prefs.setString(_keySpendingLimitPeriod, value);

  // Toggle Notifikasi (nantinya juga diatur dari /notification):
  static bool get notifyWarning80 => _prefs.getBool(_keyNotifyWarning80) ?? true;
  static Future<bool> setNotifyWarning80(bool value) =>_prefs.setBool(_keyNotifyWarning80, value);

  static bool get notifyExceeded100 => _prefs.getBool(_keyNotifyExceeded100) ?? true;
  static Future<bool> setNotifyExceeded100(bool value) => _prefs.setBool(_keyNotifyExceeded100, value);

  static String get lastAlertSignature => _prefs.getString(_keyLastAlertSignature) ?? '';
  static Future<bool> setLastAlertSignature(String value) => _prefs.setString(_keyLastAlertSignature, value);

  // Riwayat Notifikasi Dalam Aplikasi (JSON List String):
  static List<String> get inAppNotifications => _prefs.getStringList(_keyInAppNotifications) ?? [];
  static Future<bool> setInAppNotifications(List<String> list) => _prefs.setStringList(_keyInAppNotifications, list);

  static String get monthlyBaselineMonth => _prefs.getString(_keyMonthlyBaselineMonth) ?? '';
  static Future<void> setMonthlyBaselineMonth(String value) async {
    await _prefs.setString(_keyMonthlyBaselineMonth, value);
  }

  static double get monthlyBaselineAmount => _prefs.getDouble(_keyMonthlyBaselineAmount) ?? 0.0;
  static Future<void> setMonthlyBaselineAmount(double value) async {
    await _prefs.setDouble(_keyMonthlyBaselineAmount, value);
  }
}