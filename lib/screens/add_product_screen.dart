import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product;
  const AddProductScreen({super.key, this.product});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _alertThresholdController = TextEditingController(text: '5');
  final _storeController = TextEditingController(text: '1');
  final _barcodeController = TextEditingController();
  String? _selectedCategory;
  File? _imageFile;

  final List<String> _categories = [
    'Alimentation',
    'Électroménager',
    'Vêtements',
    'Autre'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _quantityController.text = widget.product!.quantity.toString();
      _alertThresholdController.text =
          widget.product!.alertThreshold.toString();
      _storeController.text = widget.product!.store.toString();
      _barcodeController.text = widget.product!.barcode ?? '';
      _selectedCategory = widget.product!.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _alertThresholdController.dispose();
    _storeController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _imageFile = File(pickedFile.path));
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final product = Product(
        id: widget.product?.id, // ← ici c'est correct, int? est accepté
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text),
        quantity: int.parse(_quantityController.text),
        alertThreshold: int.parse(_alertThresholdController.text),
        store: int.parse(_storeController.text),
        category: _selectedCategory,
        barcode: _barcodeController.text.trim().isEmpty
            ? null
            : _barcodeController.text.trim(),
      );

      final provider = Provider.of<ProductProvider>(context, listen: false);

      try {
        if (widget.product == null) {
          await provider.addProduct(product, imageFile: _imageFile);
        } else {
          // ✅ On vérifie que l'id n'est pas null avant de l'utiliser
          final id = widget.product!.id;
          if (id == null) throw Exception('ID manquant pour la modification');
          await provider.updateProduct(id, product, imageFile: _imageFile);
        }
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur : $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.product == null ? 'Ajouter Produit' : 'Modifier Produit'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nom'),
                  validator: (v) => v!.isEmpty ? 'Requis' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(labelText: 'Prix (FCFA)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Requis' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(labelText: 'Quantité'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Requis' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _alertThresholdController,
                  decoration:
                      const InputDecoration(labelText: 'Seuil d\'alerte'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Requis' : null),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _storeController,
                  decoration: const InputDecoration(labelText: 'Magasin ID'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Requis' : null),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                hint: const Text('Catégorie'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _barcodeController,
                  decoration: const InputDecoration(
                      labelText: 'Code-barres (optionnel)')),
              const SizedBox(height: 16),
              if (_imageFile != null)
                Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8)),
                    child: Image.file(_imageFile!, fit: BoxFit.cover))
              else
                Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade200),
                    child: const Icon(Icons.image, size: 50)),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Choisir une image')),
              const SizedBox(height: 24),
              ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50)),
                  child: const Text('Enregistrer')),
            ],
          ),
        ),
      ),
    );
  }
}
