import 'package:flutter/material.dart';
import '../models/user.dart';
import 'supplier/supplier_dashboard.dart';
import 'point_of_sale/pos_dashboard.dart';
import 'seller/seller_dashboard.dart';

class DashboardScreen extends StatelessWidget {
  final User user;

  const DashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // Rediriger vers le dashboard approprié selon le rôle
    switch (user.role) {
      case 'supplier':
        return SupplierDashboard(user: user);
      case 'pos_manager':
        return PosDashboard(user: user);
      case 'seller':
        return SellerDashboard(user: user);
      default:
        return Scaffold(
          appBar: AppBar(
            title: const Text('Erreur'),
          ),
          body: const Center(
            child: Text('Rôle non reconnu'),
          ),
        );
    }
  }
}