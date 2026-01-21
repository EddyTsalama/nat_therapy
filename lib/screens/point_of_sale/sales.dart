import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../data/demo_data.dart';
import '../../models/product.dart';
import '../../utils/colors.dart';

class SalesScreen extends StatefulWidget {
  final User user;

  const SalesScreen({super.key, required this.user});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  List<Product> _products = DemoData.products;
  List<Product> _filteredProducts = DemoData.products;
  final Map<int, int> _cart = {};
  double _totalAmount = 0.0;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerPhoneController = TextEditingController();
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _prescriptionController = TextEditingController();
  String _selectedPaymentMethod = 'Espèces';
  final List<String> _paymentMethods = ['Espèces', 'Carte bancaire', 'Chèque', 'Virement'];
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
               product.code.toLowerCase().contains(query) ||
               product.category.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _addToCart(Product product) {
    if (product.requiresPrescription && _prescriptionController.text.isEmpty) {
      _showPrescriptionRequiredDialog(product);
      return;
    }

    setState(() {
      final currentQuantity = _cart[product.id] ?? 0;
      // _cart[product.id] = currentQuantity + 1;
      _totalAmount += product.price;
    });
  }

  void _showPrescriptionRequiredDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ordonnance requise'),
        content: Text(
          '${product.name} nécessite une ordonnance médicale.\n'
          'Veuillez saisir le numéro de l\'ordonnance.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showPrescriptionInputDialog(product);
            },
            child: const Text('Saisir'),
          ),
        ],
      ),
    );
  }

  void _showPrescriptionInputDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Numéro d\'ordonnance'),
        content: TextField(
          controller: _prescriptionController,
          decoration: const InputDecoration(
            labelText: 'Numéro d\'ordonnance',
            hintText: 'Ex: ORD-2024-001',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_prescriptionController.text.isNotEmpty) {
                Navigator.pop(context);
                _addToCart(product);
              }
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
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

  void _updateQuantity(int productId, int newQuantity) {
    if (newQuantity <= 0) {
      _removeFromCart(productId);
      return;
    }

    setState(() {
      final product = _products.firstWhere((p) => p.id == productId);
      final oldQuantity = _cart[productId] ?? 0;
      _cart[productId] = newQuantity;
      _totalAmount += product.price * (newQuantity - oldQuantity);
    });
  }

  Widget _buildCartItem(Product product) {
    final quantity = _cart[product.id] ?? 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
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
            Text('${product.price.toStringAsFixed(2)} DH × $quantity'),
            Text(
              'Sous-total: ${(product.price * quantity).toStringAsFixed(2)} DH',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle, color: Colors.red),
              onPressed: () => _updateQuantity(product.id!, quantity - 1),
            ),
            Text(
              '$quantity',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: () => _updateQuantity(product.id!, quantity + 1),
            ),
          ],
        ),
      ),
    );
  }

  void _processSale() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le panier est vide'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Vérifier les médicaments sur ordonnance
    final prescriptionProducts = _cart.keys.where((productId) {
      final product = _products.firstWhere((p) => p.id == productId);
      return product.requiresPrescription;
    }).toList();

    if (prescriptionProducts.isNotEmpty && _prescriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les médicaments sur ordonnance nécessitent un numéro d\'ordonnance'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Générer un numéro de vente
    final saleNumber = 'VENTE-${DateFormat('yyyyMMdd').format(DateTime.now())}-${DateTime.now().millisecondsSinceEpoch % 1000}';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vente confirmée'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Numéro: $saleNumber'),
              Text('Date: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}'),
              if (_customerNameController.text.isNotEmpty)
                Text('Client: ${_customerNameController.text}'),
              Text('Mode de paiement: $_selectedPaymentMethod'),
              Text('Montant total: ${_totalAmount.toStringAsFixed(2)} DH'),
              const SizedBox(height: 16),
              const Text(
                'Articles:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ..._cart.keys.map((productId) {
                final product = _products.firstWhere((p) => p.id == productId);
                final quantity = _cart[productId]!;
                return Text('${product.name} × $quantity = ${(product.price * quantity).toStringAsFixed(2)} DH');
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearCart();
            },
            child: const Text('Imprimer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _clearCart();
            },
            child: const Text('Terminer'),
          ),
        ],
      ),
    );
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
      _totalAmount = 0.0;
      _customerNameController.clear();
      _customerPhoneController.clear();
      _doctorNameController.clear();
      _prescriptionController.clear();
      _selectedPaymentMethod = 'Espèces';
      _showCustomerInfo = false;
    });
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

          // Bouton informations client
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
              label: Text(_showCustomerInfo ? 'Masquer infos client' : 'Ajouter infos client'),
            ),
          ),

          // Informations client (optionnel)
          if (_showCustomerInfo)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Informations client',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _customerNameController,
                        decoration: const InputDecoration(
                          labelText: 'Nom du client',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _customerPhoneController,
                        decoration: const InputDecoration(
                          labelText: 'Téléphone',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _doctorNameController,
                        decoration: const InputDecoration(
                          labelText: 'Nom du médecin',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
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
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.9,
                    ),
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
                child: Column(
                  children: [
                    // Articles du panier
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[50],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Panier',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._cart.keys.map((productId) {
                            final product = _products.firstWhere((p) => p.id == productId);
                            return _buildCartItem(product);
                          }),
                        ],
                      ),
                    ),

                    // Paiement et total
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Paiement',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _paymentMethods.map((method) {
                              return ChoiceChip(
                                label: Text(method),
                                selected: _selectedPaymentMethod == method,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedPaymentMethod = method;
                                  });
                                },
                              );
                            }).toList(),
                          ),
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
                                '${_totalAmount.toStringAsFixed(2)} DH',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _processSale,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: PharmaColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text(
                                'Finaliser la vente',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: () => _addToCart(product),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: PharmaColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      product.requiresPrescription
                          ? Icons.medical_information
                          : Icons.medical_services,
                      color: PharmaColors.primary,
                      size: 24,
                    ),
                  ),
                  if (product.requiresPrescription)
                    Icon(
                      Icons.description,
                      color: Colors.red[300],
                      size: 16,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                product.code,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${product.price.toStringAsFixed(2)} DH',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const Spacer(),
              Align(
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: PharmaColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Ajouter',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _doctorNameController.dispose();
    _prescriptionController.dispose();
    super.dispose();
  }
}