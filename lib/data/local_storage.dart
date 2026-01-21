import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/supplier.dart';
import '../models/franchise.dart';

class LocalStorage {
  static final LocalStorage _instance = LocalStorage._internal();
  factory LocalStorage() => _instance;
  LocalStorage._internal();

  static const String _usersFile = 'users.json';
  static const String _productsFile = 'products.json';
  static const String _ordersFile = 'orders.json';
  static const String _suppliersFile = 'suppliers.json';
  static const String _franchisesFile = 'franchises.json';

  // Données en mémoire
  final List<User> _users = [];
  final List<Product> _products = [];
  final List<Order> _orders = [];
  final List<Supplier> _suppliers = [];
  final List<Franchise> _franchises = [];

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Charger les données depuis les fichiers ou créer des données par défaut
      await _loadOrCreateData();
      _isInitialized = true;
      print('LocalStorage initialisé avec succès');
    } catch (e) {
      print('Erreur d\'initialisation: $e');
      // Créer des données par défaut en mémoire
      await _createDefaultData();
      _isInitialized = true;
    }
  }

  Future<void> _loadOrCreateData() async {
    final directory = await getApplicationDocumentsDirectory();
    
    // Essayer de charger les données existantes
    bool dataLoaded = false;
    
    try {
      final usersFile = File('${directory.path}/$_usersFile');
      if (await usersFile.exists()) {
        final content = await usersFile.readAsString();
        final List<dynamic> jsonList = json.decode(content);
        _users.clear();
        _users.addAll(jsonList.map((json) => User.fromMap(json)));
        dataLoaded = true;
      }
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
    }
    
    // Si pas de données existantes, créer des données par défaut
    if (!dataLoaded) {
      await _createDefaultData();
      await _saveData(directory);
    }
  }

  Future<void> _createDefaultData() async {
    print('Création des données par défaut...');
    
    // Créer un fournisseur par défaut
    final supplier = Supplier(
      id: 1,
      name: 'Pharmacie Centrale',
      address: '123 Rue des Médicaments',
      city: 'Casablanca',
      region: 'Casablanca-Settat',
      phone: '+212522123456',
      email: 'contact@pharmacie-centrale.ma',
      contactPerson: 'Dr. Ahmed Benali',
      licenseNumber: 'LIC-PHARMA-001',
      licenseExpiry: DateTime.now().add(const Duration(days: 365)),
      isActive: true,
      createdAt: DateTime.now(),
    );
    _suppliers.add(supplier);

    // Créer une franchise par défaut
    final franchise = Franchise(
      id: 1,
      name: 'Point de Vente Principal',
      region: 'Casablanca-Settat',
      address: '456 Avenue Mohammed V',
      city: 'Casablanca',
      phone: '+212522654321',
      email: 'pdv@pharmacie-centrale.ma',
      managerName: 'M. Karim El Fassi',
      contractStart: DateTime.now(),
      contractEnd: DateTime.now().add(const Duration(days: 365)),
      isActive: true,
      createdAt: DateTime.now(),
    );
    _franchises.add(franchise);

    // Créer des produits par défaut
    _products.addAll([
      Product(
        id: 1,
        name: 'Paracétamol 500mg',
        description: 'Antidouleur et antipyrétique',
        category: 'Médicament',
        code: 'MED-001',
        dosage: '500mg',
        form: 'Comprimé',
        price: 25.0,
        quantity: 1000,
        minStock: 100,
        supplierId: 1,
        requiresPrescription: false,
        expiryDate: DateTime.now().add(const Duration(days: 365)),
        createdAt: DateTime.now(),
      ),
      Product(
        id: 2,
        name: 'Ibuprofène 400mg',
        description: 'Anti-inflammatoire non stéroïdien',
        category: 'Médicament',
        code: 'MED-002',
        dosage: '400mg',
        form: 'Comprimé',
        price: 35.0,
        quantity: 800,
        minStock: 80,
        supplierId: 1,
        requiresPrescription: false,
        expiryDate: DateTime.now().add(const Duration(days: 300)),
        createdAt: DateTime.now(),
      ),
      Product(
        id: 3,
        name: 'Amoxicilline 1g',
        description: 'Antibiotique',
        category: 'Médicament',
        code: 'MED-003',
        dosage: '1g',
        form: 'Comprimé',
        price: 120.0,
        quantity: 500,
        minStock: 50,
        supplierId: 1,
        requiresPrescription: true,
        expiryDate: DateTime.now().add(const Duration(days: 400)),
        createdAt: DateTime.now(),
      ),
      Product(
        id: 4,
        name: 'Vitamine C 1000mg',
        description: 'Complément vitaminique',
        category: 'Complément alimentaire',
        code: 'VIT-001',
        dosage: '1000mg',
        form: 'Comprimé',
        price: 45.0,
        quantity: 1500,
        minStock: 150,
        supplierId: 1,
        requiresPrescription: false,
        expiryDate: DateTime.now().add(const Duration(days: 500)),
        createdAt: DateTime.now(),
      ),
      Product(
        id: 5,
        name: 'Masque chirurgical',
        description: 'Masque de protection',
        category: 'Consommable',
        code: 'CON-001',
        dosage: '',
        form: 'Boîte de 50',
        price: 75.0,
        quantity: 500,
        minStock: 50,
        supplierId: 1,
        requiresPrescription: false,
        expiryDate: DateTime.now().add(const Duration(days: 600)),
        createdAt: DateTime.now(),
      ),
    ]);

    // Créer des utilisateurs par défaut
    _users.addAll([
      User(
        id: 1,
        username: 'admin',
        password: 'admin123',
        role: 'supplier',
        fullName: 'Administrateur Fournisseur',
        email: 'admin@pharmacie-centrale.ma',
        phone: '+212600123456',
        supplierId: 1,
        createdAt: DateTime.now(),
      ),
      User(
        id: 2,
        username: 'pos',
        password: 'pos123',
        role: 'pos_manager',
        fullName: 'Gérant Point de Vente',
        email: 'pos@example.com',
        phone: '+212600654321',
        franchiseId: 1,
        createdAt: DateTime.now(),
      ),
      User(
        id: 3,
        username: 'vendeur',
        password: 'vendeur123',
        role: 'seller',
        fullName: 'Vendeur',
        email: 'vendeur@example.com',
        phone: '+212600987654',
        franchiseId: 1,
        createdAt: DateTime.now(),
      ),
    ]);

    // Créer des commandes par défaut
    _orders.addAll([
      Order(
        id: 1,
        orderNumber: 'CMD-2024-001',
        pointOfSaleId: 1,
        supplierId: 1,
        totalAmount: 15000.0,
        status: 'pending',
        orderDate: DateTime.now().subtract(const Duration(days: 1)),
        deliveryDate: DateTime.now().add(const Duration(days: 2)),
        deliveryAddress: '456 Avenue Mohammed V, Casablanca',
        notes: 'Livrer avant 14h',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Order(
        id: 2,
        orderNumber: 'CMD-2024-002',
        pointOfSaleId: 1,
        supplierId: 1,
        totalAmount: 8500.0,
        status: 'processing',
        orderDate: DateTime.now().subtract(const Duration(hours: 12)),
        deliveryDate: DateTime.now().add(const Duration(days: 3)),
        deliveryAddress: '123 Rue des Pharmaciens, Rabat',
        notes: 'Appeler avant livraison',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ]);
  }

  Future<void> _saveData(Directory directory) async {
    try {
      // Sauvegarder les utilisateurs
      final usersJson = _users.map((user) => user.toMap()).toList();
      final usersFile = File('${directory.path}/$_usersFile');
      await usersFile.writeAsString(json.encode(usersJson));

      // Sauvegarder les produits
      final productsJson = _products.map((product) => product.toMap()).toList();
      final productsFile = File('${directory.path}/$_productsFile');
      await productsFile.writeAsString(json.encode(productsJson));

      // Sauvegarder les commandes
      final ordersJson = _orders.map((order) => order.toMap()).toList();
      final ordersFile = File('${directory.path}/$_ordersFile');
      await ordersFile.writeAsString(json.encode(ordersJson));

      // Sauvegarder les fournisseurs
      final suppliersJson = _suppliers.map((supplier) => supplier.toMap()).toList();
      final suppliersFile = File('${directory.path}/$_suppliersFile');
      await suppliersFile.writeAsString(json.encode(suppliersJson));

      // Sauvegarder les franchises
      final franchisesJson = _franchises.map((franchise) => franchise.toMap()).toList();
      final franchisesFile = File('${directory.path}/$_franchisesFile');
      await franchisesFile.writeAsString(json.encode(franchisesJson));

      print('Données sauvegardées avec succès');
    } catch (e) {
      print('Erreur lors de la sauvegarde des données: $e');
    }
  }

  // Méthodes CRUD pour les utilisateurs
  Future<User?> authenticateUser(String username, String password) async {
    await initialize();
    
    try {
      return _users.firstWhere(
        (user) => user.username == username && user.password == password,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> addUser(User user) async {
    await initialize();
    
    // Générer un nouvel ID
    final newId = _users.isEmpty ? 1 : _users.map((u) => u.id).reduce((a, b) => a! > b! ? a : b)! + 1;
    _users.add(User(
      id: newId,
      username: user.username,
      password: user.password,
      role: user.role,
      fullName: user.fullName,
      email: user.email,
      phone: user.phone,
      franchiseId: user.franchiseId,
      supplierId: user.supplierId,
      createdAt: user.createdAt,
    ));
    
    await _saveCurrentData();
  }

  // Méthodes CRUD pour les produits
  Future<List<Product>> getProductsBySupplier(int supplierId) async {
    await initialize();
    return _products.where((p) => p.supplierId == supplierId).toList();
  }

  Future<List<Product>> getAllProducts() async {
    await initialize();
    return List.from(_products);
  }

  Future<void> addProduct(Product product) async {
    await initialize();
    
    final newId = _products.isEmpty ? 1 : _products.map((p) => p.id).reduce((a, b) => a! > b! ? a : b)! + 1;
    _products.add(Product(
      id: newId,
      name: product.name,
      description: product.description,
      category: product.category,
      code: product.code,
      dosage: product.dosage,
      form: product.form,
      price: product.price,
      quantity: product.quantity,
      minStock: product.minStock,
      supplierId: product.supplierId,
      requiresPrescription: product.requiresPrescription,
      expiryDate: product.expiryDate,
      createdAt: product.createdAt,
    ));
    
    await _saveCurrentData();
  }

  Future<void> updateProduct(Product updatedProduct) async {
    await initialize();
    
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      await _saveCurrentData();
    }
  }

  Future<void> deleteProduct(int productId) async {
    await initialize();
    
    _products.removeWhere((p) => p.id == productId);
    await _saveCurrentData();
  }

  // Méthodes CRUD pour les commandes
  Future<List<Order>> getOrdersBySupplier(int supplierId) async {
    await initialize();
    return _orders.where((o) => o.supplierId == supplierId).toList();
  }

  Future<List<Order>> getOrdersByPointOfSale(int pointOfSaleId) async {
    await initialize();
    return _orders.where((o) => o.pointOfSaleId == pointOfSaleId).toList();
  }

  Future<void> addOrder(Order order) async {
    await initialize();
    
    final newId = _orders.isEmpty ? 1 : _orders.map((o) => o.id).reduce((a, b) => a! > b! ? a : b)! + 1;
    _orders.add(Order(
      id: newId,
      orderNumber: order.orderNumber,
      pointOfSaleId: order.pointOfSaleId,
      supplierId: order.supplierId,
      totalAmount: order.totalAmount,
      status: order.status,
      orderDate: order.orderDate,
      deliveryDate: order.deliveryDate,
      deliveryAddress: order.deliveryAddress,
      notes: order.notes,
      createdAt: order.createdAt,
    ));
    
    await _saveCurrentData();
  }

  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    await initialize();
    
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      final order = _orders[index];
      _orders[index] = Order(
        id: order.id,
        orderNumber: order.orderNumber,
        pointOfSaleId: order.pointOfSaleId,
        supplierId: order.supplierId,
        totalAmount: order.totalAmount,
        status: newStatus,
        orderDate: order.orderDate,
        deliveryDate: order.deliveryDate,
        deliveryAddress: order.deliveryAddress,
        notes: order.notes,
        createdAt: order.createdAt,
      );
      
      await _saveCurrentData();
    }
  }

  // Méthodes CRUD pour les fournisseurs
  Future<List<Supplier>> getAllSuppliers() async {
    await initialize();
    return List.from(_suppliers);
  }

  Future<void> addSupplier(Supplier supplier) async {
    await initialize();
    
    final newId = _suppliers.isEmpty ? 1 : _suppliers.map((s) => s.id).reduce((a, b) => a! > b! ? a : b)! + 1;
    _suppliers.add(Supplier(
      id: newId,
      name: supplier.name,
      address: supplier.address,
      city: supplier.city,
      region: supplier.region,
      phone: supplier.phone,
      email: supplier.email,
      contactPerson: supplier.contactPerson,
      licenseNumber: supplier.licenseNumber,
      licenseExpiry: supplier.licenseExpiry,
      isActive: supplier.isActive,
      createdAt: supplier.createdAt,
    ));
    
    await _saveCurrentData();
  }

  // Méthodes CRUD pour les franchises
  Future<List<Franchise>> getAllFranchises() async {
    await initialize();
    return List.from(_franchises);
  }

  Future<void> addFranchise(Franchise franchise) async {
    await initialize();
    
    final newId = _franchises.isEmpty ? 1 : _franchises.map((f) => f.id).reduce((a, b) => a! > b! ? a : b)! + 1;
    _franchises.add(Franchise(
      id: newId,
      name: franchise.name,
      region: franchise.region,
      address: franchise.address,
      city: franchise.city,
      phone: franchise.phone,
      email: franchise.email,
      managerName: franchise.managerName,
      contractStart: franchise.contractStart,
      contractEnd: franchise.contractEnd,
      isActive: franchise.isActive,
      createdAt: franchise.createdAt,
    ));
    
    await _saveCurrentData();
  }

  // Méthode pour sauvegarder toutes les données
  Future<void> _saveCurrentData() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      await _saveData(directory);
    } catch (e) {
      print('Erreur lors de la sauvegarde: $e');
    }
  }

  // Méthode pour réinitialiser les données (pour le débogage)
  Future<void> resetData() async {
    _users.clear();
    _products.clear();
    _orders.clear();
    _suppliers.clear();
    _franchises.clear();
    
    await _createDefaultData();
    await _saveCurrentData();
  }
}