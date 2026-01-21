import '../models/user.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/supplier.dart';
import '../models/franchise.dart';

class DemoData {
  // Données statiques pour la démo
  static final List<User> users = [
    User(
      id: 1,
      username: 'admin',
      password: 'admin123',
      role: 'supplier',
      fullName: 'Dr. Lalao Veronique',
      email: 'admin@nat-therapy.mg',
      phone: '+212600123456',
      supplierId: 1,
      createdAt: DateTime.now(),
    ),
    User(
      id: 2,
      username: 'pos',
      password: 'pos123',
      role: 'pos_manager',
      fullName: 'Mme Cynthia',
      email: 'pos@nat-therapy.mg',
      phone: '+212600654321',
      franchiseId: 1,
      createdAt: DateTime.now(),
    ),
    User(
      id: 3,
      username: 'vendeur',
      password: 'vendeur123',
      role: 'seller',
      fullName: 'Mme. Iaiky',
      email: 'vendeur@nat-therapy.mg',
      phone: '+212600987654',
      franchiseId: 1,
      createdAt: DateTime.now(),
    ),
    User(
      id: 4,
      username: 'supplier2',
      password: 'supplier123',
      role: 'supplier',
      fullName: 'Mme Ilaina',
      email: 'hassan@nat-therapy.mg',
      phone: '+212600111222',
      supplierId: 2,
      createdAt: DateTime.now(),
    ),
  ];

  static final List<Supplier> suppliers = [
    Supplier(
      id: 1,
      name: 'Gileada Sante',
      address: '123 Rue des Médicaments',
      city: 'Antananarivo',
      region: 'Antananarivo',
      phone: '+212522123456',
      email: 'contact@pharmacie-centrale.ma',
      contactPerson: 'Dr. Onisandra',
      licenseNumber: 'LIC-PHARMA-001',
      licenseExpiry: DateTime.now().add(const Duration(days: 365)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
    Supplier(
      id: 2,
      name: 'Nat Therapy',
      address: 'Anosibe ',
      city: 'Antananarivo',
      region: 'Antananarivo',
      phone: '+212537222222',
      email: 'info@nat-therapy.mg',
      contactPerson: 'Mme Iaiky',
      licenseNumber: 'LIC-PHARMA-002',
      licenseExpiry: DateTime.now().add(const Duration(days: 180)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
    Supplier(
      id: 3,
      name: 'Santé Distribution',
      address: 'Behenky',
      city: 'Anatananarivo',
      region: 'Antananarivo',
      phone: '+212524333333',
      email: 'distribution@sante.ma',
      contactPerson: 'Mme. Samira',
      licenseNumber: 'LIC-PHARMA-003',
      licenseExpiry: DateTime.now().add(const Duration(days: 90)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
  ];

  static final List<Franchise> franchises = [
    Franchise(
      id: 1,
      name: 'Point de Vente Principal - Fianarantsoa',
      region: 'Fianarantsoa',
      address: 'Antarandolo',
      city: 'Fianarantsoa',
      phone: '+212522654321',
      email: 'pdv-fianarantsoa@nat-therapy.mg',
      managerName: 'M. Karim',
      contractStart: DateTime.now(),
      contractEnd: DateTime.now().add(const Duration(days: 365)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
    Franchise(
      id: 2,
      name: 'Pharmacie Behenjy Ville',
      region: 'Antananarivo',
      address: '123 Rue des Pharmaciens',
      city: 'Behenjy',
      phone: '+212537111111',
      email: 'pdv-behenjy@nat-therapy.mg',
      managerName: 'M. Bolida',
      contractStart: DateTime.now(),
      contractEnd: DateTime.now().add(const Duration(days: 300)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
  ];

  static final List<Product> products = [
    Product(
      id: 1,
      name: 'Paracétamol 500mg',
      description: 'Antidouleur et antipyrétique - Boîte de 20 comprimés',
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
      description: 'Anti-inflammatoire non stéroïdien - Boîte de 30 comprimés',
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
      description: 'Antibiotique - Boîte de 12 comprimés',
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
      description: 'Complément vitaminique - Boîte de 60 comprimés',
      category: 'Complément alimentaire',
      code: 'VIT-001',
      dosage: '1000mg',
      form: 'Comprimé',
      price: 85.0,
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
      description: 'Masque de protection 3 plis - Boîte de 50',
      category: 'Consommable',
      code: 'CON-001',
      dosage: '',
      form: 'Boîte',
      price: 75.0,
      quantity: 2000,
      minStock: 200,
      supplierId: 1,
      requiresPrescription: false,
      expiryDate: DateTime.now().add(const Duration(days: 600)),
      createdAt: DateTime.now(),
    ),
    Product(
      id: 6,
      name: 'Gel hydroalcoolique',
      description: 'Désinfectant pour les mains 500ml',
      category: 'Produit d\'hygiène',
      code: 'HYG-001',
      dosage: '500ml',
      form: 'Flacon',
      price: 45.0,
      quantity: 1200,
      minStock: 120,
      supplierId: 1,
      requiresPrescription: false,
      expiryDate: DateTime.now().add(const Duration(days: 550)),
      createdAt: DateTime.now(),
    ),
    Product(
      id: 7,
      name: 'Oméprazole 20mg',
      description: 'Anti-acide gastrique - Boîte de 28 gélules',
      category: 'Médicament',
      code: 'MED-004',
      dosage: '20mg',
      form: 'Gélule',
      price: 65.0,
      quantity: 700,
      minStock: 70,
      supplierId: 1,
      requiresPrescription: true,
      expiryDate: DateTime.now().add(const Duration(days: 350)),
      createdAt: DateTime.now(),
    ),
    Product(
      id: 8,
      name: 'Pansement stérile',
      description: 'Pansement adhésif 10x10cm - Boîte de 20',
      category: 'Matériel médical',
      code: 'MAT-001',
      dosage: '',
      form: 'Boîte',
      price: 32.0,
      quantity: 1800,
      minStock: 180,
      supplierId: 1,
      requiresPrescription: false,
      expiryDate: DateTime.now().add(const Duration(days: 700)),
      createdAt: DateTime.now(),
    ),
  ];

  static final List<Order> orders = [
    Order(
      id: 1,
      orderNumber: 'CMD-2024-001',
      pointOfSaleId: 1,
      supplierId: 1,
      totalAmount: 12500.0,
      status: 'pending',
      orderDate: DateTime.now().subtract(const Duration(days: 2)),
      deliveryDate: DateTime.now().add(const Duration(days: 2)),
      deliveryAddress: '456 Avenue Mohammed V, Casablanca',
      notes: 'Livrer avant 14h',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Order(
      id: 2,
      orderNumber: 'CMD-2024-002',
      pointOfSaleId: 2,
      supplierId: 1,
      totalAmount: 8500.0,
      status: 'processing',
      orderDate: DateTime.now().subtract(const Duration(days: 1)),
      deliveryDate: DateTime.now().add(const Duration(days: 3)),
      deliveryAddress: '123 Rue des Pharmaciens, Rabat',
      notes: 'Appeler avant livraison',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Order(
      id: 3,
      orderNumber: 'CMD-2024-003',
      pointOfSaleId: 1,
      supplierId: 1,
      totalAmount: 22000.0,
      status: 'shipped',
      orderDate: DateTime.now().subtract(const Duration(days: 3)),
      deliveryDate: DateTime.now().add(const Duration(days: 1)),
      deliveryAddress: '456 Avenue Mohammed V, Casablanca',
      notes: 'Fragile',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Order(
      id: 4,
      orderNumber: 'CMD-2024-004',
      pointOfSaleId: 2,
      supplierId: 1,
      totalAmount: 15000.0,
      status: 'delivered',
      orderDate: DateTime.now().subtract(const Duration(days: 5)),
      deliveryDate: DateTime.now().subtract(const Duration(days: 1)),
      deliveryAddress: '123 Rue des Pharmaciens, Rabat',
      notes: 'Signaler à la réception',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  static final List<Map<String, dynamic>> sales = [
    {
      'id': 1,
      'saleNumber': 'VENTE-2024-001',
      'franchiseId': 1,
      'sellerId': 3,
      'totalAmount': 450.0,
      'saleDate': DateTime.now().subtract(const Duration(hours: 2)),
      'paymentMethod': 'Espèces',
      'customerName': 'M. Ahmed Touil',
      'customerPhone': '+212611223344',
      'items': [
        {'productId': 1, 'quantity': 2, 'unitPrice': 25.0},
        {'productId': 5, 'quantity': 1, 'unitPrice': 75.0},
        {'productId': 6, 'quantity': 3, 'unitPrice': 45.0},
      ],
    },
    {
      'id': 2,
      'saleNumber': 'VENTE-2024-002',
      'franchiseId': 1,
      'sellerId': 3,
      'totalAmount': 325.0,
      'saleDate': DateTime.now().subtract(const Duration(hours: 5)),
      'paymentMethod': 'Carte bancaire',
      'customerName': 'Mme. Fatima Benjelloun',
      'customerPhone': '+212622334455',
      'items': [
        {'productId': 2, 'quantity': 3, 'unitPrice': 35.0},
        {'productId': 4, 'quantity': 1, 'unitPrice': 85.0},
        {'productId': 8, 'quantity': 2, 'unitPrice': 32.0},
      ],
    },
  ];

  // Méthodes d'accès aux données
  static User? authenticateUser(String username, String password) {
    return users.firstWhere(
      (user) => user.username == username && user.password == password,
      orElse: () => throw Exception('Utilisateur non trouvé'),
    );
  }

  static List<Product> getProductsBySupplier(int supplierId) {
    return products.where((p) => p.supplierId == supplierId).toList();
  }

  static List<Order> getOrdersBySupplier(int supplierId) {
    return orders.where((o) => o.supplierId == supplierId).toList();
  }

  static List<Order> getOrdersByPointOfSale(int pointOfSaleId) {
    return orders.where((o) => o.pointOfSaleId == pointOfSaleId).toList();
  }

  static List<Supplier> getOtherSuppliers(int currentSupplierId) {
    return suppliers.where((s) => s.id != currentSupplierId).toList();
  }

  static Franchise? getFranchiseById(int id) {
    try {
      return franchises.firstWhere((f) => f.id == id);
    } catch (e) {
      return null;
    }
  }

  static Product? getProductById(int id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  static Supplier? getSupplierById(int id) {
    try {
      return suppliers.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }
}