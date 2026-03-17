import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'pdf_service.dart'; // PDF service import

class ReportScreen extends StatefulWidget {
  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  Map<String, dynamic> reportData = {};
  bool isLoading = true;
  List<BarChartGroupData> barGroups = [];

  @override
  void initState() {
    super.initState();
    fetchReportData();
  }

  Future<void> fetchReportData() async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.1.6:3000/api/reports/dashboard'), // Emulator
        // Uri.parse('http://192.168.1.100:3000/api/reports/dashboard'), // Real device - apna IP daal
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          reportData = data;
          isLoading = false;
          barGroups = _createBarChartData(data);
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  List<BarChartGroupData> _createBarChartData(Map data) {
    return [
      BarChartGroupData(x: 1, barRods: [
        BarChartRodData(toY: (data['totalBookings'] ?? 0).toDouble())
      ]),
      BarChartGroupData(x: 2, barRods: [
        BarChartRodData(toY: (data['completedBookings'] ?? 0).toDouble())
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('📊 Analytics Dashboard'),
        backgroundColor: Colors.green,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchReportData,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔥 KPI CARDS
                      _buildKPICards(),
                      
                      SizedBox(height: 20),
                      
                      // 🔥 CHARTS
                      _buildCharts(),
                      
                      SizedBox(height: 20),
                      
                      // 🔥 PDF BUTTON
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () => PDFService.generateReport(reportData, context),
                          icon: Icon(Icons.picture_as_pdf, color: Colors.white),
                          label: Text('📄 Generate PDF Report', style: TextStyle(fontSize: 18)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 20),
                      
                      // 🔥 TOP SERVICES
                      _buildTopServices(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildKPICards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: KPICard(
              title: 'Total Mechanics',
              value: reportData['totalMechanics']?.toString() ?? '0',
              color: Colors.green,
            )),
            SizedBox(width: 16),
            Expanded(child: KPICard(
              title: 'Total Bookings',
              value: reportData['totalBookings']?.toString() ?? '0',
              color: Colors.blue,
            )),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: KPICard(
              title: 'Revenue',
              value: '₹${reportData['totalRevenue']?[0]?['total']?.toString() ?? '0'}',
              color: Colors.orange,
            )),
            SizedBox(width: 16),
            Expanded(child: KPICard(
              title: 'Avg Rating',
              value: '${reportData['avgMechanicRating']?[0]?['avg']?.toStringAsFixed(1) ?? '0'} ⭐',
              color: Colors.purple,
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildCharts() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📈 Bookings Chart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  titlesData: FlTitlesData(show: true),
                  borderData: FlBorderData(show: true),
                  barTouchData: BarTouchData(enabled: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopServices() {
    final services = reportData['topServices'] as List? ?? [];
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🏆 Top Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            ...services.take(5).map((service) => ListTile(
              leading: CircleAvatar(child: Text('${service['count']}')),
              title: Text(service['_id']),
              subtitle: Text('₹${service['revenue'] ?? 0}'),
            )),
          ],
        ),
      ),
    );
  }
}

class KPICard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  KPICard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}