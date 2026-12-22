import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../design.dart';
import '../theme.dart';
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
    return Column(
      children: [
        PageHeader(
          title: 'nav_tables'.tr(),
          subtitle: Text('tables_subtitle'.tr()),
          actions: [
            HeaderButton(icon: Icons.add_rounded, tooltip: 'add_table'.tr(), onPressed: _addTable, highlighted: true),
          ],
        ),
        Expanded(
          child: FutureBuilder<List>(
            future: _tables,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) return ServerErrorView(onRetry: _reload);
              final tables = snapshot.data!;
              if (tables.isEmpty) return EmptyView(icon: Icons.table_restaurant_rounded, text: 'no_data'.tr());
              return CenteredContent(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisExtent: 216,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: tables.length,
                  itemBuilder: (context, index) => Appear(child: _buildTable(tables[index])),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTable(Map table) => SoftCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: 96,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.sand,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(50), bottom: Radius.circular(18)),
                ),
                child: FittedBox(
                  child: Text(
                    '${table['table_number']}',
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: AppColors.green),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${'table'.tr()} ${table['table_number']}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10)),
                onPressed: () => _printQr(table['print_path']),
                icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text('print_qr'.tr())),
              ),
            ),
          ],
        ),
      );
}
