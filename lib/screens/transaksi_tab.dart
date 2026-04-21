import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../models/order.dart';

class TransaksiTab extends StatefulWidget {
  const TransaksiTab({super.key});
  @override
  State<TransaksiTab> createState() => _TransaksiTabState();
}

class _TransaksiTabState extends State<TransaksiTab> {
  bool _isLoading = true;
  List<Order> _orders = [];
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getOrders();
      if (mounted) setState(() { _orders = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: _orders.isEmpty ? const Center(child: Text('Belum ada transaksi')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: _orders.length,
        itemBuilder: (_, i) {
          final o = _orders[i];
          Color sc = o.paymentStatus == 'paid' ? Colors.green : (o.paymentStatus == 'partial' ? Colors.orange : Colors.red);
          return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: sc.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(o.paymentStatus, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: sc))),
              ]),
              const SizedBox(height: 4),
              Text(o.customerName ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_currency.format(o.totalPrice), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.blue[700])),
                Text(o.orderDate, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              ]),
            ]),
          );
        },
      ),
    );
  }
}
