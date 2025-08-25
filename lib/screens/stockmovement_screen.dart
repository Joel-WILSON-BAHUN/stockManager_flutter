import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';
import '../services/database_service.dart';

class StockMovementScreen extends StatefulWidget {
  final Product product;

  StockMovementScreen({required this.product});

  @override
  _StockMovementScreenState createState() => _StockMovementScreenState();
}

class _StockMovementScreenState extends State<StockMovementScreen> {
  final DatabaseService _dbService = DatabaseService();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  MovementType _selectedType = MovementType.entry;
  List<StockMovement> _movements = [];
  Product? _currentProduct;

  @override
  void initState() {
    super.initState();
    _currentProduct = widget.product;
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    final movements = await _dbService.getProductMovements(widget.product.id!);
    setState(() {
      _movements = movements;
    });
  }

  Future<void> _updateStock() async {
    if (_quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez entrer une quantité')),
      );
      return;
    }

    final quantity = int.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez entrer une quantité valide')),
      );
      return;
    }

    int newQuantity;
    if (_selectedType == MovementType.entry) {
      newQuantity = _currentProduct!.quantity + quantity;
    } else {
      newQuantity = _currentProduct!.quantity - quantity;
      if (newQuantity < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stock insuffisant')),
        );
        return;
      }
    }

    try {
      await _dbService.updateStock(
        _currentProduct!.id!,
        newQuantity,
        _selectedType,
        _descriptionController.text.isEmpty 
          ? (_selectedType == MovementType.entry ? 'Entrée de stock' : 'Sortie de stock')
          : _descriptionController.text,
      );

      // Recharger le produit mis à jour
      final updatedProduct = await _dbService.getProduct(_currentProduct!.id!);
      setState(() {
        _currentProduct = updatedProduct;
        _quantityController.clear();
        _descriptionController.clear();
      });

      await _loadMovements();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stock mis à jour avec succès')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la mise à jour')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion du Stock'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // Informations du produit
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentProduct?.name ?? '',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text('Stock actuel: ${_currentProduct?.quantity ?? 0} unités'),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: (_currentProduct?.quantity ?? 0) <= 5 ? Colors.red : Colors.green,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    (_currentProduct?.quantity ?? 0) <= 5 ? 'Stock faible' : 'Stock OK',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Formulaire de mise à jour
          Container(
            padding: EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mettre à jour le stock',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    
                    // Type de mouvement
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<MovementType>(
                            title: Text('Entrée'),
                            value: MovementType.entry,
                            groupValue: _selectedType,
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value!;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<MovementType>(
                            title: Text('Sortie'),
                            value: MovementType.exit,
                            groupValue: _selectedType,
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Quantité
                    TextField(
                      controller: _quantityController,
                      decoration: InputDecoration(
                        labelText: 'Quantité',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Description
                    TextField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description (optionnel)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Bouton de mise à jour
                    ElevatedButton(
                      onPressed: _updateStock,
                      child: Text('Mettre à jour le stock'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Historique des mouvements
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Historique des mouvements',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Expanded(
                    child: _movements.isEmpty
                        ? Center(
                            child: Text('Aucun mouvement enregistré'),
                          )
                        : ListView.builder(
                            itemCount: _movements.length,
                            itemBuilder: (context, index) {
                              final movement = _movements[index];
                              return Card(
                                child: ListTile(
                                  leading: Icon(
                                    movement.type == MovementType.entry
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    color: movement.type == MovementType.entry
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                  title: Text(movement.description),
                                  subtitle: Text(
                                    '${movement.type == MovementType.entry ? '+' : '-'}${movement.quantity} unités\n'
                                    '${_formatDate(movement.createdAt)}',
                                  ),
                                  isThreeLine: true,
                                ),
                              );
                            },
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
