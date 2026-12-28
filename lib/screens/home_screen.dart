import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../widgets/product_form_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Product> _products = [];
  String? _highlightedBarcode;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    final products = await _dbHelper.getAllProducts();
    setState(() {
      _products = products;
      _isLoading = false;
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _searchProduct() async {
    final barcode = _searchController.text.trim();
    if (barcode.isEmpty) {
      setState(() => _highlightedBarcode = null);
      _showSnackBar('Please enter a barcode number.', isError: true);
      return;
    }

    final product = await _dbHelper.getProductByBarcode(barcode);
    if (product != null) {
      setState(() => _highlightedBarcode = product.barcodeNo);
      _showSnackBar('Product found: ${product.productName}');
    } else {
      setState(() => _highlightedBarcode = null);
      if (!mounted) return;
      final shouldAdd = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Not Found'),
          content: const Text(
              'Product not found. Would you like to add a new product?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Yes, Add'),
            ),
          ],
        ),
      );
      if (shouldAdd == true) {
        _openProductForm(initialBarcode: barcode);
      }
    }
  }

  Future<void> _openProductForm({
    Product? existingProduct,
    String? initialBarcode,
  }) async {
    final result = await showDialog<Product>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ProductFormDialog(
        existingProduct: existingProduct,
        initialBarcode: initialBarcode,
      ),
    );

    if (result == null) return;

    try {
      if (existingProduct == null) {
        await _dbHelper.insertProduct(result);
        _showSnackBar('Product added successfully.');
      } else {
        await _dbHelper.updateProduct(result);
        _showSnackBar('Product updated successfully.');
      }
      await _loadProducts();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        _showSnackBar(
          'A product with barcode "${result.barcodeNo}" already exists!',
          isError: true,
        );
      } else {
        _showSnackBar('Database error: ${e.toString()}', isError: true);
      }
    }
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
            'Are you sure you want to delete "${product.productName}" (${product.barcodeNo})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteProduct(product.barcodeNo);
      if (_highlightedBarcode == product.barcodeNo) {
        _highlightedBarcode = null;
      }
      _showSnackBar('Product deleted.');
      await _loadProducts();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barcode Product Manager'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Barkod arama çubuğu
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Enter Barcode Number',
                      border: const OutlineInputBorder(),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _highlightedBarcode = null);
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _searchProduct(),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _searchProduct,
                    icon: const Icon(Icons.search),
                    label: const Text('Search'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Ürün Tablosu (Responsive DataTable)
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _products.isEmpty
                      ? const Center(
                          child: Text(
                            'No products found. Tap "Add Product" to create one.',
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : Card(
                          elevation: 2,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(
                                  Colors.blueGrey.shade50,
                                ),
                                columns: const [
                                  DataColumn(label: Text('Barcode')),
                                  DataColumn(label: Text('Name')),
                                  DataColumn(label: Text('Category')),
                                  DataColumn(label: Text('Unit Price')),
                                  DataColumn(label: Text('Tax %')),
                                  DataColumn(label: Text('Price')),
                                  DataColumn(label: Text('Stock')),
                                  DataColumn(label: Text('Actions')),
                                ],
                                rows: _products.map((product) {
                                  final isHighlighted =
                                      product.barcodeNo == _highlightedBarcode;
                                  return DataRow(
                                    color: isHighlighted
                                        ? WidgetStateProperty.all(
                                            Colors.amber.shade100)
                                        : null,
                                    cells: [
                                      DataCell(Text(product.barcodeNo)),
                                      DataCell(Text(product.productName)),
                                      DataCell(Text(product.category)),
                                      DataCell(Text(
                                          product.unitPrice.toStringAsFixed(2))),
                                      DataCell(Text('${product.taxRate}%')),
                                      DataCell(Text(
                                        product.price.toStringAsFixed(2),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      )),
                                      DataCell(Text(
                                        product.stockInfo?.toString() ?? 'N/A',
                                      )),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit,
                                                  color: Colors.blue),
                                              tooltip: 'Edit',
                                              onPressed: () => _openProductForm(
                                                  existingProduct: product),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  color: Colors.red),
                                              tooltip: 'Delete',
                                              onPressed: () =>
                                                  _confirmDelete(product),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}