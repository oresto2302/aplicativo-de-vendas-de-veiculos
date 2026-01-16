import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'veiculo_model.dart';
import 'auth_service.dart';

class VehicleProvider with ChangeNotifier {
  final AuthService _authService;

  // URL do seu Firebase
  final String _baseUrl = 'venda-de-veiculos-35e1f-default-rtdb.firebaseio.com';

  // Chave da API do ImgBB (Definida como constante para evitar erros)
  static const String _imgbbApiKey = '88442698d34954f6ab2d3d2013b1b610';

  List<Vehicle> _vehicles = [];
  bool _isLoading = false;

  List<Vehicle> get vehicles => [..._vehicles];
  bool get isLoading => _isLoading;

  VehicleProvider(this._authService) {
    loadVehicles();
  }

  // --- Busca os veículos do Firebase ---
  Future<void> loadVehicles() async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.https(_baseUrl, 'veiculos.json');
    try {
      final response = await http.get(url);

      if (response.body == 'null' || response.body.isEmpty) {
        _vehicles = [];
        _populateInitialData(); // Se o banco estiver vazio, carrega os iniciais
      } else {
        final Map<String, dynamic> data = json.decode(response.body);
        _vehicles = data.entries.map((item) {
          return Vehicle.fromMap(item.key, item.value);
        }).toList();
      }
    } catch (error) {
      print("Erro ao carregar do Firebase: $error");
      _vehicles = []; // Em caso de erro, comece com uma lista vazia
      _populateInitialData(); // E popule os dados iniciais
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Adiciona Veículo (Upload Imagem + Salvar Firebase) ---
  Future<void> addVehicleFromForm(Map<String, dynamic> vehicleData, dynamic imageFile) async {
    try {
      _isLoading = true;
      notifyListeners();

      print("--- INICIANDO UPLOAD PARA IMGBB ---");

      // 1. Configura o Upload
      final imgbbUri = Uri.parse('https://api.imgbb.com/1/upload?key=$_imgbbApiKey');
      var request = http.MultipartRequest('POST', imgbbUri);

      // Adiciona o arquivo de imagem
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      // Envia e aguarda resposta
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // DEBUG: Mostra exatamente o que o ImgBB respondeu
      print("Status do ImgBB: ${response.statusCode}");
      print("Resposta do ImgBB: ${response.body}");

      final responseData = json.decode(response.body);

      // 2. Verificação de Segurança (Impede o erro '[] called on null')
      if (response.statusCode != 200 || responseData['data'] == null) {
        final erroMsg = responseData['error']?['message'] ?? 'Erro desconhecido';
        throw Exception("Falha no upload da imagem: $erroMsg");
      }

      final String imageUrl = responseData['data']['url'];
      print("Upload Sucesso! URL: $imageUrl");

      // 3. Preparação dos Dados (Conversão segura para números)
      final Map<String, dynamic> dadosParaSalvar = {
        'brand': vehicleData['brand'],
        'model': vehicleData['model'],
        'year': int.parse(vehicleData['year'].toString()),
        'price': double.parse(vehicleData['price'].toString()),
        'imageUrl': imageUrl,
      };

      // 4. Salvar no Firebase e obter o ID
      final firebaseUri = Uri.https(_baseUrl, 'veiculos.json');
      final firebaseResponse = await http.post(firebaseUri, body: json.encode(dadosParaSalvar));
      final newId = json.decode(firebaseResponse.body)['name'];

      // 5. Criar o novo veículo e adicionar à lista local
      final newVehicle = Vehicle.fromMap(newId, dadosParaSalvar);
      _vehicles.add(newVehicle);

      // O notifyListeners() no "finally" vai atualizar a UI

    } catch (e) {
      print("ERRO COMPLETO NO PROCESSO: $e");
      rethrow; // Passa o erro para a tela exibir um alerta se necessário
    } finally {
      _isLoading = false;
      notifyListeners(); // Notifica os ouvintes para reconstruir a UI
    }
  }

  // --- Dados de Exemplo (Aparecem apenas se o Firebase estiver vazio) ---
  void _populateInitialData() {
    _vehicles = [
      Vehicle(id: '1', brand: 'BMW', model: 'X1', year: 2023, price: 250000.0, imageUrl: 'assets/bmw_x1.jfif'),
      Vehicle(id: '2', brand: 'Ford', model: 'Fusion', year: 2021, price: 90000.0, imageUrl: 'assets/fusion.jfif'),
      Vehicle(id: '3', brand: 'Chevrolet', model: 'Onix', year: 2022, price: 75000.0, imageUrl: 'assets/onix.jfif'),
      Vehicle(id: '4', brand: 'Fiat', model: 'Pulse', year: 2020, price: 65000.0, imageUrl: 'assets/pulse.jfif'),
      Vehicle(id: '5', brand: 'Volkswagen', model: 'Tera', year: 2025, price: 150000.0, imageUrl: 'assets/tera.jpg'),
      Vehicle(id: '6', brand: 'Fiat', model: 'Marea Turbo', year: 2000, price: 50000.0, imageUrl: 'assets/marea.webp'),
      Vehicle(id: '7', brand: 'Chevrolet', model: 'Celta', year: 2007, price: 20000.0, imageUrl: 'assets/celta.webp'),
      Vehicle(id: '8', brand: 'Chevrolet', model: 'Chevette', year: 1985, price: 10000.0, imageUrl: 'assets/chevette.jpg'),
      Vehicle(id: '9', brand: 'Hyundai', model: 'Hb20', year: 2025, price: 90000.0, imageUrl: 'assets/hb20.jpg'),
      Vehicle(id: '10', brand: 'Peugeot', model: '206', year: 1999, price: 15000.0, imageUrl: 'assets/206.jfif'),
    ];
    notifyListeners();
  }
}
