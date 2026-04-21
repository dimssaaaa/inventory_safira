import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/supplier.dart';

class SupplierTab extends StatefulWidget {
  const SupplierTab({super.key});
  @override
  State<SupplierTab> createState() => _SupplierTabState();
}

class _SupplierTabState extends State<SupplierTab> {
  bool _isLoading = true;
  List<Supplier> _suppliers = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getSuppliers();
      if (mounted) setState(() { _suppliers = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: _suppliers.isEmpty ? const Center(child: Text('Belum ada supplier')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: _suppliers.length,
        itemBuilder: (_, i) {
          final s = _suppliers[i];
          return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              CircleAvatar(backgroundColor: Colors.blue[50], child: Icon(Icons.local_shipping, color: Colors.blue[400], size: 18)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                if (s.phone != null) Text(s.phone!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                if (s.address != null) Text(s.address!, style: TextStyle(fontSize: 11, color: Colors.grey[400]), maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
            ]),
          );
        },
      ),
    );
  }
}
