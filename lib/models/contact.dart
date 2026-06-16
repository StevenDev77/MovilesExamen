import 'package:flutter/material.dart';

class Contact {
  final String name;
  final String phoneNumber;
  final String role;
  final IconData icon;

  const Contact({
    required this.name,
    required this.phoneNumber,
    required this.role,
    required this.icon,
  });
}
