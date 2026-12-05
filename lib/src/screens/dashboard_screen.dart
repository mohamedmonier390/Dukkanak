import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 600
                ? 2
                : 1;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('صباح الخير 👋',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text('ملخص نشاط المحل',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: columns == 1 ? 2.8 : 1.65,
                    children: const [
                      _MetricCard(title: 'مبيعات اليوم', value: '—',
                        icon: Icons.trending_up, note: 'سيظهر بعد ربط البيانات'),
                      _MetricCard(title: 'فواتير اليوم', value: '—',
                        icon: Icons.receipt_long_outlined, note: 'لا توجد بيانات بعد'),
                      _MetricCard(title: 'مصروفات اليوم', value: '—',
                        icon: Icons.payments_outlined, note: 'لا توجد بيانات بعد'),
                      _MetricCard(title: 'أصناف منخفضة', value: '—',
                        icon: Icons.warning_amber_outlined, note: 'سيتم احتسابها من المخزون'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ابدأ إعداد محلك',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          const Text(
                            'أضف الأصناف أولًا، ثم سجّل أول فاتورة شراء أو بيع. '
                            'الأرقام المعروضة حاليًا تجريبية/فارغة وليست بيانات فعلية.',
                          ),
                          const SizedBox(height: 16),
                          const LinearProgressIndicator(value: 0),
                          const SizedBox(height: 8),
                          const Text('إعداد الحساب — لم يبدأ بعد'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.note,
  });

  final String title;
  final String value;
  final IconData icon;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.secondary),
                const SizedBox(width: 8),
                Expanded(child: Text(title)),
              ],
            ),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(note, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
