import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/data_service.dart';
import '../../../models/product.dart';
import '../../../models/order.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  int _totalProducts = 0;
  int _totalCustomers = 0;
  int _totalSuppliers = 0;
  int _totalOrders = 0;
  double _totalRevenue = 0;
  List<Order> _recentOrders = [];
  List<Product> _lowStockProducts = [];

  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        DataService.getProducts(),
        DataService.getCustomers(),
        DataService.getSuppliers(),
        DataService.getOrders(),
      ]);

      final products = results[0] as List<Product>;
      final customers = results[1] as List;
      final suppliers = results[2] as List;
      final orders = results[3] as List<Order>;

      if (mounted) {
        setState(() {
          _totalProducts = products.length;
          _totalCustomers = customers.length;
          _totalSuppliers = suppliers.length;
          _totalOrders = orders.length;
          _totalRevenue = orders.where((o) => o.paymentStatus == 'paid').fold(0.0, (sum, o) => sum + o.totalPrice);
          _recentOrders = orders.take(5).toList();
          _lowStockProducts = products.where((p) => p.stock <= 10 && p.status == 'active').toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Halo, ${auth.currentUser?.name ?? 'Admin'} 👋',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                            ),
                            const SizedBox(height: 4),
                            Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now()),
                              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.blue[100],
                          child: Icon(Icons.person, color: Colors.blue[700]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Revenue Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.blue[700]!, Colors.blue[500]!]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Pendapatan (Lunas)', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 8),
                          Text(_currencyFormat.format(_totalRevenue),
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text('$_totalOrders total transaksi', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Stats Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _buildStatCard('Produk', '$_totalProducts', Icons.inventory_2_outlined, Colors.indigo),
                        _buildStatCard('Pelanggan', '$_totalCustomers', Icons.people_outline, Colors.teal),
                        _buildStatCard('Supplier', '$_totalSuppliers', Icons.local_shipping_outlined, Colors.orange),
                        _buildStatCard('Transaksi', '$_totalOrders', Icons.receipt_long_outlined, Colors.purple),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Low Stock Alert
                    if (_lowStockProducts.isNotEmpty) ...[
                      _sectionTitle('⚠️ Stok Rendah'),
                      const SizedBox(height: 12),
                      ..._lowStockProducts.take(5).map((p) => _buildLowStockItem(p)),
                      const SizedBox(height: 24),
                    ],

                    // Recent Orders
                    _sectionTitle('Transaksi Terbaru'),
                    const SizedBox(height: 12),
                    if (_recentOrders.isEmpty)
                      const Center(child: Text('Belum ada transaksi', style: TextStyle(color: Colors.grey)))
                    else
                      ..._recentOrders.map((o) => _buildOrderItem(o)),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)));

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          Text(title, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildLowStockItem(Product p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.orange[700], size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          Text('Stok: ${p.stock}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange[800])),
        ],
      ),
    );
  }

  Widget _buildOrderItem(Order o) {
    Color statusColor = o.paymentStatus == 'paid' ? Colors.green : (o.paymentStatus == 'partial' ? Colors.orange : Colors.red);
    String statusLabel = o.paymentStatus == 'paid' ? 'Lunas' : (o.paymentStatus == 'partial' ? 'Sebagian' : 'Belum Bayar');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(o.orderNumber, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(o.customerName ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_currencyFormat.format(o.totalPrice), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(statusLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
