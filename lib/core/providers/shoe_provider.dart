import 'package:flutter/foundation.dart';
import '../models/shoe_model.dart';
import '../services/shoe_service.dart';

enum ShoeStatus { initial, loading, success, error }

class ShoeProvider extends ChangeNotifier {
  final ShoeService _shoeService = ShoeService();

  ShoeStatus _status = ShoeStatus.initial;
  ShoeStatus get status => _status;

  List<ShoeModel> _shoes = [];
  List<ShoeModel> get shoes => _shoes;

  List<ShoeModel> get favoriteShoes => _shoes.where((s) => s.isFavorite).toList();

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  ShoeModel? _selectedShoe;
  ShoeModel? get selectedShoe => _selectedShoe;

  // Category Filtering
  String _selectedCategory = 'all';
  String get selectedCategory => _selectedCategory;

  List<ShoeModel> get filteredShoes {
    if (_selectedCategory == 'all') {
      return _shoes;
    }
    return _shoes.where((shoe) => shoe.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Search Logic
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<ShoeModel> get searchedShoes {
    if (_searchQuery.isEmpty) {
      return [];
    }
    return _shoes.where((shoe) {
      final query = _searchQuery.toLowerCase();
      final name = shoe.name.toLowerCase();
      final category = shoe.category.toLowerCase();
      return name.contains(query) || category.contains(query);
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchShoes() async {
    _status = ShoeStatus.loading;
    notifyListeners();

    try {
      _shoes = await _shoeService.getShoes();
      _status = ShoeStatus.success;
    } catch (e) {
      _status = ShoeStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> fetchShoeById(String id) async {
    _status = ShoeStatus.loading;
    notifyListeners();

    try {
      _selectedShoe = await _shoeService.getShoeById(id);
      _status = ShoeStatus.success;
    } catch (e) {
      _status = ShoeStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _shoes.indexWhere((element) => element.id == id);
    if (index != -1) {
      final currentShoe = _shoes[index];
      final newShoe = currentShoe.copyWith(isFavorite: !currentShoe.isFavorite);
      _shoes[index] = newShoe;
      
      // Update selectedShoe if it matches
      if (_selectedShoe != null && _selectedShoe!.id == id) {
        _selectedShoe = newShoe;
      }
      
      notifyListeners();
    }
  }
}
