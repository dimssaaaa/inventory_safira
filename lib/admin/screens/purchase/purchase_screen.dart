import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/data_service.dart';
import '../../../models/incoming_product.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});
  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  bool _isLoading = true;
  List<IncomingProduct> _items = [];
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getIncomingProducts();
      if (mounted) setState(() { _items = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(title: const Text('Pembelian', style: TextStyle(fontWeight: FontWeight.w800)), backgroundColor: Colors.white, foregroundColor: Colors.blue[800], elevation: 0),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
        onRefresh: _loadData,
        child: _items.isEmpty ? const Center(child: Text('Tidak ada data pembelian'))
          : ListView.builder(
              padding: const EdgeInsets.all(16), itemCount: _items.length,
              itemBuilder: (_, i) {
                final item = _items[i];
                Color payColor = item.paymentStatus == 'paid' ? Colors.green : (item.paymentStatus == 'partial' ? Colors.orange : Colors.red);
                String payLabel = item.paymentStatus == 'paid' ? 'Lunas' : (item.paymentStatus == 'partial' ? 'Sebagian' : 'Belum');
                return Container(
                  margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text(item.orderNumber, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: payColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(payLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: payColor)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.local_shipping_outlined, size: 14, color: Colors.grey[500]),
                      const SizedBox(width: 6),
                      Text(item.supplierName ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      const Spacer(),
                      Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(item.incomingDate, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    ]),
                    const SizedBox(height: 8),
                    Text(_currency.format(item.totalPrice), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.blue[700])),
                  ]),
                );
              },
            ),
      ),
    );
  }
}