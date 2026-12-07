import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _docs = [];
  bool _loaded = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    try {
      _products = (jsonDecode(p.getString('dukkanak_products_v1') ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map)).toList();
      _docs = (jsonDecode(p.getString('dukkanak_documents_v1') ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) { _products = []; _docs = []; }
    if (mounted) setState(() => _loaded = true);
  }

  double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
  String _fmt(double v) => v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todays = _docs.where((d) {
      final date = DateTime.tryParse(d['date']?.toString() ?? '');
      return date != null && date.year == today.year && date.month == today.month && date.day == today.day;
    }).toList();
    final sales = todays.where((d) => d['type'] == 'sale').toList();
    final purchases = todays.where((d) => d['type'] == 'purchase').toList();
    final salesTotal = sales.fold<double>(0, (s, d) => s + _n(d['total']));
    final purchaseTotal = purchases.fold<double>(0, (s, d) => s + _n(d['total']));
    final low = _products.where((p) => _n(p['qty']) <= _n(p['min'])).length;
    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('أهلاً بيك في دكانك 👋', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            const Text('ملخص نشاط المحل اليوم — اسحب لأسفل لتحديث الأرقام'),
            const SizedBox(height: 20),
            LayoutBuilder(builder: (context, c) {
              final columns = c.maxWidth >= 950 ? 4 : c.maxWidth >= 550 ? 2 : 1;
              return GridView.count(
                crossAxisCount: columns, shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12, mainAxisSpacing: 12,
                childAspectRatio: columns == 1 ? 2.8 : 1.55,
                children: [
                  _MetricCard(title: 'مبيعات اليوم', value: _loaded ? '${_fmt(salesTotal)} ج.م' : '…', icon: Icons.trending_up, note: '${sales.length} فاتورة'),
                  _MetricCard(title: 'مشتريات اليوم', value: _loaded ? '${_fmt(purchaseTotal)} ج.م' : '…', icon: Icons.shopping_bag_outlined, note: '${purchases.length} فاتورة استلام'),
                  _MetricCard(title: 'عدد الأصناف', value: _loaded ? '${_products.length}' : '…', icon: Icons.inventory_2_outlined, note: 'مسجلة في المخزون'),
                  _MetricCard(title: 'أصناف منخفضة', value: _loaded ? '$low' : '…', icon: Icons.warning_amber_outlined, note: 'عند حد الطلب أو أقل'),
                ],
              );
            }),
            const SizedBox(height: 22),
            Card(child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('حالة المحل', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _InfoLine(label: 'إجمالي المستندات المحفوظة', value: '${_docs.length}'),
                _InfoLine(label: 'إجمالي الأصناف', value: '${_products.length}'),
                _InfoLine(label: 'قيمة مشتريات اليوم', value: '${_fmt(purchaseTotal)} ج.م'),
                const Divider(),
                const Text('مهم: البيانات محفوظة على الجهاز الحالي. لا توجد مزامنة سحابية أو مشاركة بين الأجهزة حتى الآن.',
                  style: TextStyle(color: Colors.deepOrange, fontSize: 13)),
              ]),
            )),
            if (!_loaded) const Padding(
              padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
          ]),
        )),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [Expanded(child: Text(label)), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))]),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value, required this.icon, required this.note});
  final String title, value, note;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(children: [Icon(icon, color: Theme.of(context).colorScheme.secondary), const SizedBox(width: 8), Expanded(child: Text(title))]),
      Text(value, style: Theme.of(context).textTheme.headlineSmall),
      Text(note, style: Theme.of(context).textTheme.bodySmall),
    ]),
  ));
}
