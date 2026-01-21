import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../data/demo_data.dart';
import '../../utils/colors.dart';
import 'place_order.dart';
import 'sales.dart';
import 'inventory.dart';
import 'order_history.dart';

class PosDashboard extends StatefulWidget {
  final User user;

  const PosDashboard({super.key, required this.user});

  @override
  State<PosDashboard> createState() => _PosDashboardState();
}

class _PosDashboardState extends State<PosDashboard> {
  int _todaySales = 0;
  double _todayRevenue = 0;
  int _pendingOrders = 0;
  int _lowStockItems = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    // Données de démo
    setState(() {
      _todaySales = 8;
      _todayRevenue = 2850.0;
      _pendingOrders = DemoData.getOrdersByPointOfSale(widget.user.franchiseId!).where((o) => o.status == 'pending').length;
      _lowStockItems = 3; // Simulé
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord - Point de vente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              _showNotifications();
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              _showProfileDialog();
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec informations
            Text(
              'Bonjour, ${widget.user.fullName}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Point de vente Casablanca',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            
            // Statistiques du jour
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Aujourd\'hui',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTodayStat('Ventes', '$_todaySales', Icons.shopping_cart),
                        _buildTodayStat('Revenu', '${_todayRevenue.toStringAsFixed(2)} AR', Icons.attach_money),
                        _buildTodayStat('Commandes', '$_pendingOrders', Icons.pending),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Alertes
            if (_lowStockItems > 0)
              Card(
                color: Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$_lowStockItems produit(s) en stock faible',
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InventoryScreen(user: widget.user),
                            ),
                          );
                        },
                        child: Text(
                          'Voir',
                          style: TextStyle(color: Colors.orange[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            if (_lowStockItems > 0) const SizedBox(height: 16),
            
            // Actions principales
            const Text(
              'Actions rapides',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.9,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildActionCard(
                  'Nouvelle vente',
                  Icons.point_of_sale,
                  Colors.green,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SalesScreen(user: widget.user),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  'Commander',
                  Icons.shopping_cart,
                  Colors.blue,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlaceOrder(user: widget.user),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  'Inventaire',
                  Icons.inventory,
                  Colors.orange,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InventoryScreen(user: widget.user),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  'Historique',
                  Icons.history,
                  Colors.purple,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderHistoryScreen(user: widget.user),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  'Fournisseurs',
                  Icons.business,
                  Colors.teal,
                  () {
                    _showSuppliers();
                  },
                ),
                _buildActionCard(
                  'Rapports',
                  Icons.bar_chart,
                  Colors.brown,
                  () {
                    _showReports();
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Commandes récentes
            const Text(
              'Commandes récentes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildRecentOrders(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SalesScreen(user: widget.user),
            ),
          );
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.point_of_sale),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: PharmaColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.store,
                    size: 30,
                    color: PharmaColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.user.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.user.email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Tableau de bord'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.point_of_sale),
            title: const Text('Nouvelle vente'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SalesScreen(user: widget.user),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text('Commander'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PlaceOrder(user: widget.user),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Inventaire'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InventoryScreen(user: widget.user),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historique'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderHistoryScreen(user: widget.user),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.business),
            title: const Text('Fournisseurs'),
            onTap: () {
              _showSuppliers();
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Paramètres'),
            onTap: () {
              _showSettings();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Déconnexion'),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTodayStat(String title, String value, IconData icon) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: PharmaColors.primaryLight,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(icon, color: PharmaColors.primary, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
    final orders = DemoData.getOrdersByPointOfSale(widget.user.franchiseId!).take(3).toList();
    
    if (orders.isEmpty) {
      return const Center(
        child: Text('Aucune commande récente'),
      );
    }
    
    return Column(
      children: orders.map((order) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getStatusColor(order.status),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                _getStatusIcon(order.status),
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              order.orderNumber,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${DateFormat('dd/MM/yyyy').format(order.orderDate)} • ${order.totalAmount.toStringAsFixed(2)} AR',
            ),
            trailing: Chip(
              label: Text(
                order.status.toUpperCase(),
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
              backgroundColor: _getStatusColor(order.status),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderHistoryScreen(user: widget.user),
                ),
              );
            },
          ),
        );
      }).toList(),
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

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifications'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.local_shipping, color: Colors.blue),
                title: Text('Livraison prévue aujourd\'hui'),
                subtitle: Text('Commande CMD-2024-003'),
              ),
              ListTile(
                leading: Icon(Icons.inventory, color: Colors.orange),
                title: Text('Stock faible'),
                subtitle: Text('3 produits en stock critique'),
              ),
              ListTile(
                leading: Icon(Icons.payment, color: Colors.green),
                title: Text('Paiement reçu'),
                subtitle: Text('Commande VENTE-2024-002'),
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

  void _showProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Nom complet'),
              subtitle: Text(widget.user.fullName),
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Email'),
              subtitle: Text(widget.user.email),
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Téléphone'),
              subtitle: Text(widget.user.phone),
            ),
            ListTile(
              leading: const Icon(Icons.store),
              title: const Text('Point de vente'),
              subtitle: const Text('Casablanca - Principal'),
            ),
          ],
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

  void _showSuppliers() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fournisseurs'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.business, color: Colors.blue),
                title: Text('Pharmacie Centrale'),
                subtitle: Text('Fournisseur principal'),
              ),
              ListTile(
                leading: Icon(Icons.business, color: Colors.green),
                title: Text('Médicaments Maroc'),
                subtitle: Text('Fournisseur secondaire'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PlaceOrder(user: widget.user),
                ),
              );
            },
            child: const Text('Commander'),
          ),
        ],
      ),
    );
  }

  void _showReports() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rapports'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.bar_chart),
                title: Text('Rapport des ventes'),
                subtitle: Text('Ventes quotidiennes et mensuelles'),
              ),
              ListTile(
                leading: Icon(Icons.inventory),
                title: Text('Rapport de stock'),
                subtitle: Text('Niveaux de stock et rotation'),
              ),
              ListTile(
                leading: Icon(Icons.attach_money),
                title: Text('Rapport financier'),
                subtitle: Text('Revenus et profits'),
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

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paramètres'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.print),
                title: Text('Imprimante'),
                subtitle: Text('Configurer l\'imprimante'),
              ),
              ListTile(
                leading: Icon(Icons.receipt),
                title: Text('Facturation'),
                subtitle: Text('Paramètres de facturation'),
              ),
              ListTile(
                leading: Icon(Icons.security),
                title: Text('Sécurité'),
                subtitle: Text('Permissions et accès'),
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
}