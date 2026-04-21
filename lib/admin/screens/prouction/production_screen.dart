import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/data_service.dart';
import '../../../models/manufacture.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});
  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  bool _isLoading = true;
  List<Manufacture> _items = [];
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getManufactures();
      if (mounted) setState(() { _items = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(title: const Text('Produksi', style: TextStyle(fontWeight: FontWeight.w800)), backgroundColor: Colors.white, foregroundColor: Colors.blue[800], elevation: 0),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
        onRefresh: _loadData,
        child: _items.isEmpty ? const Center(child: Text('Belum ada data produksi'))
          : ListView.builder(
              padding: const EdgeInsets.all(16), itemCount: _items.length,
              itemBuilder: (_, i) {
                final m = _items[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(m.code, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.indigo[50], borderRadius: BorderRadius.circular(8)),
                        child: Text(m.type, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.indigo[700])),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(m.manufactureDate ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      const Spacer(),
                      if (m.userName != null) ...[
                        Icon(Icons.person_outline, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(m.userName!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      ],
                    ]),
                    if (m.totalPrice != null) ...[
                      const SizedBox(height: 8),
                      Text(_currency.format(m.totalPrice), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.indigo[700])),
                    ],
                  ]),
                );
              },
            ),
      ),
    );
  }
}