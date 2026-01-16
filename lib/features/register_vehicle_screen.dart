import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class RegisterVehicleScreen extends StatefulWidget {
  const RegisterVehicleScreen({super.key});

  @override
  State<RegisterVehicleScreen> createState() => _RegisterVehicleScreenState();
}

class _RegisterVehicleScreenState extends State<RegisterVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _priceController = TextEditingController();
  File? _imageFile;
  bool _isLoading = false;

  // Selecionar imagem da galeria
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) setState(() => _imageFile = File(pickedFile.path));
  }


  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selecione uma foto e preencha os campos!')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Enviar para ImgBB (COM A CHAVE NOVA CORRETA)
      const apiKey = '88442698d34954f6ab2d3d2013b1b610';

      final imgRequest = http.MultipartRequest('POST',
          Uri.parse('https://api.imgbb.com/1/upload?key=$apiKey'));

      imgRequest.files.add(await http.MultipartFile.fromPath('image', _imageFile!.path));

      final imgStream = await imgRequest.send();
      final imgResponse = await http.Response.fromStream(imgStream);
      final imgData = json.decode(imgResponse.body);

      // Proteção para não travar se o upload falhar
      if (imgResponse.statusCode != 200 || imgData['data'] == null) {
        throw Exception("Erro ImgBB: ${imgData['error']?['message']}");
      }

      final imageUrl = imgData['data']['url'];

      // 2. Enviar para Firebase (COM A URL FORMATADA CORRETAMENTE)
      // Note que removemos o 'https://' do primeiro parâmetro
      final firebaseUrl = Uri.https(
          'venda-de-veiculos-35e1f-default-rtdb.firebaseio.com',
          'veiculos.json');

      await http.post(firebaseUrl, body: json.encode({
        'brand': _brandController.text,
        'model': _modelController.text,
        'price': double.parse(_priceController.text),
        'year': 2024,
        'imageUrl': imageUrl,
        'cardColor': Colors.blue.value,
      }));

      if (mounted) Navigator.of(context).pop();

    } catch (e) {
      print("ERRO: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastrar Veículo')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_imageFile != null) Image.file(_imageFile!, height: 200),
            ElevatedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.camera), label: const Text('Selecionar Foto')),
            TextFormField(controller: _brandController, decoration: const InputDecoration(labelText: 'Marca')),
            TextFormField(controller: _modelController, decoration: const InputDecoration(labelText: 'Modelo')),
            TextFormField(controller: _priceController, decoration: const InputDecoration(labelText: 'Preço'), keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            _isLoading ? const CircularProgressIndicator() : ElevatedButton(onPressed: _save, child: const Text('Salvar no Firebase')),
          ],
        ),
      ),
    );
  }
}