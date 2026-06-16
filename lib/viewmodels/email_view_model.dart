import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmailViewModel extends ChangeNotifier {
  final recipientController = TextEditingController();
  final subjectController = TextEditingController();
  final bodyController = TextEditingController();

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Pre-configured email templates
  final List<Map<String, String>> templates = [
    {
      'title': 'Soporte Técnico',
      'icon': 'build',
      'recipient': 'soporte@empresa.com',
      'subject': 'Reporte de Falla - Soporte Técnico',
      'body': 'Estimado Equipo de Soporte,\n\nPresento un inconveniente con el sistema en el módulo de...\n\nDetalles del dispositivo:\n- Modelo:\n- OS:',
    },
    {
      'title': 'Sugerencias',
      'icon': 'lightbulb',
      'recipient': 'feedback@empresa.com',
      'subject': 'Sugerencia de Mejora de App',
      'body': 'Hola,\n\nMe gustaría sugerir la siguiente funcionalidad o mejora en la aplicación:\n\n',
    },
    {
      'title': 'Información General',
      'icon': 'info',
      'recipient': 'info@empresa.com',
      'subject': 'Consulta Informativa',
      'body': 'Estimados,\n\nQuisiera recibir más detalles sobre los servicios corporativos y planes de licenciamiento.\n\nAtentamente,\n',
    },
  ];

  void applyTemplate(Map<String, String> template) {
    recipientController.text = template['recipient'] ?? '';
    subjectController.text = template['subject'] ?? '';
    bodyController.text = template['body'] ?? '';
    _errorMessage = null;
    notifyListeners();
  }

  void clearForm() {
    recipientController.clear();
    subjectController.clear();
    bodyController.clear();
    _errorMessage = null;
    notifyListeners();
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  Future<bool> sendEmail() async {
    final recipient = recipientController.text.trim();
    final subject = subjectController.text.trim();
    final body = bodyController.text.trim();

    if (recipient.isEmpty) {
      _errorMessage = 'Por favor ingrese un destinatario.';
      notifyListeners();
      return false;
    }

    // Basic email validation regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(recipient)) {
      _errorMessage = 'Por favor ingrese un correo electrónico válido.';
      notifyListeners();
      return false;
    }

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: recipient,
      query: _encodeQueryParameters(<String, String>{
        'subject': subject,
        'body': body,
      }),
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        final success = await launchUrl(emailUri);
        if (!success) {
          _errorMessage = 'No se pudo abrir el cliente de correo del sistema.';
          notifyListeners();
          return false;
        }
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = 'El sistema no soporta el envío de correos directos.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al abrir la app de correo: $e';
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

  @override
  void dispose() {
    recipientController.dispose();
    subjectController.dispose();
    bodyController.dispose();
    super.dispose();
  }
}
