import 'package:flutter/material.dart';

class Vehicle {
  final String id;
  final String brand;
  final String model;
  final int year;
  final double price;
  final String imageUrl;

  Vehicle({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'brand': brand,
      'model': model,
      'year': year,
      'price': price,
      'imageUrl': imageUrl,
    };
  }

  factory Vehicle.fromMap(String id, Map<String, dynamic> map) {
    return Vehicle(
      id: id,
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      // O segredo está aqui: tryParse protege contra erros
      year: int.tryParse(map['year'].toString()) ?? 0,
      price: double.tryParse(map['price'].toString()) ?? 0.0,
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}