import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/database_service.dart';
import '../widgets/product_card.dart';
import 'add_product_screen.dart';
import 'package:stock_manager/services/firebase_service.dart';


class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  String _searchQuery = '';
  String _selectedCategory = 'Tous';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final products = await _dbService.getAllProducts();
    setState(() {
      _products = products;
      _filteredProducts = products;
    });
  }

  void _filterProducts() {
    setState(() {
      _filteredProducts = _products.where((product) {
        final matchesSearch = product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                             product.category.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory = _selectedCategory == 'Tous' || product.category == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  List<String> _getCategories() {
    final categories = _products.map((p) => p.category).toSet().toList();
    categories.insert(0, 'Tous');
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('StockManager'),
        backgroundColor: Colors.blue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(18), // arrondi en bas
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.sync),
            onPressed: () async {
              // TODO: Synchroniser avec Firebase
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Synchronisation en cours...')),
              );

              try {
                // Lancer la synchronisation locale <-> Firebase
                await FirebaseService().syncWithFirebase();

                // Message de succès
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Synchronisation réussie ✅')),
                );
              } catch (e) {
                // Message d'erreur
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erreur de synchronisation ❌: $e')),
                );
              }
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un produit...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
                _filterProducts();
              },
            ),
          ),
          
          // Filtre par catégorie
          Container(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _getCategories().length,
              itemBuilder: (context, index) {
                final category = _getCategories()[index];
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                      _filterProducts();
                    },
                  ),
                );
              },
            ),
          ),
          
          // Liste des produits
          Expanded(
            child: _filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Aucun produit trouvé', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      return ProductCard(
                        product: _filteredProducts[index],
                        onTap: () {
                          // Navigation vers les détails du produit

                        },
                        onUpdate: _loadProducts,
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddProductScreen()),
          );
          _loadProducts();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
