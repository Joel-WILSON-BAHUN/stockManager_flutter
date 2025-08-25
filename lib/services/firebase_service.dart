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
      // 🔥 Sauvegarde Firestore uniquement, sans image
      await _firestore.collection('products').doc(product.id.toString()).set({
        'name': product.name,
        'quantity': product.quantity,
        'price': product.price,
        'imageUrl': product.imagePath, // tu peux laisser null ou garder l'URL si elle existe déjà
      }, SetOptions(merge: true));

      print("✅ Produit synchronisé : ${product.name}");
    } catch (e) {
      print("❌ Erreur lors de la synchronisation du produit ${product.name} : $e");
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
    final file = File(imagePath);
    if (!file.existsSync()) {
      throw Exception("Image locale introuvable : $imagePath");
    }

    try {
      final ref = _storage.ref().child(storagePath);
      final uploadTask = ref.putFile(file);

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      return url;
    } catch (e) {
      print('Erreur upload image: $e');
      rethrow;
    }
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
