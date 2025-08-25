import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:stock_manager/services/database_service.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Synchroniser un produit
  Future<void> syncProduct(Product product) async {
    try {
      String? imageUrl;
      
      // Upload de l'image si elle existe
      if (product.imagePath != null && product.imagePath!.isNotEmpty) {
        imageUrl = await _uploadImage(product.imagePath!, 'products/${product.id}');
      }

      final productData = product.toMap();
      if (imageUrl != null) {
        productData['imageUrl'] = imageUrl;
      }

      await _firestore
          .collection('products')
          .doc(product.id.toString())
          .set(productData);
    } catch (e) {
      print('Erreur lors de la synchronisation du produit: $e');
    }
  }

  // Synchroniser tous les produits
  Future<void> syncAllProducts(List<Product> products) async {
    for (Product product in products) {
      await syncProduct(product);
    }
  }

  // Synchroniser un mouvement de stock
  Future<void> syncStockMovement(StockMovement movement) async {
    try {
      await _firestore
          .collection('stock_movements')
          .add(movement.toMap());
    } catch (e) {
      print('Erreur lors de la synchronisation du mouvement: $e');
    }
  }

  // Upload d'image vers Firebase Storage
  Future<String> _uploadImage(String imagePath, String storagePath) async {
    File file = File(imagePath);
    TaskSnapshot snapshot = await _storage.ref().child(storagePath).putFile(file);
    return await snapshot.ref.getDownloadURL();
  }

  // Récupérer les produits depuis Firebase
  Future<List<Product>> getProductsFromFirebase() async {
    try {
      QuerySnapshot querySnapshot = await _firestore.collection('products').get();
      return querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = int.parse(doc.id);
        return Product.fromMap(data);
      }).toList();
    } catch (e) {
      print('Erreur lors de la récupération des produits: $e');
      return [];
    }
  }
  Future<void> enableAutoSync() async {
  // Écouter les changements en temps réel
  _firestore.collection('products').snapshots().listen((snapshot) {
    // Synchroniser avec la base locale
  });
}

// Synchronisation bidirectionnelle
Future<void> syncWithFirebase() async {
  try {
    // Envoyer les données locales
    final localProducts = await DatabaseService().getAllProducts();
    for (Product product in localProducts) {
      await syncProduct(product);
    }
    
    // Récupérer les données Firebase
    final firebaseProducts = await getProductsFromFirebase();
    for (Product product in firebaseProducts) {
      await DatabaseService().insertProduct(product);
    }
  } catch (e) {
    print('Erreur de synchronisation: $e');
  }
}


}
