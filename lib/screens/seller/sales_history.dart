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
  // Données de démo pour l'historique des ventes
  final List<Map<String, dynamic>> _sales = [
    {
      'id': 1,
      'saleNumber': 'VENTE-2024-001',
      'date': DateTime.now().subtract(const Duration(hours: 2)),
      'totalAmount': 450.0,
      'paymentMethod': 'Espèces',
      'customerName': 'M. Ahmed Touil',
      'customerPhone': '+212611223344',
      'items': [
        {'name': 'Paracétamol 500mg', 'quantity': 2, 'price': 25.0},
        {'name': 'Masque chirurgical', 'quantity': 1, 'price': 75.0},
        {'name': 'Gel hydroalcoolique', 'quantity': 3, 'price': 45.0},
      ],
    },
    {
      'id': 2,
      'saleNumber': 'VENTE-2024-002',
      'date': DateTime.now().subtract(const Duration(hours: 5)),
      'totalAmount': 325.0,
      'paymentMethod': 'Carte bancaire',
      'customerName': 'Mme. Fatima Benjelloun',
      'customerPhone': '+212622334455',
      'items': [
        {'name': 'Ibuprofène 400mg', 'quantity': 3, 'price': 35.0},
        {'name': 'Vitamine C 1000mg', 'quantity': 1, 'price': 85.0},
        {'name': 'Pansement stérile', 'quantity': 2, 'price': 32.0},
      ],
    },
    {
      'id': 3,
      'saleNumber': 'VENTE-2024-003',
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'totalAmount': 280.0,
      'paymentMethod': 'Espèces',
      'customerName': 'M. Youssef Alami',
      'customerPhone': '+212633445566',
      'items': [
        {'name': 'Paracétamol 500mg', 'quantity': 4, 'price': 25.0},
        {'name': 'Oméprazole 20mg', 'quantity': 1, 'price': 65.0},
        {'name': 'Gel hydroalcoolique', 'quantity': 2, 'price': 45.0},
      ],
    },
    {
      'id': 4,
      'saleNumber': 'VENTE-2024-004',
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'totalAmount': 520.0,
      'paymentMethod': 'Chèque',
      'customerName': 'M. Hassan Touil',
      'customerPhone': '+212644556677',
      'items': [
        {'name': 'Amoxicilline 1g', 'quantity': 2, 'price': 120.0},
        {'name': 'Vitamine C 1000mg', 'quantity': 2, 'price': 85.0},
        {'name': 'Masque chirurgical', 'quantity': 2, 'price': 75.0},
      ],
    },
  ];

  DateTime? _selectedDate;
  double _totalRevenue = 0.0;
  int _totalSales = 0;

  @override
  void initState() {
    super.initState();
    _calculateTotals();
  }

  void _calculateTotals() {
    _totalRevenue = _sales.fold(0.0, (sum, sale) => sum + sale['totalAmount']);
    _totalSales = _sales.length;
  }

  List<Map<String, dynamic>> _getFilteredSales() {
    if (_selectedDate == null) return _sales;
    
    return _sales.where((sale) {
      final saleDate = (sale['date'] as DateTime);
      return saleDate.year == _selectedDate!.year &&
             saleDate.month == _selectedDate!.month &&
             saleDate.day == _selectedDate!.day;
    }).toList();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showSaleDetails(Map<String, dynamic> sale) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Détails de la vente ${sale['saleNumber']}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Date', DateFormat('dd/MM/yyyy HH:mm').format(sale['date'])),
              _buildDetailRow('Montant total', '${sale['totalAmount'].toStringAsFixed(2)} AR'),
              _buildDetailRow('Mode de paiement', sale['paymentMethod']),
              if (sale['customerName'] != null)
                _buildDetailRow('Client', sale['customerName']),
              if (sale['customerPhone'] != null)
                _buildDetailRow('Téléphone', sale['customerPhone']),
              const SizedBox(height: 16),
              const Text(
                'Articles:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...(sale['items'] as List).map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(item['name'])),
                      Text('${item['quantity']} × ${item['price'].toStringAsFixed(2)} AR'),
                      const SizedBox(width: 16),
                      Text('${(item['quantity'] * item['price']).toStringAsFixed(2)} AR'),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 8),
              Divider(color: Colors.grey[300]),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    '${sale['totalAmount'].toStringAsFixed(2)} AR',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSales = _getFilteredSales();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des ventes'),
      ),
      body: Column(
        children: [
          // En-tête avec statistiques
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatCard('Ventes totales', '$_totalSales'),
                      _buildStatCard('Revenu total', '${_totalRevenue.toStringAsFixed(2)} AR'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _selectDate(context),
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            _selectedDate == null
                                ? 'Filtrer par date'
                                : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                          ),
                        ),
                      ),
                      if (_selectedDate != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _selectedDate = null;
                            });
                          },
                          tooltip: 'Effacer le filtre',
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Liste des ventes
          Expanded(
            child: filteredSales.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Aucune vente trouvée',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        if (_selectedDate != null)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedDate = null;
                              });
                            },
                            child: const Text('Effacer le filtre'),
                          ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredSales.length,
                    itemBuilder: (context, index) {
                      final sale = filteredSales[index];
                      return _buildSaleCard(sale);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showSaleDetails(sale),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      sale['saleNumber'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(
                      sale['paymentMethod'],
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                    backgroundColor: _getPaymentMethodColor(sale['paymentMethod']),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                DateFormat('dd/MM/yyyy HH:mm').format(sale['date']),
                style: TextStyle(color: Colors.grey[600]),
              ),
              if (sale['customerName'] != null)
                Text(
                  'Client: ${sale['customerName']}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(sale['items'] as List).length} article(s)',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text(
                    '${sale['totalAmount'].toStringAsFixed(2)} AR',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPaymentMethodColor(String method) {
    switch (method) {
      case 'Espèces':
        return Colors.green;
      case 'Carte bancaire':
        return Colors.blue;
      case 'Chèque':
        return Colors.orange;
      case 'Virement':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}