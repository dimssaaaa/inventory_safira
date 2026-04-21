import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../models/product.dart';

class EcommerceProdukTab extends StatefulWidget {
  const EcommerceProdukTab({super.key});
  @override
  State<EcommerceProdukTab> createState() => _EcommerceProdukTabState();
}

class _EcommerceProdukTabState extends State<EcommerceProdukTab> {
  bool _isLoading = true;
  List<Product> _products = [];
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getProducts();
      if (mounted) setState(() { _products = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: _products.isEmpty ? const Center(child: Text('Belum ada produk')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: _products.length,
        itemBuilder: (_, i) {
          final p = _products[i];
          return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.inventory_2_outlined, color: Colors.blue[400], size: 20)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(_currency.format(p.unitPrice > 0 ? p.unitPrice : p.basePrice), style: TextStyle(fontSize: 12, color: Colors.blue[700])),
              ])),
              Text('${p.stock}', style: TextStyle(fontWeight: FontWeight.w800, color: p.stock > 10 ? Colors.green : Colors.red)),
            ]),
          );
        },
      ),
    );
  }
}
