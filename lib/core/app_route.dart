import 'package:dompetlog/presentation/action_transaction_screen/add_transaction_screen.dart';
import 'package:dompetlog/presentation/action_transaction_screen/edit_transaction_screen.dart';
import 'package:dompetlog/presentation/calculate_screen/calculate_screen.dart';
import 'package:dompetlog/presentation/control_transaction_screen/income_outomatic_screen.dart';
import 'package:dompetlog/presentation/control_transaction_screen/outcome_outomatic_screen.dart';
import 'package:dompetlog/presentation/error_screen/error_screen.dart';
import 'package:dompetlog/presentation/home_screen/home_screen.dart';
import 'package:dompetlog/presentation/initial_screen/splash_screen.dart';
import 'package:dompetlog/presentation/initial_screen/starting_screen.dart';
import 'package:dompetlog/presentation/limit_spending_screen/limit_spending_screen.dart';
import 'package:dompetlog/presentation/notification_screen/notification_screen.dart';
import 'package:dompetlog/presentation/profile_screen/profile_screen.dart';
import 'package:dompetlog/presentation/report_screen/report_screen.dart';
import 'package:dompetlog/presentation/transaction_screen/transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRoute {
  AppRoute._();

  static CustomTransitionPage<T> _slidePage<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Kurva standar iOS/Cupertino yang natural tanpa hentakan di frame awal
        final primaryTween = Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.fastOutSlowIn));

        final secondaryTween = Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.25, 0.0),
        ).chain(CurveTween(curve: Curves.fastOutSlowIn));

        return SlideTransition(
          position: secondaryAnimation.drive(secondaryTween),
          child: SlideTransition(
            position: animation.drive(primaryTween),
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(-4, 0),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }

  static CustomTransitionPage<T> _fadePage<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
          child: child,
        );
      },
    );
  }

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        pageBuilder: (context, state) => _fadePage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/start',
        name: 'starting',
        pageBuilder: (context, state) => _fadePage(
          state: state,
          child: const StartingScreen(),
        ),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        pageBuilder: (context, state) => _fadePage(
          state: state,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/transaction',
        name: 'transactions',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const TransactionScreen(),
        ),
      ),
      GoRoute(
        path: '/transaction/income',
        name: 'transaction_income',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const TransactionScreen(initialType: 'income'),
        ),
      ),
      GoRoute(
        path: '/transaction/outcome',
        name: 'transaction_outcome',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const TransactionScreen(initialType: 'outcome'),
        ),
      ),
      GoRoute(
        path: '/transaction/add',
        name: 'add',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const AddTransactionScreen(),
        ),
      ),
      GoRoute(
        path: '/transaction/:id',
        name: 'edit',
        pageBuilder: (context, state) {
          final int id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return _slidePage(
            state: state,
            child: EditTransactionScreen(transactionId: id),
          );
        },
      ),
      GoRoute(
        path: '/auto_income',
        name: 'auto_income',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const IncomeOutomaticScreen(),
        ),
      ),
      GoRoute(
        path: '/auto_outcome',
        name: 'auto_outcome',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const OutcomeOutomaticScreen(),
        ),
      ),
      GoRoute(
        path: '/budget_limit',
        name: 'budget_limit',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const LimitSpendingScreen(),
        ),
      ),
      GoRoute(
        path: '/notification',
        name: 'notification',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const NotificationScreen(),
        ),
      ),
      GoRoute(
        path: '/calculate',
        name: 'calculate',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const CalculateScreen(),
        ),
      ),
      GoRoute(
        path: '/report',
        name: 'report',
        pageBuilder: (context, state) => _slidePage(
          state: state,
          child: const ReportScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => const ErrorScreen(),
  );
}