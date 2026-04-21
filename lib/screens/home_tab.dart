import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../models/product.dart';
import '../models/order.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _isLoading = true;
  int _totalProducts = 0;
  int _totalCustomers = 0;
  int _totalOrders = 0;
  double _revenue = 0;
  List<Order> _recentOrders = [];
  List<Product> _lowStock = [];
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        DataService.getProducts(),
        DataService.getCustomers(),
        DataService.getOrders(),
      ]);
      final products = results[0] as List<Product>;
      final orders = results[2] as List<Order>;
      if (mounted) setState(() {
        _totalProducts = products.length;
        _totalCustomers = (results[1] as List).length;
        _totalOrders = orders.length;
        _revenue = orders.where((o) => o.paymentStatus == 'paid').fold(0.0, (s, o) => s + o.totalPrice);
        _recentOrders = orders.take(5).toList();
        _lowStock = products.where((p) => p.stock <= 10 && p.status == 'active').take(5).toList();
        _isLoading = false;
      });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('Halo, ${auth.currentUser?.name ?? 'Kasir'} 👋', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()), style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            const SizedBox(height: 20),
            // Revenue
            Container(padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.teal[700]!, Colors.teal[500]!]), borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Pendapatan (Lunas)', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 6),
                Text(_currency.format(_revenue), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(height: 16),
            // Stats
            Row(children: [
              _stat('Produk', '$_totalProducts', Icons.inventory_2_outlined, Colors.indigo),
              const SizedBox(width: 10),
              _stat('Pelanggan', '$_totalCustomers', Icons.people_outline, Colors.teal),
              const SizedBox(width: 10),
              _stat('Order', '$_totalOrders', Icons.receipt_outlined, Colors.orange),
            ]),
            const SizedBox(height: 24),
            if (_lowStock.isNotEmpty) ...[
              const Text('⚠️ Stok Rendah', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ..._lowStock.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.orange[200]!)),
                child: Row(children: [
                  Icon(Icons.warning_amber, color: Colors.orange[700], size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                  Text('${p.stock}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[800])),
                ]),
              )),
              const SizedBox(height: 20),
            ],
            const Text('Transaksi Terbaru', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ..._recentOrders.map((o) => Container(
              margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.orderNumber, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  Text(o.customerName ?? '-', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                ])),
                Text(_currency.format(o.totalPrice), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
            )),
            const SizedBox(height: 80),
          ]));
  }

  Widget _stat(String title, String value, IconData icon, Color color) => Expanded(
    child: Container(padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        Text(title, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
      ]),
    ),
  );
}
