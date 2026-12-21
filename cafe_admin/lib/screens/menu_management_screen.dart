import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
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
    if (price == null) return showMessage(context, 'invalid_data'.tr(), color: Colors.red[700]);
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
        backgroundColor: const Color(0xFFF7F3EB),
        title: Text('${'edit_price_of'.tr()} $productName', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontFamily: 'Tahoma', fontSize: 16)),
        content: TextField(
          controller: priceController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'enter_new_price'.tr(),
            suffixText: 'IQD',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr(), style: const TextStyle(color: Colors.grey, fontFamily: 'Tahoma')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.brown[600]),
            onPressed: () {
              Navigator.pop(context);
              updateProductPrice(productId, priceController.text);
            },
            child: Text('update_btn'.tr(), style: const TextStyle(color: Colors.white, fontFamily: 'Tahoma')),
          ),
        ],
      ),
    );
  }

  void confirmDeleteDialog(BuildContext context, int productId, String productName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EB),
        title: Text('delete_product_title'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontFamily: 'Tahoma')),
        content: Text('${'delete_confirm_q'.tr()}\n"$productName"', style: const TextStyle(fontFamily: 'Tahoma')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('no'.tr(), style: const TextStyle(color: Colors.grey, fontFamily: 'Tahoma')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
            onPressed: () {
              Navigator.pop(context);
              deleteProduct(productId);
            },
            child: Text('yes_delete'.tr(), style: const TextStyle(color: Colors.white, fontFamily: 'Tahoma')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EB),
      appBar: AppBar(
        title: Text('menu_management'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Tahoma')),
        centerTitle: true,
        backgroundColor: const Color(0xFF6D4C41),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.brown[600],
        foregroundColor: Colors.white,
        onPressed: _addProduct,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.brown))
          : hasError
          ? ServerErrorView(onRetry: _reload)
          : products.isEmpty
              ? Center(child: Text('no_products_found'.tr(), style: const TextStyle(fontFamily: 'Tahoma', fontSize: 18)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    var product = products[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          backgroundColor: Colors.brown[100],
                          radius: 24,
                          foregroundImage: NetworkImage(product['image_url']),
                          onForegroundImageError: (_, _) {},
                          child: Icon(Icons.local_cafe, color: Colors.brown[800]),
                        ),
                        title: Text(
                          product['name'] ?? 'unnamed'.tr(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Tahoma'),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            '${double.parse(product['price'].toString()).toInt()} IQD',
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // کوژاندنەوە: بەرهەمەکە لە مینیوی کڕیار دەشاردرێتەوە
                            Switch(
                              value: product['is_available'] == true,
                              onChanged: (value) => _run(
                                () => Api.instance.setAvailable(product['id'], value),
                                value ? 'product_shown' : 'product_hidden',
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              tooltip: 'edit_price_of'.tr(),
                              onPressed: () {
                                showEditPriceDialog(
                                  context, 
                                  product['id'], 
                                  product['name'], 
                                  double.parse(product['price'].toString()).toInt().toString()
                                );
                              },
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'delete_product_title'.tr(),
                              onPressed: () {
                                confirmDeleteDialog(context, product['id'], product['name']);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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
      backgroundColor: const Color(0xFFF7F3EB),
      title: Text('add_drink'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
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
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.brown[200]!),
                ),
                child: _image == null
                    ? const Icon(Icons.add_a_photo, size: 40, color: Colors.brown)
                    : Image.memory(_image!, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 15),
            TextField(controller: _name, decoration: InputDecoration(labelText: 'drink_name'.tr())),
            TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'price'.tr(), suffixText: 'IQD'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: TextStyle(color: Colors.red[700])),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text('cancel'.tr())),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.brown[600], foregroundColor: Colors.white),
          onPressed: _busy ? null : _save,
          child: Text('add'.tr()),
        ),
      ],
    );
  }
}
