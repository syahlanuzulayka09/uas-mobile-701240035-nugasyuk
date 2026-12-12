
import 'package:flutter/material.dart';

import '../models/place.dart';
import '../services/database_helper.dart';

class PlaceProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Place> _places = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Place> get places => _places;

  List<Place> get favoritePlaces =>
      _places.where((place) => place.isFavorite).toList();

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  
Future<void> loadPlaces() async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  try {
    await _database.seedInitialPlacesIfNeeded();
    _places = await _database.getAllPlaces();
  } catch (e) {
    _errorMessage = 'Gagal mengambil data: $e';
  }

  _isLoading = false;
  notifyListeners();
}


  Future<void> addPlace(Place place) async {
    try {
      await _database.insertPlace(place);
      await loadPlaces();
    } catch (e) {
      _errorMessage = 'Gagal menambahkan tempat: $e';
      notifyListeners();
    }
  }

  Future<void> updatePlace(Place place) async {
    try {
      await _database.updatePlace(place);
      await loadPlaces();
    } catch (e) {
      _errorMessage = 'Gagal mengubah tempat: $e';
      notifyListeners();
    }
  }

  Future<void> deletePlace(int id) async {
    try {
      await _database.deletePlace(id);
      await loadPlaces();
    } catch (e) {
      _errorMessage = 'Gagal menghapus tempat: $e';
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Place place) async {
    if (place.id == null) return;

    final updatedPlace = place.copyWith(
      isFavorite: !place.isFavorite,
    );

    await updatePlace(updatedPlace);
  }
}
