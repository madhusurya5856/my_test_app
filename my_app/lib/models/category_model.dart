import 'package:flutter/material.dart';

class Category {
  final int? id;
  final String name;
  final int color;
  final int iconCode;

  Category({
    this.id,
    required this.name,
    required this.color,
    required this.iconCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'iconCode': iconCode,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      color: map['color'],
      iconCode: map['iconCode'],
    );
  }

  // ignore: non_const_argument_for_const_parameter
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');
}
