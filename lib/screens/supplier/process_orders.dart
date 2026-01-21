import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../data/demo_data.dart';
import '../../models/order.dart';
import '../../models/franchise.dart';

class ProcessOrders extends StatefulWidget {
  final User user;

  const ProcessOrders({super.key, required this.user});

  @override
  State<ProcessOrders> createState() => _ProcessOrdersState();
}

class _ProcessOrdersState extends State<ProcessOrders> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Order> _orders = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadOrders();
  }

  void _loadOrders() {
    setState(() {
      _orders = DemoData.getOrdersBySupplier(widget.user.supplierId!);
    });
  }

  List<Order> _getFilteredOrders(String status) {
    return _orders.where((order) {
      final matchesStatus = status == 'Tous' || order.status == status.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          order.orderNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          order.deliveryAddress.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesStatus && matchesSearch;
    }).toList();
  }

  void _updateOrderStatus(Order order, String newStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la mise à jour'),
        content: Text('Mettre la commande ${order.orderNumber} en statut "${newStatus.toUpperCase()}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Commande ${order.orderNumber} mise à jour: $newStatus'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
              // En réalité, on mettrait à jour la base de données
              // Pour la démo, on recharge juste
              _loadOrders();
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(Order order) {
    final franchise = DemoData.getFranchiseById(order.pointOfSaleId);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Commande ${order.orderNumber}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Date commande', DateFormat('dd/MM/yyyy HH:mm').format(order.orderDate)),
              _buildDetailRow('Statut', order.status.toUpperCase(), color: _getStatusColor(order.status)),
              _buildDetailRow('Montant total', '${order.totalAmount.toStringAsFixed(2)} AR'),
              _buildDetailRow('Date livraison prévue', 
                order.deliveryDate != null 
                  ? DateFormat('dd/MM/yyyy').format(order.deliveryDate!)
                  : 'Non définie'),
              _buildDetailRow('Point de vente', franchise?.name ?? 'Inconnu'),
              _buildDetailRow('Adresse livraison', order.deliveryAddress),
              if (order.notes != null && order.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(order.notes!),
              ],
              const SizedBox(height: 16),
              const Text(
                'Articles (exemple):',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _buildOrderItem('Paracétamol 500mg', 50, 25.0),
              _buildOrderItem('Ibuprofène 400mg', 30, 35.0),
              _buildOrderItem('Masque chirurgical', 10, 75.0),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          if (order.status != 'delivered' && order.status != 'cancelled')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showUpdateStatusDialog(order);
              },
              child: const Text('Modifier statut'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(String name, int quantity, double price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(name)),
          Text('$quantity × ${price.toStringAsFixed(2)} AR'),
          const SizedBox(width: 16),
          Text('${(quantity * price).toStringAsFixed(2)} AR'),
        ],
      ),
    );
  }

  void _showUpdateStatusDialog(Order order) {
    String selectedStatus = order.status;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Mettre à jour le statut'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile(
                  title: const Text('EN ATTENTE'),
                  value: 'pending',
                  groupValue: selectedStatus,
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                RadioListTile(
                  title: const Text('EN TRAITEMENT'),
                  value: 'processing',
                  groupValue: selectedStatus,
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                RadioListTile(
                  title: const Text('EXPÉDIÉE'),
                  value: 'shipped',
                  groupValue: selectedStatus,
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                RadioListTile(
                  title: const Text('LIVRÉE'),
                  value: 'delivered',
                  groupValue: selectedStatus,
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                RadioListTile(
                  title: const Text('ANNULÉE'),
                  value: 'cancelled',
                  groupValue: selectedStatus,
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () {
                  _updateOrderStatus(order, selectedStatus);
                  Navigator.pop(context);
                },
                child: const Text('Mettre à jour'),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'processing':
        return Icons.production_quantity_limits;
      case 'shipped':
        return Icons.local_shipping;
      case 'delivered':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Traitement des commandes'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Toutes'),
            Tab(text: 'En attente'),
            Tab(text: 'En traitement'),
            Tab(text: 'Expédiées'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                labelText: 'Rechercher une commande',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          // Liste des commandes
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOrdersList(_getFilteredOrders('Tous')),
                _buildOrdersList(_getFilteredOrders('pending')),
                _buildOrdersList(_getFilteredOrders('processing')),
                _buildOrdersList(_getFilteredOrders('shipped')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(List<Order> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune commande',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(order);
      },
    );
  }

  Widget _buildOrderCard(Order order) {
    final franchise = DemoData.getFranchiseById(order.pointOfSaleId);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showOrderDetails(order),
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
                      order.orderNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(
                      order.status.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: _getStatusColor(order.status),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.store, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      franchise?.name ?? 'Point de vente inconnu',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('dd/MM/yyyy').format(order.orderDate),
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(
                    '${order.totalAmount.toStringAsFixed(2)} AR',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (order.status != 'delivered' && order.status != 'cancelled')
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _showUpdateStatusDialog(order),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _getStatusColor(order.status),
                        ),
                        child: const Text(
                          'Mettre à jour',
                          style: TextStyle(color: Colors.white),
                        ),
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
}