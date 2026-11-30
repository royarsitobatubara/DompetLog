import 'package:dompetlog/core/app_route.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/database/database_helper.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/data/service/notification_service.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.init();
  await DatabaseHelper.instance.database;
  await TransactionRepository.instance.executeDueAutoTransactions();
  await NotificationService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DompetLog',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRoute.router,
    );
  }
}