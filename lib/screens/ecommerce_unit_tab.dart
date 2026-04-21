import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/unit_model.dart';

class EcommerceUnitTab extends StatefulWidget {
  const EcommerceUnitTab({super.key});
  @override
  State<EcommerceUnitTab> createState() => _EcommerceUnitTabState();
}

class _EcommerceUnitTabState extends State<EcommerceUnitTab> {
  bool _isLoading = true;
  List<UnitModel> _units = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await DataService.getUnits();
      if (mounted) setState(() { _units = data; _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: _units.isEmpty ? const Center(child: Text('Belum ada unit')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: _units.length,
        itemBuilder: (_, i) => Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.straighten, color: Colors.blue[400], size: 18)),
            const SizedBox(width: 12),
            Text(_units[i].name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          ]),
        ),
      ),
    );
  }
}
