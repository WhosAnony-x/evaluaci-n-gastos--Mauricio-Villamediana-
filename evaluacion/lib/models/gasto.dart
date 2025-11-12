import 'package:flutter/material.dart';

class Gasto {
  String id;
  String descripcion;
  double monto;
  String categoria;
  DateTime fecha;

  Gasto({
    required this.id,
    required this.descripcion,
    required this.monto,
    required this.categoria,
    required this.fecha,
  });
}

final List<String> categoriasPredefinidas = [
  'Comida',
  'Transporte',
  'Entretenimiento',
  'Salud',
  'Educación',
  'Hogar',
  'Otros',
];

IconData getIconForCategory(String category) {
  switch (category) {
    case 'Comida':
      return Icons.restaurant;
    case 'Transporte':
      return Icons.directions_bus;
    case 'Entretenimiento':
      return Icons.movie;
    case 'Salud':
      return Icons.favorite;
    case 'Educación':
      return Icons.school;
    case 'Hogar':
      return Icons.home;
    case 'Otros':
      return Icons.category;
    default:
      return Icons.money;
  }
}