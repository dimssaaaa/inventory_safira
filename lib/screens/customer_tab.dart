import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/customer.dart';

class CustomerTab extends StatefulWidget {
  const CustomerTab({super.key});
  @override
  State<CustomerTab> createState() => _CustomerTabState();
}

class _CustomerTabState extends State<CustomerTab> {
  bool _isLoading = true;
  List<Customer> _customers = [];
  List<Customer> _filtered = [];
  String _search = '';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getCustomers();
      if (mounted) setState(() { _customers = data; _filter(); _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  void _filter() {
    _filtered = _customers.where((c) => _search.isEmpty || c.name.toLowerCase().contains(_search.toLowerCase()) || (c.phone ?? '').contains(_search)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: TextField(
        onChanged: (v) => setState(() { _search = v; _filter(); }),
        decoration: InputDecoration(hintText: 'Cari pelanggan...', prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
          filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
      )),
      Expanded(child: _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
        onRefresh: _load,
        child: _filtered.isEmpty ? const Center(child: Text('Tidak ada pelanggan')) : ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80), itemCount: _filtered.length,
          itemBuilder: (_, i) {
            final c = _filtered[i];
            return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                CircleAvatar(backgroundColor: Colors.teal[50], child: Text(c.name[0].toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal[700]))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  if (c.phone != null) Text(c.phone!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(6)),
                  child: Text(c.type, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.teal[700]))),
              ]),
            );
          },
        ),
      )),
    ]);
  }
}
