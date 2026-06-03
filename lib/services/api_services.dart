import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator

  Future<Map<String, String>> _getHeaders() async {
    String? token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };
  }

  static Future<String?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login/'),
      body: jsonEncode({'email': email, 'password': password}),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['token'];
    }
    return null;
  }

  Future<List<Product>> getProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/products/'),
        headers: await _getHeaders());
    if (res.statusCode == 200) {
      List<dynamic> list = jsonDecode(res.body);
      return list.map((json) => Product.fromJson(json)).toList();
    }
    throw Exception('Erreur chargement');
  }

  Future<Product> createProduct(Product product) async {
    final res = await http.post(Uri.parse('$baseUrl/products/'),
        headers: await _getHeaders(), body: jsonEncode(product.toJson()));
    if (res.statusCode == 201) return Product.fromJson(jsonDecode(res.body));
    throw Exception('Création échouée');
  }

  Future<Product> updateProduct(Product product) async {
    final res = await http.put(Uri.parse('$baseUrl/products/${product.id}/'),
        headers: await _getHeaders(), body: jsonEncode(product.toJson()));
    if (res.statusCode == 200) return Product.fromJson(jsonDecode(res.body));
    throw Exception('Mise à jour échouée');
  }

  Future<void> deleteProduct(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/products/$id/'),
        headers: await _getHeaders());
    if (res.statusCode != 204) throw Exception('Suppression échouée');
  }
}
