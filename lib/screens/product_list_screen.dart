// Version complète avec recherche, catégories, stock filter, tri, export CSV, et bouton flottant
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'add_edit_product_screen.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ApiService _api = ApiService();
  List<Product> _allProducts = [];
  List<Product> _filtered = [];
  String _search = '';
  String _selectedCategory = 'all';
  String _stockFilter = 'all';
  String _sortBy = 'name_asc';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      _allProducts = await _api.getProducts();
      _applyFilters();
    } catch (e) {}
    setState(() => _loading = false);
  }

  void _applyFilters() {
    List<Product> list = List.from(_allProducts);
    if (_search.isNotEmpty)
      list = list
          .where((p) => p.name.toLowerCase().contains(_search.toLowerCase()))
          .toList();
    if (_selectedCategory != 'all')
      list = list.where((p) => p.category == _selectedCategory).toList();
    if (_stockFilter == 'low')
      list = list.where((p) => p.quantity < 5).toList();
    else if (_stockFilter == 'normal')
      list = list.where((p) => p.quantity >= 5).toList();
    // Sorting
    if (_sortBy == 'name_asc')
      list.sort((a, b) => a.name.compareTo(b.name));
    else if (_sortBy == 'name_desc')
      list.sort((a, b) => b.name.compareTo(a.name));
    else if (_sortBy == 'price_asc')
      list.sort((a, b) => a.price.compareTo(b.price));
    else if (_sortBy == 'price_desc')
      list.sort((a, b) => b.price.compareTo(a.price));
    else if (_sortBy == 'qty_asc')
      list.sort((a, b) => a.quantity.compareTo(b.quantity));
    setState(() => _filtered = list);
  }

  Future<void> _exportCSV() async {
    List<List<dynamic>> rows = [
      ['Nom', 'Prix (FCFA)', 'Quantité', 'Catégorie', 'Valeur']
    ];
    for (var p in _allProducts) {
      rows.add([p.name, p.price, p.quantity, p.category, p.price * p.quantity]);
    }
    String csv = const ListToCsvConverter().convert(rows);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/stock_export.csv');
    await file.writeAsString(csv);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Exporté vers ${file.path}')));
  }

  Set<String> get categories => _allProducts.map((p) => p.category).toSet();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('StockFlow'),
        actions: [
          IconButton(icon: Icon(Icons.file_download), onPressed: _exportCSV),
          IconButton(
              icon: Icon(Icons.logout),
              onPressed: () async {
                await AuthService.logout();
                Navigator.pushReplacementNamed(context, '/login');
              }),
        ],
      ),
      body: Column(
        children: [
          Padding(
              padding: EdgeInsets.all(12),
              child: TextField(
                  decoration: InputDecoration(
                      hintText: 'Rechercher...',
                      prefixIcon: Icon(Icons.search)),
                  onChanged: (v) {
                    _search = v;
                    _applyFilters();
                  })),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              Expanded(
                  child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: [
                        DropdownMenuItem(
                            value: 'all', child: Text('Toutes catégories')),
                        ...categories.map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)))
                      ],
                      onChanged: (v) {
                        _selectedCategory = v!;
                        _applyFilters();
                      })),
              SizedBox(width: 8),
              Expanded(
                  child: DropdownButtonFormField<String>(
                      value: _stockFilter,
                      items: ['all', 'low', 'normal']
                          .map((v) => DropdownMenuItem(
                              value: v,
                              child: Text(v == 'all'
                                  ? 'Tous stocks'
                                  : v == 'low'
                                      ? 'Stock critique'
                                      : 'Stock normal')))
                          .toList(),
                      onChanged: (v) {
                        _stockFilter = v!;
                        _applyFilters();
                      })),
              SizedBox(width: 8),
              Expanded(
                  child: DropdownButtonFormField<String>(
                      value: _sortBy,
                      items: [
                        'name_asc',
                        'name_desc',
                        'price_asc',
                        'price_desc',
                        'qty_asc'
                      ]
                          .map((v) => DropdownMenuItem(
                              value: v, child: Text(v.replaceAll('_', ' '))))
                          .toList(),
                      onChanged: (v) {
                        _sortBy = v!;
                        _applyFilters();
                      })),
            ]),
          ),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadProducts,
                    child: GridView.builder(
                      padding: EdgeInsets.all(8),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, childAspectRatio: 0.75),
                      itemCount: _filtered.length,
                      itemBuilder: (ctx, i) => ProductCard(
                        product: _filtered[i],
                        onDelete: () async {
                          await _api.deleteProduct(_filtered[i].id!);
                          _loadProducts();
                        },
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                      product: _filtered[i])));
                          _loadProducts();
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
          child: Icon(Icons.add),
          onPressed: () async {
            await Navigator.push(context,
                MaterialPageRoute(builder: (_) => AddEditProductScreen()));
            _loadProducts();
          }),
    );
  }
}
