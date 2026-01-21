class AppConstants {
  // Rôles utilisateurs
  static const String roleSupplier = 'supplier';
  static const String rolePosManager = 'pos_manager';
  static const String roleSeller = 'seller';
  
  // Statuts des commandes
  static const String orderPending = 'pending';
  static const String orderProcessing = 'processing';
  static const String orderShipped = 'shipped';
  static const String orderDelivered = 'delivered';
  static const String orderCancelled = 'cancelled';
  
  // Catégories de produits
  static const List<String> productCategories = [
    'Médicament',
    'Matériel médical',
    'Consommable',
    'Produit d\'hygiène',
    'Complément alimentaire',
    'Autre'
  ];
  
  // Formes pharmaceutiques
  static const List<String> productForms = [
    'Comprimé',
    'Gélule',
    'Sirop',
    'Solution',
    'Injection',
    'Crème',
    'Pommade',
    'Suppositoire',
    'Spray',
    'Autre'
  ];
  
  // Méthodes de paiement
  static const List<String> paymentMethods = [
    'Espèces',
    'Carte bancaire',
    'Chèque',
    'Virement',
    'Autre'
  ];
  
  // Régions Maroc
  static const List<String> regions = [
    'Casablanca-Settat',
    'Rabat-Salé-Kénitra',
    'Fès-Meknès',
    'Marrakech-Safi',
    'Tanger-Tétouan-Al Hoceïma',
    'Oriental',
    'Souss-Massa',
    'Guelmim-Oued Noun',
    'Laâyoune-Sakia El Hamra',
    'Dakhla-Oued Ed-Dahab'
  ];
}