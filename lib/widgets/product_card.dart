import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../screens/add_product_screen.dart';
import '../screens/stockmovement_screen.dart';
import '../services/database_service.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onUpdate;

  ProductCard({
    required this.product,
    this.onTap,
    this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');
    
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Image du produit
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                ),
                child: product.imagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(product.imagePath!),
                          fit: BoxFit.cover,
                        ),
                      )
                    : Icon(Icons.inventory, size: 40, color: Colors.grey),
              ),
              
              SizedBox(width: 16),
              
              // Informations du produit
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      product.category,
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.inventory_2, size: 16, color: Colors.blue),
                        SizedBox(width: 4),
                        Text(
                          '${product.quantity} unités',
                          style: TextStyle(
                            color: product.quantity <= 5 ? Colors.red : Colors.black,
                            fontWeight: product.quantity <= 5 ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      formatter.format(product.price),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Actions
              PopupMenuButton<String>(
                onSelected: (value) async {
                  switch (value) {
                    case 'edit':
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddProductScreen(product: product),
                        ),
                      );
                      if (onUpdate != null) onUpdate!();
                      break;
                    case 'stock':
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => StockMovementScreen(product: product),
                        ),
                      );
                      if (onUpdate != null) onUpdate!();
                      break;
                    case 'delete':
                      bool confirm = await showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Confirmer la suppression'),
                          content: Text('Êtes-vous sûr de vouloir supprimer ce produit ?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text('Annuler'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: Text('Supprimer'),
                            ),
                          ],
                        ),
                      ) ?? false;

                      if (confirm) {
                        try {
                          await DatabaseService().deleteProduct(product.id!); // supprime le produit
                          if (onUpdate != null) onUpdate!(); // met à jour l'UI si nécessaire
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Produit supprimé avec succès')),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Erreur lors de la suppression: $e')),
                          );
                        }
                      }
                      break;

                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Modifier'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'stock',
                    child: Row(
                      children: [
                        Icon(Icons.move_up),
                        SizedBox(width: 8),
                        Text('Gérer le stock'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete),
                        SizedBox(width: 8),
                        Text('Supprimer'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
