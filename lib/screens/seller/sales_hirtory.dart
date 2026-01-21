import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';

class SalesHistoryScreen extends StatefulWidget {
  final User user;

  const SalesHistoryScreen({super.key, required this.user});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  // Données de démo
  final List<Map<String, dynamic>> _sales = [
    {
      'number': 'VENTE-2024-001',
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'amount': 450.0,
      'paymentMethod': 'Espèces',
      'customer': 'M. Ahmed Touil',
    },
    {
      'number': 'VENTE-2024-002',
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'amount': 325.0,
      'paymentMethod': 'Carte bancaire',
      'customer': 'Mme. Fatima Benjelloun',
    },
    {
      'number': 'VENTE-2024-003',
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'amount': 280.0,
      'paymentMethod': 'Espèces',
      'customer': 'M. Youssef Alami',
    },
    {
      'number': 'VENTE-2024-004',
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'amount': 520.0,
      'paymentMethod': 'Chèque',
      'customer': 'M. Hassan Touil',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des ventes'),
      ),
      body: Column(
        children: [
          // Statistiques
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard('Ventes totales', '${_sales.length}'),
                    _buildStatCard('Revenu total', '${_calculateTotalRevenue().toStringAsFixed(2)} AR'),
                  ],
                ),
              ),
            ),
          ),
          
          // Liste des ventes
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _sales.length,
              itemBuilder: (context, index) {
                final sale = _sales[index];
                return _buildSaleCard(sale);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.point_of_sale, color: Colors.green),
        ),
        title: Text(
          sale['number'] as String,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('dd/MM/yyyy HH:mm').format(sale['date'] as DateTime)),
            if (sale['customer'] != null)
              Text('Client: ${sale['customer']}'),
            Text('Paiement: ${sale['paymentMethod']}'),
          ],
        ),
        trailing: Text(
          '${(sale['amount'] as double).toStringAsFixed(2)} AR',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ),
    );
  }

  double _calculateTotalRevenue() {
    return _sales.fold(0.0, (sum, sale) => sum + (sale['amount'] as double));
  }
}