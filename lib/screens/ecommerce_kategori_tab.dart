import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/category.dart';

class EcommerceKategoriTab extends StatefulWidget {
  const EcommerceKategoriTab({super.key});
  @override
  State<EcommerceKategoriTab> createState() => _EcommerceKategoriTabState();
}

class _EcommerceKategoriTabState extends State<EcommerceKategoriTab> {
  bool _isLoading = true;
  List<Category> _categories = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getCategories();
      if (mounted) setState(() { _categories = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: _categories.isEmpty ? const Center(child: Text('Belum ada kategori')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: _categories.length,
        itemBuilder: (_, i) => Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.purple[50], borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.category, color: Colors.purple[400], size: 18)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_categories[i].name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              if (_categories[i].description != null) Text(_categories[i].description!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ])),
          ]),
        ),
      ),
    );
  }
}
