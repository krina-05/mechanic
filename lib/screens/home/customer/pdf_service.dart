import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/material.dart';

class PDFService {
  static Future<void> generateReport(Map<String, dynamic> data, BuildContext context) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          pw.Header(level: 0, 
            child: pw.Column(
              children: [
                pw.Text('🚗 MECHANIC FINDER REPORT', 
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.Text('Generated: ${DateTime.now().toString().substring(0, 16)}',
                  style: pw.TextStyle(fontSize: 12)),
              ],
            )
          ),
          pw.SizedBox(height: 30),
          
          pw.Text('📊 KEY METRICS', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          
          pw.Table.fromTextArray(
            headers: ['Metric', 'Value'],
            data: [
              ['Total Mechanics', '${data['totalMechanics'] ?? 0}'],
              ['Total Bookings', '${data['totalBookings'] ?? 0}'],
              ['Completed', '${data['completedBookings'] ?? 0}'],
              ['Revenue', '₹${data['totalRevenue']?[0]?['total'] ?? 0}'],
              ['Avg Rating', '${data['avgMechanicRating']?[0]?['avg']?.toStringAsFixed(1) ?? '0'}'],
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      name: 'Mechanic_Report.pdf',
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ PDF Generated!'), backgroundColor: Colors.green),
    );
  }
}