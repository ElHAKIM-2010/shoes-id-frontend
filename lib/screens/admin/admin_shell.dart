import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import 'admin_dashboard_screen.dart';
import 'admin_home_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_payments_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  void _select(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            AdminDashboardScreen(
              onOpenShoes: () => _select(1),
              onOpenOrders: () => _select(2),
              onOpenPayments: () => _select(3),
            ),
            const AdminHomeScreen(),
            const AdminOrdersScreen(),
            const AdminPaymentsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        decoration: cardDecoration(
          color: AppColors.paper,
          radius: 28,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            backgroundColor: Colors.transparent,
            elevation: 0,
            height: 70,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            indicatorColor: Colors.transparent,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard_rounded),
                label: 'Ringkasan',
              ),
              NavigationDestination(
                icon: const Icon(Icons.directions_run_outlined),
                selectedIcon: const Icon(Icons.directions_run_rounded),
                label: 'Sepatu',
              ),
              NavigationDestination(
                icon: const Icon(Icons.receipt_long_outlined),
                selectedIcon: const Icon(Icons.receipt_long_rounded),
                label: 'Pesanan',
              ),
              NavigationDestination(
                icon: const Icon(Icons.fact_check_outlined),
                selectedIcon: const Icon(Icons.fact_check_rounded),
                label: 'Pembayaran',
              ),
            ],
          ),
        ),
      ),
    );
  }
}