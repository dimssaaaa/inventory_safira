import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../models/manufacture.dart';

class ProduksiTab extends StatefulWidget {
  const ProduksiTab({super.key});
  @override
  State<ProduksiTab> createState() => _ProduksiTabState();
}

class _ProduksiTabState extends State<ProduksiTab> {
  bool _isLoading = true;
  List<Manufacture> _items = [];
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getManufactures();
      if (mounted) setState(() { _items = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: _items.isEmpty ? const Center(child: Text('Belum ada data produksi')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: _items.length,
        itemBuilder: (_, i) {
          final m = _items[i];
          return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(m.code, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.indigo[50], borderRadius: BorderRadius.circular(6)),
                  child: Text(m.type, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.indigo[700]))),
              ]),
              const SizedBox(height: 6),
              Text(m.manufactureDate ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              if (m.totalPrice != null) ...[
                const SizedBox(height: 4),
                Text(_currency.format(m.totalPrice), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.indigo[700])),
              ],
            ]),
          );
        },
      ),
    );
  }
}
