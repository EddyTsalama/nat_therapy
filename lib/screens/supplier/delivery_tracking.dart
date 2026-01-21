import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../data/demo_data.dart';
import '../../models/order.dart';
import '../../models/franchise.dart';

class DeliveryTracking extends StatefulWidget {
  final User user;

  const DeliveryTracking({super.key, required this.user});

  @override
  State<DeliveryTracking> createState() => _DeliveryTrackingState();
}

class _DeliveryTrackingState extends State<DeliveryTracking> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Order> _orders = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadOrders();
  }

  void _loadOrders() {
    setState(() {
      _orders = DemoData.getOrdersBySupplier(widget.user.supplierId!);
    });
  }

  List<Order> _getTodayDeliveries() {
    final today = DateTime.now();
    return _orders.where((order) {
      if (order.deliveryDate == null) return false;
      final deliveryDay = DateTime(order.deliveryDate!.year, order.deliveryDate!.month, order.deliveryDate!.day);
      final todayDay = DateTime(today.year, today.month, today.day);
      return deliveryDay == todayDay && order.status != 'delivered';
    }).toList();
  }

  List<Order> _getUpcomingDeliveries() {
    final today = DateTime.now();
    return _orders.where((order) {
      if (order.deliveryDate == null) return false;
      final deliveryDay = DateTime(order.deliveryDate!.year, order.deliveryDate!.month, order.deliveryDate!.day);
      final todayDay = DateTime(today.year, today.month, today.day);
      return deliveryDay.isAfter(todayDay) && order.status != 'delivered';
    }).toList();
  }

  List<Order> _getCompletedDeliveries() {
    return _orders.where((order) => order.status == 'delivered').toList();
  }

  void _markAsDelivered(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la livraison'),
        content: Text('Confirmez-vous que la commande ${order.orderNumber} a été livrée ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Livraison confirmée'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
              // En réalité, on mettrait à jour la base de données
              _loadOrders();
            },
            child: const Text('Confirmer'),
          ),
        ],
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

  Widget _buildDeliveryCard(Order order) {
    final franchise = DemoData.getFranchiseById(order.pointOfSaleId);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.deliveryAddress,
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.store,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    franchise?.name ?? 'Point de vente inconnu',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  order.deliveryDate != null
                      ? DateFormat('dd/MM/yyyy').format(order.deliveryDate!)
                      : 'Date non définie',
                  style: TextStyle(color: Colors.grey[700]),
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
            if (order.notes != null && order.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.note,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Note: ${order.notes!}',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            if (order.status == 'shipped')
              ElevatedButton(
                onPressed: () {
                  _markAsDelivered(order);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 40),
                ),
                child: const Text('Marquer comme livré'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Suivi des livraisons'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Aujourd\'hui'),
              Tab(text: 'À venir'),
              Tab(text: 'Terminées'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildDeliveriesList(_getTodayDeliveries(), 'Aucune livraison aujourd\'hui'),
            _buildDeliveriesList(_getUpcomingDeliveries(), 'Aucune livraison à venir'),
            _buildDeliveriesList(_getCompletedDeliveries(), 'Aucune livraison terminée'),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveriesList(List<Order> deliveries, String emptyMessage) {
    if (deliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_shipping,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: deliveries.length,
      itemBuilder: (context, index) {
        return _buildDeliveryCard(deliveries[index]);
      },
    );
  }
}