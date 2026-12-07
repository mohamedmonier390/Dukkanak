import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key, required this.isSale});
  final bool isSale;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  static const _productsKey = 'dukkanak_products_v1';
  static const _docsKey = 'dukkanak_documents_v1';
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _docs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      _products = (jsonDecode(prefs.getString(_productsKey) ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map)).toList();
      _docs = (jsonDecode(prefs.getString(_docsKey) ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      _products = [];
      _docs = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_productsKey, jsonEncode(_products));
    await prefs.setString(_docsKey, jsonEncode(_docs));
  }

  double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
  String _money(dynamic v) => _num(v).toStringAsFixed(2);

  Future<void> _create() async {
    if (_products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف الأصناف أولاً قبل تسجيل الفاتورة')),
      );
      return;
    }
    final party = TextEditingController();
    final notes = TextEditingController();
    final qty = TextEditingController(text: '1');
    final price = TextEditingController();
    int selected = 0;
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) {
        final p = _products[selected];
        price.text = price.text.isEmpty
            ? _num(p[widget.isSale ? 'sell' : 'buy']).toString()
            : price.text;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(widget.isSale ? 'فاتورة بيع جديدة' : 'فاتورة شراء / استلام'),
            content: SizedBox(
              width: 460,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextFormField(
                      controller: party,
                      decoration: InputDecoration(
                        labelText: widget.isSale ? 'اسم العميل (اختياري)' : 'اسم المورد',
                      ),
                      validator: (v) => !widget.isSale && (v == null || v.trim().isEmpty)
                          ? 'اكتب اسم المورد' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      value: selected,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'الصنف'),
                      items: List.generate(_products.length, (i) =>
                        DropdownMenuItem(value: i, child: Text(_products[i]['name'].toString()))),
                      onChanged: (v) => refresh(() {
                        selected = v ?? 0;
                        price.text = _num(_products[selected][widget.isSale ? 'sell' : 'buy']).toString();
                      }),
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: TextFormField(
                        controller: qty, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'الكمية'),
                        validator: (v) => _num(v) <= 0 ? 'كمية غير صحيحة' : null,
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: TextFormField(
                        controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'سعر الوحدة'),
                        validator: (v) => _num(v) < 0 ? 'سعر غير صحيح' : null,
                      )),
                    ]),
                    const SizedBox(height: 10),
                    TextField(controller: notes, decoration: const InputDecoration(labelText: 'ملاحظات')),
                  ]),
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              FilledButton(onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(ctx, {
                  'party': party.text.trim(), 'productIndex': selected,
                  'qty': _num(qty.text), 'price': _num(price.text),
                  'notes': notes.text.trim(),
                });
              }, child: const Text('ترحيل وحفظ')),
            ],
          ),
        );
      }),
    );
    party.dispose(); notes.dispose(); qty.dispose(); price.dispose();
    if (result == null || !mounted) return;
    final index = result['productIndex'] as int;
    final product = _products[index];
    final amount = (result['qty'] as double) * (result['price'] as double);
    final oldQty = _num(product['qty']);
    final newQty = widget.isSale ? oldQty - (result['qty'] as double) : oldQty + (result['qty'] as double);
    if (widget.isSale && newQty < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('الرصيد غير كافٍ. المتاح: ${_money(oldQty)}')),
      );
      return;
    }
    product['qty'] = newQty;
    final now = DateTime.now();
    _docs.insert(0, {
      'id': 'DOC-${now.microsecondsSinceEpoch}',
      'type': widget.isSale ? 'sale' : 'purchase',
      'party': result['party'], 'product': product['name'],
      'qty': result['qty'], 'price': result['price'], 'total': amount,
      'notes': result['notes'], 'date': now.toIso8601String(),
    });
    await _save();
    if (mounted) setState(() {});
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الفاتورة وتحديث المخزون')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final docs = _docs.where((d) => d['type'] == (widget.isSale ? 'sale' : 'purchase')).toList();
    final total = docs.fold<double>(0, (s, d) => s + _num(d['total']));
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(widget.isSale ? 'المبيعات وفواتير البيع' : 'المشتريات واستلام الموردين',
              style: Theme.of(context).textTheme.headlineSmall)),
            FilledButton.icon(onPressed: _create, icon: const Icon(Icons.add),
              label: Text(widget.isSale ? 'بيع جديد' : 'استلام جديد')),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            Chip(label: Text('عدد الفواتير: ${docs.length}')),
            Chip(label: Text('الإجمالي: ${_money(total)} ج.م')),
          ]),
          const SizedBox(height: 8),
          Expanded(child: _loading ? const Center(child: CircularProgressIndicator())
            : docs.isEmpty ? Center(child: Text(widget.isSale
              ? 'لا توجد فواتير بيع. اضغط بيع جديد للبدء.'
              : 'لا توجد فواتير شراء. سجّل أول استلام من مورد.'))
            : ListView.separated(
              itemCount: docs.length, separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (ctx, i) {
                final d = docs[i];
                final date = DateTime.tryParse(d['date'].toString());
                return Card(child: ListTile(
                  leading: CircleAvatar(child: Icon(widget.isSale ? Icons.point_of_sale : Icons.inventory)),
                  title: Text('${d['product']}  •  ${d['qty']} × ${_money(d['price'])}'),
                  subtitle: Text('${widget.isSale ? 'العميل' : 'المورد'}: ${(d['party'] as String).isEmpty ? '—' : d['party']}\n${date == null ? '' : date.toLocal().toString().substring(0, 16)}'),
                  isThreeLine: true,
                  trailing: Text('${_money(d['total'])} ج.م', style: const TextStyle(fontWeight: FontWeight.bold)),
                ));
              },
            )),
          const Text('المستندات والمخزون محفوظة محليًا على هذا الجهاز فقط حتى إعداد المزامنة السحابية.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      )),
    );
  }
}
