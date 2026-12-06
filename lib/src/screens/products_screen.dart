import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const _key = 'dukkanak_products_v1';
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        _items = (jsonDecode(raw) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } catch (_) {
        _items = [];
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_items));
  }

  Future<void> _edit({int? index}) async {
    final old = index == null ? <String, dynamic>{} : _items[index];
    final name = TextEditingController(text: old['name']?.toString() ?? '');
    final barcode = TextEditingController(text: old['barcode']?.toString() ?? '');
    final unit = TextEditingController(text: old['unit']?.toString() ?? 'قطعة');
    final buy = TextEditingController(text: old['buy']?.toString() ?? '');
    final sell = TextEditingController(text: old['sell']?.toString() ?? '');
    final qty = TextEditingController(text: old['qty']?.toString() ?? '0');
    final min = TextEditingController(text: old['min']?.toString() ?? '0');
    final key = GlobalKey<FormState>();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(index == null ? 'إضافة صنف' : 'تعديل صنف'),
          content: SizedBox(
            width: 430,
            child: Form(
              key: key,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextFormField(controller: name, decoration: const InputDecoration(labelText: 'اسم الصنف'), validator: (v) => v == null || v.trim().isEmpty ? 'اكتب اسم الصنف' : null),
                  const SizedBox(height: 8),
                  TextFormField(controller: barcode, decoration: const InputDecoration(labelText: 'الباركود / الكود')),
                  const SizedBox(height: 8),
                  TextFormField(controller: unit, decoration: const InputDecoration(labelText: 'الوحدة')),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextFormField(controller: buy, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'سعر الشراء'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: sell, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'سعر البيع'))),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextFormField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الرصيد الحالي'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: min, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'حد الطلب'))),
                  ]),
                ]),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (!key.currentState!.validate()) return;
                double n(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;
                Navigator.pop(ctx, <String, dynamic>{
                  'name': name.text.trim(), 'barcode': barcode.text.trim(),
                  'unit': unit.text.trim().isEmpty ? 'قطعة' : unit.text.trim(),
                  'buy': n(buy), 'sell': n(sell), 'qty': n(qty), 'min': n(min),
                });
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    for (final c in [name, barcode, unit, buy, sell, qty, min]) {
      c.dispose();
    }
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _items.add(result);
      } else {
        _items[index] = result;
      }
    });
    await _save();
  }

  Future<void> _delete(int index) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الصنف؟'),
        content: Text('هل تريد حذف ' + _items[index]['name'].toString() + '؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
        ],
      ),
    );
    if (yes != true) return;
    setState(() => _items.removeAt(index));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final shown = <MapEntry<int, Map<String, dynamic>>>[];
    for (var i = 0; i < _items.length; i++) {
      final p = _items[i];
      if (p['name'].toString().toLowerCase().contains(q) ||
          p['barcode'].toString().toLowerCase().contains(q)) {
        shown.add(MapEntry(i, p));
      }
    }
    final low = _items.where((p) => (p['qty'] as num) <= (p['min'] as num)).length;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text('الأصناف والمخزون', style: Theme.of(context).textTheme.headlineSmall)),
              FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('إضافة صنف')),
            ]),
            const SizedBox(height: 12),
            TextField(controller: _search, onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث بالاسم أو الباركود')),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              Chip(label: Text('عدد الأصناف: ' + _items.length.toString())),
              Chip(label: Text('أصناف عند حد الطلب: ' + low.toString())),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : shown.isEmpty
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.inventory_2_outlined, size: 52),
                          const SizedBox(height: 12),
                          Text(_items.isEmpty ? 'ابدأ بإضافة أول صنف للمحل' : 'لا توجد نتائج مطابقة'),
                          if (_items.isEmpty) ...[
                            const SizedBox(height: 12),
                            FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('إضافة أول صنف')),
                          ],
                        ]))
                      : ListView.separated(
                          itemCount: shown.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (ctx, i) {
                            final entry = shown[i];
                            final p = entry.value;
                            final isLow = (p['qty'] as num) <= (p['min'] as num);
                            return Card(child: ListTile(
                              leading: CircleAvatar(child: const Icon(Icons.inventory_2_outlined)),
                              title: Text(p['name'].toString()),
                              subtitle: Text(
                                'كود: ' + (p['barcode'].toString().isEmpty ? '—' : p['barcode'].toString()) +
                                '  |  رصيد: ' + p['qty'].toString() + ' ' + p['unit'].toString() +
                                '  |  شراء: ' + p['buy'].toString() + '  |  بيع: ' + p['sell'].toString(),
                              ),
                              trailing: Wrap(spacing: 0, children: [
                                if (isLow) const Icon(Icons.warning_amber, color: Colors.orange),
                                IconButton(tooltip: 'تعديل', onPressed: () => _edit(index: entry.key), icon: const Icon(Icons.edit_outlined)),
                                IconButton(tooltip: 'حذف', onPressed: () => _delete(entry.key), icon: const Icon(Icons.delete_outline)),
                              ]),
                            ));
                          },
                        ),
            ),
            const Text('الحفظ محلي على نفس الجهاز أو المتصفح. المزامنة بين الأجهزة لم تُفعّل بعد.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
          ]),
        ),
      ),
    );
  }
}
