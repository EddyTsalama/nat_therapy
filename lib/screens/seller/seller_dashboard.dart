import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../utils/colors.dart';
import 'make_sale.dart';
import 'sales_history.dart';

class SellerDashboard extends StatefulWidget {
  final User user;

  const SellerDashboard({super.key, required this.user});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard> {
  int _todaySales = 0;
  double _todayRevenue = 0.0;
  int _customersServed = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    // Données de démo
    setState(() {
      _todaySales = 5;
      _todayRevenue = 1250.0;
      _customersServed = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord - Vendeur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              _showNotifications();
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
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: PharmaColors.primary,
                  child: Text(
                    widget.user.fullName[0],
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour, ${widget.user.fullName}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Vendeur - Point de vente Casablanca',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Statistiques du jour
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Performance aujourd\'hui',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard('Ventes', '$_todaySales', Icons.shopping_cart),
                        _buildStatCard('Revenu', '${_todayRevenue.toStringAsFixed(2)} AR', Icons.attach_money),
                        _buildStatCard('Clients', '$_customersServed', Icons.people),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Actions principales
            const Text(
              'Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildActionCard(
                  'Nouvelle vente',
                  Icons.point_of_sale,
                  Colors.green,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MakeSale(user: widget.user),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  'Historique ventes',
                  Icons.history,
                  Colors.blue,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SalesHistoryScreen(user: widget.user),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  'Produits en stock',
                  Icons.inventory,
                  Colors.orange,
                  () {
                    _showInventory();
                  },
                ),
                _buildActionCard(
                  'Clients fréquents',
                  Icons.people,
                  Colors.purple,
                  () {
                    _showFrequentCustomers();
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Ventes récentes
            const Text(
              'Ventes récentes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildRecentSales(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MakeSale(user: widget.user),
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
                  child: Text(
                    widget.user.fullName[0],
                    style: const TextStyle(
                      fontSize: 24,
                      color: PharmaColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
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
                  builder: (context) => MakeSale(user: widget.user),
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
                  builder: (context) => SalesHistoryScreen(user: widget.user),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Inventaire'),
            onTap: () {
              _showInventory();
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

  Widget _buildStatCard(String title, String value, IconData icon) {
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
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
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

  Widget _buildRecentSales() {
    // Données de démo
    final sales = [
      {'number': 'VENTE-2024-001', 'amount': 450.0, 'time': '10:30'},
      {'number': 'VENTE-2024-002', 'amount': 325.0, 'time': '11:45'},
      {'number': 'VENTE-2024-003', 'amount': 280.0, 'time': '14:20'},
    ];
    
    return Column(
      children: sales.map((sale) {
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
            subtitle: Text('Aujourd\'hui à ${sale['time']}'),
            trailing: Text(
              '${(sale['amount'] as double).toStringAsFixed(2)} AR',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        );
      }).toList(),
    );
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
                leading: Icon(Icons.inventory, color: Colors.orange),
                title: Text('Stock faible'),
                subtitle: Text('2 produits en stock critique'),
              ),
              ListTile(
                leading: Icon(Icons.event, color: Colors.blue),
                title: Text('Promotion'),
                subtitle: Text('Nouvelle promotion disponible'),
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

  void _showInventory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Inventaire rapide'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.medical_services),
                title: Text('Paracétamol 500mg'),
                subtitle: Text('Stock: 150 unités'),
              ),
              ListTile(
                leading: Icon(Icons.medical_services),
                title: Text('Ibuprofène 400mg'),
                subtitle: Text('Stock: 85 unités'),
              ),
              ListTile(
                leading: Icon(Icons.medical_information),
                title: Text('Amoxicilline 1g'),
                subtitle: Text('Stock: 42 unités'),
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

  void _showFrequentCustomers() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clients fréquents'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.person),
                title: Text('M. Ahmed Touil'),
                subtitle: Text('5 achats ce mois'),
              ),
              ListTile(
                leading: Icon(Icons.person),
                title: Text('Mme. Fatima Benjelloun'),
                subtitle: Text('3 achats ce mois'),
              ),
              ListTile(
                leading: Icon(Icons.person),
                title: Text('M. Youssef Alami'),
                subtitle: Text('2 achats ce mois'),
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
                leading: Icon(Icons.receipt),
                title: Text('Paramètres de facture'),
                subtitle: Text('Configurer l\'impression'),
              ),
              ListTile(
                leading: Icon(Icons.notifications),
                title: Text('Notifications'),
                subtitle: Text('Gérer les alertes'),
              ),
              ListTile(
                leading: Icon(Icons.security),
                title: Text('Sécurité'),
                subtitle: Text('Changer mot de passe'),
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