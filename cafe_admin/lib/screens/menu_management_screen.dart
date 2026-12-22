import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../design.dart';
import '../theme.dart';
import '../widgets.dart';

/// هەمان لیستی Product::CATEGORIES لە باک ئیند.
const categories = ['hot', 'cold', 'dessert', 'food', 'other'];

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  List _products = [];
  bool _loading = true;
  bool _failed = false;
  String _category = '';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await Api.instance.products();
      if (!mounted) return;
      setState(() {
        _products = result;
        _failed = false;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Products failed: $e');
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  void _reload() {
    setState(() => _loading = true);
    _load();
  }

  Future<void> _run(Future<void> Function() action, String message) async {
    if (!await runAction(context, action) || !mounted) return;
    showMessage(context, message.tr());
    await _load();
  }

  Future<void> _edit([Map? product]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cream,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(34))),
      builder: (_) => _ProductSheet(product: product),
    );
    if (saved == true && mounted) {
      showMessage(context, (product == null ? 'product_added' : 'product_saved').tr());
      await _load();
    }
  }

  Future<void> _delete(Map product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_product_title'.tr()),
        content: Text('${'delete_confirm_q'.tr()}\n"${product['name']}"'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('no'.tr())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text('yes_delete'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _run(() => Api.instance.deleteProduct(product['id']), 'product_deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final used = {for (final p in _products) p['category']};
    final visible = _products
        .where((p) =>
            (_category.isEmpty || p['category'] == _category) &&
            '${p['name']}'.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Column(
      children: [
        PageHeader(
          title: 'nav_menu'.tr(),
          subtitle: Text('product_count'.tr(args: ['${_products.length}'])),
          actions: [
            HeaderButton(icon: Icons.refresh_rounded, tooltip: 'refresh'.tr(), onPressed: _reload),
            HeaderButton(icon: Icons.add_rounded, tooltip: 'add_drink'.tr(), onPressed: _edit, highlighted: true),
          ],
          child: TextField(
            onChanged: (value) => setState(() => _search = value.trim()),
            decoration: InputDecoration(
              hintText: 'search'.tr(),
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(99), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(99), borderSide: BorderSide.none),
            ),
          ),
        ),
        if (used.length > 1)
          CenteredContentRow(
            child: PillTabs<String>(
              items: {
                '': 'cat_all'.tr(),
                for (final c in categories)
                  if (used.contains(c)) c: 'cat_$c'.tr(),
              },
              selected: _category,
              onSelected: (value) => setState(() => _category = value),
            ),
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _failed
                  ? ServerErrorView(onRetry: _reload)
                  : visible.isEmpty
                      ? EmptyView(icon: Icons.local_cafe_rounded, text: 'no_products_found'.tr())
                      : CenteredContent(
                          child: GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 240,
                              mainAxisExtent: 272,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemCount: visible.length,
                            itemBuilder: (_, i) =>
                                Appear(key: ValueKey(visible[i]['id']), child: _buildProduct(visible[i])),
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _buildProduct(Map product) {
    final name = product['name']?.toString() ?? 'unnamed'.tr();
    final available = product['is_available'] == true;

    return SoftCard(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Opacity(opacity: available ? 1 : 0.35, child: ProductPhoto(url: product['image_url'], radius: 20)),
                if (!available)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(99)),
                      child: Text(
                        'hidden'.tr(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded, color: AppColors.green),
                    onSelected: (action) => action == 'edit' ? _edit(product) : _delete(product),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text('edit'.tr())),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('delete_btn'.tr(), style: const TextStyle(color: AppColors.danger)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      '${money(double.parse(product['price'].toString()))} ${'currency'.tr()}',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.greenLight),
                    ),
                  ),
                ),
                // کوژاندنەوە: بەرهەمەکە لە مینیوی کڕیار دەشاردرێتەوە
                Semantics(
                  label: '${'available'.tr()}: $name',
                  child: Switch(
                    value: available,
                    onChanged: (value) => _run(
                      () => Api.instance.setAvailable(product['id'], value),
                      value ? 'product_shown' : 'product_hidden',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// زیادکردن و دەستکاریکردنی بەرهەم.
class _ProductSheet extends StatefulWidget {
  final Map? product;
  const _ProductSheet({this.product});

  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<_ProductSheet> {
  late final _name = TextEditingController(text: widget.product?['name']?.toString());
  late final _price = TextEditingController(
    text: widget.product == null ? '' : '${double.parse(widget.product!['price'].toString()).round()}',
  );
  late String _category = categories.contains(widget.product?['category']) ? widget.product!['category'] : 'hot';
  Uint8List? _image;
  String? _imageName;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    // وێنەکە بچووک دەکرێتەوە با مینیوەکە لای کڕیار خێرا بکرێتەوە
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 80);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _image = bytes;
      _imageName = file.name;
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final price = parsePrice(_price.text);
    if (name.isEmpty || price == null) {
      setState(() => _error = 'invalid_data'.tr());
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = widget.product?['id'];
      if (id == null) {
        await Api.instance.addProduct(name, price, _category, image: _image, imageName: _imageName);
      } else {
        await Api.instance.updateProduct(id, name, price, _category);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = (e is ApiException && e.statusCode == 422 ? 'invalid_data' : 'server_error').tr();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.product == null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            (isNew ? 'add_drink' : 'edit').tr(),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.green),
          ),
          const SizedBox(height: 14),
          if (isNew)
            InkWell(
              onTap: _busy ? null : _pickImage,
              borderRadius: BorderRadius.circular(24),
              child: Ink(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(24)),
                child: _image == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_a_photo_outlined, size: 38, color: AppColors.green),
                          const SizedBox(height: 6),
                          Text('choose_photo'.tr(), style: const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      )
                    : Padding(padding: const EdgeInsets.all(10), child: Image.memory(_image!, fit: BoxFit.contain)),
              ),
            )
          else
            Center(child: ProductPhoto(url: widget.product!['image_url'], size: 130, radius: 28)),
          const SizedBox(height: 16),
          TextField(controller: _name, decoration: InputDecoration(labelText: 'drink_name'.tr())),
          const SizedBox(height: 12),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'price'.tr(), suffixText: 'currency'.tr()),
          ),
          const SizedBox(height: 16),
          Text('category'.tr(), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          PillTabs<String>(
            wrap: true,
            items: {for (final c in categories) c: 'cat_$c'.tr()},
            selected: _category,
            onSelected: (value) => setState(() => _category = value),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(onPressed: _busy ? null : _save, child: Text((isNew ? 'add' : 'save').tr())),
          ),
        ],
      ),
    );
  }
}
