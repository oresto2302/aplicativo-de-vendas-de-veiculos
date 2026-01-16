import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';
import 'veiculo_model.dart';

class FavoritesProvider with ChangeNotifier {
  final AuthService? _auth;
  List<Vehicle> _favorites = [];

  List<Vehicle> get favorites => _favorites;

  FavoritesProvider(this._auth) {
    // Adiciona um "ouvinte" ao AuthService para reagir a login/logout.
    _auth?.addListener(_onAuthChanged);
    // Executa a verificação inicial para o caso de o app já começar logado.
    _onAuthChanged();
  }

  @override
  void dispose() {
    // Remove o "ouvinte" para evitar vazamentos de memória.
    _auth?.removeListener(_onAuthChanged);
    super.dispose();
  }

  // Método chamado sempre que o status de autenticação muda.
  void _onAuthChanged() {
    if (_auth?.isLoggedIn == true) {
      // Se um usuário está logado, carrega seus favoritos.
      print("Usuário logado: ${_auth!.username}. Carregando favoritos.");
      _loadFavorites();
    } else {
      // Se não há usuário, limpa a lista de favoritos.
      print("Nenhum usuário logado. Limpando favoritos.");
      _favorites = [];
      notifyListeners();
    }
  }

  // A chave para salvar no SharedPreferences agora é única para cada usuário.
  String get _favoritesKey => 'favorites_${_auth?.username}';

  Future<void> _loadFavorites() async {
    if (_auth?.isLoggedIn != true) return;

    final prefs = await SharedPreferences.getInstance();
    final favoritesString = prefs.getString(_favoritesKey);

    if (favoritesString != null) {
      try {
        final List<dynamic> json = jsonDecode(favoritesString);
        // Recria a lista de veículos a partir do JSON salvo.
        _favorites = json.map((item) => Vehicle.fromMap(item['id'], item)).toList();
      } catch (e) {
        print("Erro ao carregar favoritos: $e");
        _favorites = []; // Reseta em caso de erro.
      }
    } else {
      _favorites = [];
    }
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    if (_auth?.isLoggedIn != true) return;

    final prefs = await SharedPreferences.getInstance();
    // Para cada veículo, pegamos seu mapa de dados e adicionamos o ID manualmente
    // para garantir que ele seja salvo e possa ser recuperado depois.
    final List<Map<String, dynamic>> json = _favorites.map((vehicle) {
      final data = vehicle.toMap();
      data['id'] = vehicle.id;
      return data;
    }).toList();

    await prefs.setString(_favoritesKey, jsonEncode(json));
  }

  void toggleFavorite(Vehicle vehicle) {
    if (isFavorite(vehicle)) {
      _favorites.removeWhere((item) => item.id == vehicle.id);
    } else {
      _favorites.add(vehicle);
    }
    _saveFavorites();
    notifyListeners();
  }

  bool isFavorite(Vehicle vehicle) {
    return _favorites.any((item) => item.id == vehicle.id);
  }
}
