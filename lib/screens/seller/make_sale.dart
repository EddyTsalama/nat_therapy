import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../data/demo_data.dart';
import '../../models/product.dart';
import '../../utils/colors.dart';

class MakeSale extends StatefulWidget {
  final User user;

  const MakeSale({super.key, required this.user});

  @override
  State<MakeSale> createState() => _MakeSaleState();
}

class _MakeSaleState extends State<MakeSale> {
  List<Product> _products = DemoData.products;
  List<Product> _filteredProducts = DemoData.products;
  final Map<int, int> _cart = {};
  double _totalAmount = 0.0;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customerController = TextEditingController();
  String _selectedPaymentMethod = 'Espèces';
  bool _showCustomerInfo = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterProducts);
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _products.where((product) {
        return product.name.toLowerCase().contains(query) ||
               product.code.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _addToCart(Product product) {
    setState(() {
      final currentQuantity = _cart[product.id] ?? 0;
      // _cart[product.id] = currentQuantity + 1;
      _totalAmount += product.price;
    });
  }

  void _removeFromCart(int productId) {
    setState(() {
      if (_cart.containsKey(productId)) {
        final product = _products.firstWhere((p) => p.id == productId);
        final quantity = _cart[productId]!;
        _totalAmount -= product.price * quantity;
        _cart.remove(productId);
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
      _totalAmount = 0.0;
      _customerController.clear();
      _selectedPaymentMethod = 'Espèces';
      _showCustomerInfo = false;
    });
  }

  void _completeSale() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le panier est vide'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final saleNumber = 'VENTE-${DateFormat('yyyyMMdd').format(DateTime.now())}-${DateTime.now().millisecondsSinceEpoch % 1000}';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vente complétée'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Montant: ${_totalAmount.toStringAsFixed(2)} AR',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mode de paiement: $_selectedPaymentMethod',
              style: const TextStyle(fontSize: 14),
            ),
            if (_customerController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Client: ${_customerController.text}',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _clearCart();
            },
            child: const Text('Nouvelle vente'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(int productId, int quantity) {
    final product = _products.firstWhere((p) => p.id == productId);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.shopping_cart,
            color: Colors.green,
          ),
        ),
        title: Text(product.name),
        subtitle: Text('${product.price.toStringAsFixed(2)} AR × $quantity'),
        trailing: IconButton(
          icon: const Icon(Icons.remove_circle, color: Colors.red),
          onPressed: () => _removeFromCart(productId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle vente'),
        actions: [
          if (_cart.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clearCart,
              tooltip: 'Vider le panier',
            ),
        ],
      ),
      body: Column(
        children: [
          // Recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Rechercher un produit',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Bouton client
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _showCustomerInfo = !_showCustomerInfo;
                });
              },
              icon: Icon(
                _showCustomerInfo ? Icons.visibility_off : Icons.visibility,
              ),
              label: Text(_showCustomerInfo ? 'Masquer client' : 'Ajouter client'),
            ),
          ),

          // Informations client
          if (_showCustomerInfo)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _customerController,
                decoration: const InputDecoration(
                  labelText: 'Nom du client (optionnel)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),

          // Liste des produits
          Expanded(
            child: _filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.medical_services,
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

          // Panier et paiement
          if (_cart.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Panier
                      const Text(
                        'Panier',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._cart.keys.map((productId) {
                        return _buildCartItem(productId, _cart[productId]!);
                      }),

                      // Total et paiement
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${_totalAmount.toStringAsFixed(2)} AR',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Mode de paiement
                      const Text(
                        'Mode de paiement:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedPaymentMethod = 'Espèces';
                                });
                                _completeSale();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _selectedPaymentMethod == 'Espèces'
                                    ? Colors.blue
                                    : Colors.blue[100],
                              ),
                              child: const Text('Espèces'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedPaymentMethod = 'Carte';
                                });
                                _completeSale();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _selectedPaymentMethod == 'Carte'
                                    ? Colors.green
                                    : Colors.green[100],
                              ),
                              child: const Text('Carte'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: PharmaColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.medical_services,
            color: PharmaColors.primary,
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${product.price.toStringAsFixed(2)} AR'),
        trailing: ElevatedButton(
          onPressed: () => _addToCart(product),
          style: ElevatedButton.styleFrom(
            backgroundColor: PharmaColors.primary,
          ),
          child: const Text('Ajouter'),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customerController.dispose();
    super.dispose();
  }
}