import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/contact.dart';

class PhoneViewModel extends ChangeNotifier {
  String _dialedNumber = '';
  String? _errorMessage;

  String get dialedNumber => _dialedNumber;
  String? get errorMessage => _errorMessage;

  // Pre-configured lists of quick contacts
  final List<Contact> quickContacts = const [
    Contact(
      name: 'Atención al Cliente',
      phoneNumber: '800123456',
      role: 'Consultas y soporte general',
      icon: Icons.headset_mic,
    ),
    Contact(
      name: 'Soporte Técnico',
      phoneNumber: '0180098765',
      role: 'Asistencia y fallas de software',
      icon: Icons.build_circle,
    ),
    Contact(
      name: 'Emergencias Médicas',
      phoneNumber: '911',
      role: 'Contacto rápido para emergencias',
      icon: Icons.local_hospital,
    ),
    Contact(
      name: 'Oficina Central',
      phoneNumber: '5550199',
      role: 'Horarios de 9 AM a 6 PM',
      icon: Icons.business,
    ),
  ];

  void addDigit(String digit) {
    if (_dialedNumber.length >= 15) return; // Limit number length
    _dialedNumber += digit;
    _errorMessage = null;
    notifyListeners();
  }

  void deleteDigit() {
    if (_dialedNumber.isEmpty) return;
    _dialedNumber = _dialedNumber.substring(0, _dialedNumber.length - 1);
    _errorMessage = null;
    notifyListeners();
  }

  void clearDialer() {
    if (_dialedNumber.isEmpty) return;
    _dialedNumber = '';
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> launchCall(String number) async {
    final cleanNumber = number.replaceAll(RegExp(r'\s+'), '');
    if (cleanNumber.isEmpty) {
      _errorMessage = 'Por favor ingrese un número válido.';
      notifyListeners();
      return false;
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: cleanNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        final success = await launchUrl(phoneUri);
        if (!success) {
          _errorMessage = 'No se pudo abrir el dialer del sistema.';
          notifyListeners();
          return false;
        }
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = 'El sistema no soporta llamadas telefónicas.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al intentar realizar la llamada: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
