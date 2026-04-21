import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../models/incoming_product.dart';

class PurchaseTab extends StatefulWidget {
  const PurchaseTab({super.key});
  @override
  State<PurchaseTab> createState() => _PurchaseTabState();
}

class _PurchaseTabState extends State<PurchaseTab> {
  bool _isLoading = true;
  List<IncomingProduct> _items = [];
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getIncomingProducts();
      if (mounted) setState(() { _items = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: _items.isEmpty ? const Center(child: Text('Belum ada data pembelian')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: _items.length,
        itemBuilder: (_, i) {
          final item = _items[i];
          Color pc = item.paymentStatus == 'paid' ? Colors.green : (item.paymentStatus == 'partial' ? Colors.orange : Colors.red);
          return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(item.orderNumber, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: pc.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(item.paymentStatus, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: pc))),
              ]),
              const SizedBox(height: 6),
              Text(item.supplierName ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              const SizedBox(height: 4),
              Text(_currency.format(item.totalPrice), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.blue[700])),
            ]),
          );
        },
      ),
    );
  }
}
