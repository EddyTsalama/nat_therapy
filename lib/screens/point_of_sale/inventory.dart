import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../data/demo_data.dart';
import '../../models/product.dart';
import '../../utils/colors.dart';
import '../point_of_sale/place_order.dart';

class InventoryScreen extends StatefulWidget {
  final User user;

  const InventoryScreen({super.key, required this.user});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  String _selectedFilter = 'Tous';
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filters = ['Tous', 'Stock faible', 'Expiration proche', 'Sur ordonnance'];

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _searchController.addListener(_filterProducts);
  }

  void _loadProducts() {
    setState(() {
      _products = DemoData.products;
      _filteredProducts = _products;
    });
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _products.where((product) {
        final matchesSearch = product.name.toLowerCase().contains(query) ||
            product.code.toLowerCase().contains(query);
        
        bool matchesFilter = true;
        switch (_selectedFilter) {
          case 'Stock faible':
            matchesFilter = product.quantity <= product.minStock * 1.5;
            break;
          case 'Expiration proche':
            final daysToExpiry = product.expiryDate.difference(DateTime.now()).inDays;
            matchesFilter = daysToExpiry <= 30;
            break;
          case 'Sur ordonnance':
            matchesFilter = product.requiresPrescription;
            break;
        }
        
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  Widget _buildProductCard(Product product) {
    final daysToExpiry = product.expiryDate.difference(DateTime.now()).inDays;
    final isLowStock = product.quantity <= product.minStock * 1.5;
    final isExpiringSoon = daysToExpiry <= 30;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: PharmaColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            product.requiresPrescription
                ? Icons.medical_information
                : Icons.medical_services,
            color: PharmaColors.primary,
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${product.code} • ${product.category}'),
            const SizedBox(height: 4),
            Row(
              children: [
                if (isLowStock)
                  Chip(
                    label: const Text(
                      'STOCK FAIBLE',
                      style: TextStyle(fontSize: 10, color: Colors.white),
                    ),
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                if (isExpiringSoon)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Chip(
                      label: const Text(
                        'EXPIRATION',
                        style: TextStyle(fontSize: 10, color: Colors.white),
                      ),
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                if (product.requiresPrescription)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Chip(
                      label: const Text(
                        'ORDONNANCE',
                        style: TextStyle(fontSize: 10, color: Colors.white),
                      ),
                      backgroundColor: Colors.purple,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${product.quantity} unités',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isLowStock ? Colors.orange : Colors.green,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Min: ${product.minStock}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              DateFormat('MM/yyyy').format(product.expiryDate),
              style: TextStyle(
                fontSize: 12,
                color: isExpiringSoon ? Colors.red : Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: () {
          _showProductDetails(product);
        },
      ),
    );
  }

  void _showProductDetails(Product product) {
    final daysToExpiry = product.expiryDate.difference(DateTime.now()).inDays;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Code', product.code),
              _buildDetailRow('Catégorie', product.category),
              _buildDetailRow('Forme', '${product.form} ${product.dosage}'),
              _buildDetailRow('Prix', '${product.price.toStringAsFixed(2)} AR'),
              _buildDetailRow('Quantité actuelle', '${product.quantity} unités'),
              _buildDetailRow('Stock minimum', '${product.minStock} unités'),
              _buildDetailRow(
                'Statut stock',
                product.quantity <= product.minStock ? 'CRITIQUE' : 
                product.quantity <= product.minStock * 1.5 ? 'FAIBLE' : 'NORMAL',
                color: product.quantity <= product.minStock ? Colors.red : 
                       product.quantity <= product.minStock * 1.5 ? Colors.orange : Colors.green,
              ),
              _buildDetailRow('Ordonnance requise', product.requiresPrescription ? 'OUI' : 'NON'),
              _buildDetailRow('Date d\'expiration', DateFormat('dd/MM/yyyy').format(product.expiryDate)),
              _buildDetailRow(
                'Jours avant expiration',
                '$daysToExpiry jours',
                color: daysToExpiry <= 30 ? Colors.red : 
                       daysToExpiry <= 90 ? Colors.orange : Colors.green,
              ),
              const SizedBox(height: 16),
              Text(
                'Description:',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700]),
              ),
              const SizedBox(height: 4),
              Text(product.description ?? 'Aucune description'),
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
              _showAdjustStockDialog(product);
            },
            child: const Text('Ajuster stock'),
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
            width: 120,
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

  void _showAdjustStockDialog(Product product) {
    final quantityController = TextEditingController(text: product.quantity.toString());
    final minStockController = TextEditingController(text: product.minStock.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajuster ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: 'Nouvelle quantité',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minStockController,
              decoration: const InputDecoration(
                labelText: 'Nouveau stock minimum',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Stock ajusté avec succès'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
              _loadProducts();
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaire'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              _showInventoryReport();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres et recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Rechercher un produit',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _filterProducts();
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = filter;
                              _filterProducts();
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          
          // Statistiques rapides
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInventoryStat(
                  'Total produits',
                  _products.length.toString(),
                  Icons.inventory,
                  PharmaColors.primary,
                ),
                _buildInventoryStat(
                  'Stock faible',
                  _products.where((p) => p.quantity <= p.minStock * 1.5).length.toString(),
                  Icons.warning,
                  Colors.orange,
                ),
                _buildInventoryStat(
                  'Expirent bientôt',
                  _products.where((p) => p.expiryDate.difference(DateTime.now()).inDays <= 30).length.toString(),
                  Icons.timer,
                  Colors.red,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Liste des produits
          Expanded(
            child: _filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Aucun produit trouvé',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return _buildProductCard(product);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showQuickAddDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildInventoryStat(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showInventoryReport() {
    final lowStockCount = _products.where((p) => p.quantity <= p.minStock * 1.5).length;
    final expiringSoonCount = _products.where((p) => p.expiryDate.difference(DateTime.now()).inDays <= 30).length;
    final totalValue = _products.fold(0.0, (sum, product) => sum + (product.price * product.quantity));
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rapport d\'inventaire'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Résumé de l\'inventaire',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              _buildReportRow('Total produits', _products.length.toString()),
              _buildReportRow('Valeur totale', '${totalValue.toStringAsFixed(2)} AR'),
              _buildReportRow('Produits en stock faible', lowStockCount.toString()),
              _buildReportRow('Produits expirant bientôt', expiringSoonCount.toString()),
              const SizedBox(height: 16),
              const Text(
                'Recommandations:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              if (lowStockCount > 0)
                const Text('• Passer des commandes pour les produits en stock faible'),
              if (expiringSoonCount > 0)
                const Text('• Vérifier les dates d\'expiration'),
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

  Widget _buildReportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showQuickAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajout rapide'),
        content: const Text('Cette fonctionnalité permet d\'ajouter rapidement un produit à l\'inventaire.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Produit ajouté avec succès'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}