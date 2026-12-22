import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  List products = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      final result = await Api.instance.products();
      if (!mounted) return;
      setState(() {
        products = result;
        hasError = false;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Products failed: $e');
      if (!mounted) return;
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  void _reload() {
    setState(() => isLoading = true);
    fetchProducts();
  }

  Future<void> _run(Future<void> Function() action, String message) async {
    if (!await runAction(context, action) || !mounted) return;
    showMessage(context, message.tr());
    await fetchProducts();
  }

  Future<void> updateProductPrice(int productId, String text) async {
    final price = parsePrice(text);
    if (price == null) return showMessage(context, 'invalid_data'.tr(), color: AppColors.danger);
    await _run(() => Api.instance.updatePrice(productId, price), 'price_updated');
  }

  Future<void> deleteProduct(int productId) =>
      _run(() => Api.instance.deleteProduct(productId), 'product_deleted');

  Future<void> _addProduct() async {
    final added = await showDialog<bool>(context: context, builder: (_) => const _AddProductDialog());
    if (added == true && mounted) {
      showMessage(context, 'product_added'.tr());
      await fetchProducts();
    }
  }

  void showEditPriceDialog(BuildContext context, int productId, String productName, String currentPrice) {
    TextEditingController priceController = TextEditingController(text: currentPrice);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${'edit_price_of'.tr()} $productName'),
        content: TextField(
          controller: priceController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'enter_new_price'.tr(),
            suffixText: 'currency'.tr(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              updateProductPrice(productId, priceController.text);
            },
            child: Text('update_btn'.tr()),
          ),
        ],
      ),
    );
  }

  void confirmDeleteDialog(BuildContext context, int productId, String productName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_product_title'.tr()),
        content: Text('${'delete_confirm_q'.tr()}\n"$productName"'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('no'.tr()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.pop(context);
              deleteProduct(productId);
            },
            child: Text('yes_delete'.tr()),
          ),
        ],
      ),
    );
  }

  Widget _buildProduct(Map product) {
    final name = product['name']?.toString() ?? 'unnamed'.tr();
    final price = double.parse(product['price'].toString());
    final available = product['is_available'] == true;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoftCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Opacity(opacity: available ? 1 : 0.4, child: ProductPhoto(url: product['image_url'])),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(
                    '${money(price)} ${'currency'.tr()}',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.greenLight),
                  ),
                  if (!available)
                    Text('product_hidden'.tr(), style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                ],
              ),
            ),
            // کوژاندنەوە: بەرهەمەکە لە مینیوی کڕیار دەشاردرێتەوە
            Switch(
              value: available,
              onChanged: (value) => _run(
                () => Api.instance.setAvailable(product['id'], value),
                value ? 'product_shown' : 'product_hidden',
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (action) => action == 'edit'
                  ? showEditPriceDialog(context, product['id'], name, price.round().toString())
                  : confirmDeleteDialog(context, product['id'], name),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text('edit_price_of'.tr())),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('delete_btn'.tr(), style: const TextStyle(color: AppColors.danger)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('nav_menu'.tr()),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _reload)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProduct,
        icon: const Icon(Icons.add),
        label: Text('add'.tr()),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
              ? ServerErrorView(onRetry: _reload)
              : products.isEmpty
                  ? Center(child: Text('no_products_found'.tr()))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      itemCount: products.length,
                      itemBuilder: (context, index) => _buildProduct(products[index]),
                    ),
    );
  }
}

class _AddProductDialog extends StatefulWidget {
  const _AddProductDialog();

  @override
  State<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<_AddProductDialog> {
  final _name = TextEditingController();
  final _price = TextEditingController();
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
    final price = parsePrice(_price.text);
    if (_name.text.trim().isEmpty || price == null) {
      setState(() => _error = 'invalid_data'.tr());
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Api.instance.addProduct(_name.text.trim(), price, image: _image, imageName: _imageName);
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
    return AlertDialog(
      title: Text('add_drink'.tr()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _busy ? null : _pickImage,
              child: Container(
                height: 120,
                width: double.maxFinite,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.sand,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.sand),
                ),
                child: _image == null
                    ? const Icon(Icons.add_a_photo, size: 40, color: AppColors.green)
                    : Image.memory(_image!, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 15),
            TextField(controller: _name, decoration: InputDecoration(labelText: 'drink_name'.tr())),
            const SizedBox(height: 12),
            TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'price'.tr(), suffixText: 'currency'.tr()),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text('cancel'.tr())),
        ElevatedButton(
          onPressed: _busy ? null : _save,
          child: Text('add'.tr()),
        ),
      ],
    );
  }
}
