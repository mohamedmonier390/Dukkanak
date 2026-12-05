import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'placeholder_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selected = 0;

  static const _items = [
    _NavItem('الرئيسية', Icons.space_dashboard_outlined),
    _NavItem('الأصناف', Icons.inventory_2_outlined),
    _NavItem('المبيعات', Icons.point_of_sale_outlined),
    _NavItem('المشتريات', Icons.shopping_bag_outlined),
    _NavItem('الإعدادات', Icons.settings_outlined),
  ];

  Widget _page() {
    switch (_selected) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const PlaceholderScreen(
          title: 'الأصناف والمخزون',
          subtitle: 'إدارة الأصناف والباركود والأسعار وحد إعادة الطلب.',
          icon: Icons.inventory_2_outlined,
        );
      case 2:
        return const PlaceholderScreen(
          title: 'المبيعات',
          subtitle: 'شاشة البيع والفواتير والمرتجعات.',
          icon: Icons.point_of_sale_outlined,
        );
      case 3:
        return const PlaceholderScreen(
          title: 'المشتريات',
          subtitle: 'فواتير الموردين والاستلام والمدفوعات.',
          icon: Icons.shopping_bag_outlined,
        );
      default:
        return const PlaceholderScreen(
          title: 'الإعدادات',
          subtitle: 'بيانات المحل والمستخدمون والمزامنة والاشتراك.',
          icon: Icons.settings_outlined,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      appBar: AppBar(
        title: const Text('دكانك'),
        actions: [
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _selected,
              onDestinationSelected: (value) =>
                  setState(() => _selected = value),
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              destinations: _items
                  .map((item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        label: Text(item.label),
                      ))
                  .toList(),
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _page(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selected,
              onDestinationSelected: (value) =>
                  setState(() => _selected = value),
              destinations: _items
                  .map((item) => NavigationDestination(
                        icon: Icon(item.icon),
                        label: item.label,
                      ))
                  .toList(),
            ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}
