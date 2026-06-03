import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../models/product.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _api = ApiService();
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      _products = await _api.getProducts();
    } catch (e) {}
    setState(() => _loading = false);
  }

  int get totalProducts => _products.length;
  int get totalValue =>
      _products.fold(0, (sum, p) => sum + (p.price * p.quantity));
  int get lowStockCount => _products.where((p) => p.quantity < 5).length;
  int get categoriesCount => _products.map((p) => p.category).toSet().length;

  Map<String, double> getCategoryValues() {
    Map<String, double> map = {};
    for (var p in _products) {
      map[p.category] = (map[p.category] ?? 0) + (p.price * p.quantity);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tableau de bord'), actions: [
        IconButton(icon: Icon(Icons.refresh), onPressed: _loadData)
      ]),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    GridView.count(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        _kpiCard('Produits', totalProducts, Icons.inventory,
                            Colors.purple),
                        _kpiCard('Valeur totale', '$totalValue FCFA',
                            Icons.attach_money, Colors.green),
                        _kpiCard('Stock critique', lowStockCount, Icons.warning,
                            Colors.red),
                        _kpiCard('Catégories', categoriesCount, Icons.category,
                            Colors.orange),
                      ],
                    ),
                    SizedBox(height: 24),
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text('Répartition par catégorie',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            SizedBox(height: 16),
                            SizedBox(
                              height: 250,
                              child: PieChart(
                                PieChartData(
                                  sections: getCategoryValues()
                                      .entries
                                      .map((e) => PieChartSectionData(
                                            value: e.value,
                                            title:
                                                '${e.key}\n${e.value.toInt()} FCFA',
                                            radius: 80,
                                            titleStyle: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white),
                                          ))
                                      .toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _kpiCard(String title, dynamic value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            SizedBox(height: 8),
            Text(title, style: TextStyle(color: Colors.grey[600])),
            Text(value.toString(),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
