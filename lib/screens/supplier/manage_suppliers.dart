import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../data/demo_data.dart';
import '../../models/supplier.dart';

class ManageSuppliers extends StatefulWidget {
  final User user;

  const ManageSuppliers({super.key, required this.user});

  @override
  State<ManageSuppliers> createState() => _ManageSuppliersState();
}

class _ManageSuppliersState extends State<ManageSuppliers> {
  List<Supplier> _suppliers = [];
  List<Supplier> _filteredSuppliers = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
    _searchController.addListener(_filterSuppliers);
  }

  void _loadSuppliers() {
    setState(() {
      _suppliers = DemoData.getOtherSuppliers(widget.user.supplierId!);
      _filteredSuppliers = _suppliers;
    });
  }

  void _filterSuppliers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSuppliers = _suppliers.where((supplier) {
        return supplier.name.toLowerCase().contains(query) ||
               supplier.city.toLowerCase().contains(query) ||
               supplier.region.toLowerCase().contains(query) ||
               supplier.contactPerson.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _showSupplierDetails(Supplier supplier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(supplier.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Contact', supplier.contactPerson),
              _buildDetailRow('Téléphone', supplier.phone),
              _buildDetailRow('Email', supplier.email),
              _buildDetailRow('Adresse', '${supplier.address}, ${supplier.city}'),
              _buildDetailRow('Région', supplier.region),
              _buildDetailRow('Numéro de licence', supplier.licenseNumber),
              _buildDetailRow(
                'Licence expire le',
                DateFormat('dd/MM/yyyy').format(supplier.licenseExpiry),
              ),
              _buildDetailRow(
                'Statut',
                supplier.isActive ? 'Actif' : 'Inactif',
                color: supplier.isActive ? Colors.green : Colors.red,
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
              _showOrderToSupplierDialog(supplier);
            },
            child: const Text('Commander'),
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

  void _showOrderToSupplierDialog(Supplier supplier) {
    final List<Map<String, dynamic>> cartItems = [];
    double totalAmount = 0.0;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Commander à ${supplier.name}'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Liste des produits disponibles (simulée)
                  const Text(
                    'Produits disponibles:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildProductItem('Médicament générique A', 45.0, cartItems, setState),
                  _buildProductItem('Médicament générique B', 65.0, cartItems, setState),
                  _buildProductItem('Matériel médical C', 120.0, cartItems, setState),
                  const SizedBox(height: 16),
                  Divider(color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  
                  // Panier
                  const Text(
                    'Panier:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...cartItems.map((item) {
                    return ListTile(
                      dense: true,
                      title: Text(item['name']),
                      subtitle: Text('${item['quantity']} × ${item['price'].toStringAsFixed(2)} AR'),
                      trailing: Text('${(item['quantity'] * item['price']).toStringAsFixed(2)} AR'),
                    );
                  }).toList(),
                  
                  if (cartItems.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Divider(color: Colors.grey[300]),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${_calculateTotal(cartItems).toStringAsFixed(2)} AR',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: cartItems.isEmpty
                    ? null
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Commande envoyée à ${supplier.name}'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.pop(context);
                      },
                child: const Text('Confirmer la commande'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductItem(String name, double price, List<Map<String, dynamic>> cartItems, StateSetter setState) {
    final itemInCart = cartItems.firstWhere(
      (item) => item['name'] == name,
      orElse: () => {'quantity': 0},
    );
    final quantity = itemInCart['quantity'] ?? 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(name),
        subtitle: Text('${price.toStringAsFixed(2)} AR'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle, color: Colors.red),
              onPressed: quantity > 0
                  ? () {
                      setState(() {
                        final index = cartItems.indexWhere((item) => item['name'] == name);
                        if (index != -1) {
                          if (cartItems[index]['quantity'] > 1) {
                            cartItems[index]['quantity']--;
                          } else {
                            cartItems.removeAt(index);
                          }
                        }
                      });
                    }
                  : null,
            ),
            Text(
              quantity > 0 ? '$quantity' : '0',
              style: const TextStyle(fontSize: 16),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: () {
                setState(() {
                  final index = cartItems.indexWhere((item) => item['name'] == name);
                  if (index != -1) {
                    cartItems[index]['quantity']++;
                  } else {
                    cartItems.add({
                      'name': name,
                      'price': price,
                      'quantity': 1,
                    });
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  double _calculateTotal(List<Map<String, dynamic>> cartItems) {
    return cartItems.fold(0.0, (sum, item) {
      return sum + (item['price'] * item['quantity']);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des fournisseurs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business),
            onPressed: () {
              _showAddSupplierDialog();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Rechercher un fournisseur',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterSuppliers();
                        },
                      )
                    : null,
              ),
            ),
          ),
          
          // Liste des fournisseurs
          Expanded(
            child: _filteredSuppliers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.business,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Aucun fournisseur trouvé',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredSuppliers.length,
                    itemBuilder: (context, index) {
                      final supplier = _filteredSuppliers[index];
                      return _buildSupplierCard(supplier);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierCard(Supplier supplier) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: supplier.isActive ? Colors.green[100] : Colors.red[100],
          child: Icon(
            Icons.business,
            color: supplier.isActive ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          supplier.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${supplier.city} - ${supplier.region}'),
            Text(supplier.contactPerson),
            Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: supplier.isActive ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  supplier.isActive ? 'Actif' : 'Inactif',
                  style: TextStyle(
                    color: supplier.isActive ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _showSupplierDetails(supplier),
      ),
    );
  }

  void _showAddSupplierDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un fournisseur'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: 'Nom du fournisseur'),
              ),
              SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(labelText: 'Contact'),
              ),
              SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(labelText: 'Téléphone'),
              ),
              SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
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
                  content: Text('Fournisseur ajouté avec succès'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
              _loadSuppliers();
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}