import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService with ChangeNotifier {
  // Chave para armazenar o nome de usuário da sessão atual
  static const _loggedInUserKey = 'loggedInUser';
  // Chave para armazenar o mapa de todos os usuários
  static const _usersKey = 'users';

  bool _isLoggedIn = false;
  String? _username;

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;

  AuthService();

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    // Verifica se há um usuário salvo da sessão anterior
    _username = prefs.getString(_loggedInUserKey);
    if (_username != null) {
      _isLoggedIn = true;
    }
    // Não é necessário notificar os ouvintes aqui, o estado inicial será pego pelo GoRouter
  }

  // --- Funções Auxiliares para gerenciar usuários ---

  // Busca o mapa de todos os usuários do SharedPreferences
  Future<Map<String, dynamic>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersString = prefs.getString(_usersKey);
    if (usersString != null) {
      try {
        return json.decode(usersString) as Map<String, dynamic>;
      } catch (e) {
        return {}; // Retorna mapa vazio se houver erro na decodificação
      }
    }
    return {}; // Retorna mapa vazio se não houver usuários
  }

  // Salva o mapa de todos os usuários no SharedPreferences
  Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, json.encode(users));
  }

  // --- Métodos Públicos ---

  Future<Map<String, dynamic>> login(String username, String password) async {
    final users = await _getUsers();
    final trimmedUsername = username.trim();
    final storedPassword = users[trimmedUsername];

    if (storedPassword != null && storedPassword == password) {
      _isLoggedIn = true;
      _username = trimmedUsername;
      
      // Salva o usuário logado para persistir a sessão
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_loggedInUserKey, _username!);

      notifyListeners();
      return {'success': true, 'message': 'Logado com sucesso!'};
    }
    return {'success': false, 'message': 'Credenciais inválidas ou usuário não encontrado.'};
  }

  Future<Map<String, dynamic>> register(String username, String password) async {
    final users = await _getUsers();
    final trimmedUsername = username.trim();

    // Verifica se o usuário já existe
    if (users.containsKey(trimmedUsername)) {
        return {'success': false, 'message': 'Este nome de usuário já está em uso.'};
    }

    // Adiciona o novo usuário ao mapa
    users[trimmedUsername] = password;
    await _saveUsers(users);
    
    return {'success': true, 'message': 'Usuário cadastrado com sucesso!'};
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _username = null;

    // Limpa a sessão persistida
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInUserKey);
    
    notifyListeners();
  }
}
