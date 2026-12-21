import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../widgets.dart';

/// زیادکردنی مێز و چاپکردنی QR ـی هەر مێزێک.
class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  late Future<List> _tables = Api.instance.tables();

  void _reload() => setState(() {
        _tables = Api.instance.tables();
      });

  Future<void> _addTable() async {
    final controller = TextEditingController();
    final number = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EB),
        title: Text('add_table'.tr()),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: 'table_number'.tr()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('cancel'.tr())),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: Text('add'.tr())),
        ],
      ),
    );
    if (number == null || number.isEmpty || !mounted) return;
    if (await runAction(context, () => Api.instance.addTable(number)) && mounted) _reload();
  }

  Future<void> _printQr(String path) => runAction(context, () async {
        final opened = await launchUrl(Api.instance.printUri(path), mode: LaunchMode.externalApplication);
        if (!opened) throw Exception('Could not open the browser');
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('tables'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF6D4C41),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.brown[600],
        foregroundColor: Colors.white,
        onPressed: _addTable,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List>(
        future: _tables,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.brown));
          }
          if (snapshot.hasError) return ServerErrorView(onRetry: _reload);
          final tables = snapshot.data!;
          if (tables.isEmpty) return Center(child: Text('no_data'.tr()));
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            itemCount: tables.length,
            itemBuilder: (context, index) => Card(
              child: ListTile(
                leading: const Icon(Icons.table_restaurant, color: Color(0xFF6D4C41)),
                title: Text('${'table_number'.tr()} ${tables[index]['table_number']}'),
                trailing: TextButton.icon(
                  onPressed: () => _printQr(tables[index]['print_path']),
                  icon: const Icon(Icons.qr_code_2),
                  label: Text('print_qr'.tr()),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
