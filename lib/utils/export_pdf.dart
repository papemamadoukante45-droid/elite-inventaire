// lib/utils/export_pdf.dart
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/product.dart';

class PdfExport {
  /// Génère un PDF contenant la liste des produits
  static Future<void> generateProductList(List<Product> products) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('Liste des produits',
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(),
            tableWidth: pw.TableWidth.max,
            children: [
              // En-têtes
              pw.TableRow(
                children: [
                  _cell('Nom', bold: true),
                  _cell('Prix (FCFA)', bold: true),
                  _cell('Stock', bold: true),
                  _cell('Catégorie', bold: true),
                ],
              ),
              // Lignes de produits
              ...products.map((p) => pw.TableRow(
                    children: [
                      _cell(p.name),
                      _cell('${p.price.toStringAsFixed(0)}'),
                      _cell('${p.quantity}'),
                      _cell(p.category ?? '—'),
                    ],
                  )),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text('Généré le ${_formatDate(DateTime.now())}',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'produits_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  /// Génère un PDF avec les détails d'un seul produit
  static Future<void> generateProductDetail(Product product) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Fiche produit',
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Text('Nom : ${product.name}', style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 8),
            pw.Text('Prix : ${product.price.toStringAsFixed(0)} FCFA',
                style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 8),
            pw.Text('Quantité : ${product.quantity}',
                style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 8),
            pw.Text('Catégorie : ${product.category ?? 'Non définie'}',
                style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 8),
            pw.Text('Code-barres : ${product.barcode ?? '—'}',
                style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 8),
            pw.Text('Magasin : ${product.store}',
                style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 8),
            pw.Text('Seuil d\'alerte : ${product.alertThreshold}',
                style: pw.TextStyle(fontSize: 16)),
            pw.SizedBox(height: 20),
            pw.Text('Date d\'export : ${_formatDate(DateTime.now())}',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
          ],
        ),
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          'produit_${product.name}_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  // Helper pour créer une cellule de tableau
  static pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: bold ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null,
      ),
    );
  }

  // Helper pour formater la date
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}:${date.second}';
  }
}
