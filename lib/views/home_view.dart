import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/navigation_view_model.dart';
import '../viewmodels/phone_view_model.dart';
import '../viewmodels/email_view_model.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationViewModel = context.read<NavigationViewModel>();
    final phoneViewModel = context.read<PhoneViewModel>();
    final emailViewModel = context.read<EmailViewModel>();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola, Bienvenido 👋',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '¿Qué deseas hacer hoy?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isDark ? Colors.grey[400] : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                CircleAvatar(
                  radius: 26,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.account_circle,
                    size: 38,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Welcome Gradient Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withRed(120).withBlue(240),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'Examen Móviles - Evaluacion 1',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gestión de Contactos y Correo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Esta aplicación móvil implementa BottomNavigationBar, MVVM, llamadas nativas y envío de correo electrónico en un diseño limpio y moderno.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Section Title
            Text(
              'Accesos Rápidos',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),

            // Grid or Cards Row
            Row(
              children: [
                Expanded(
                  child: _buildFeatureCard(
                    context,
                    title: 'Llamar',
                    subtitle: 'Llamadas rápidas y teclado',
                    icon: Icons.phone_callback,
                    gradientColors: [const Color(0xFF10B981), const Color(0xFF059669)], // Emerald
                    onTap: () => navigationViewModel.changeTab(1),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildFeatureCard(
                    context,
                    title: 'Correo',
                    subtitle: 'Formularios y plantillas',
                    icon: Icons.alternate_email,
                    gradientColors: [const Color(0xFFF59E0B), const Color(0xFFD97706)], // Amber
                    onTap: () => navigationViewModel.changeTab(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Direct Call / Email Cards
            Text(
              'Acciones Directas Directas',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),

            // Quick Call Card
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFECFDF5),
                  child: const Icon(Icons.phone, color: Color(0xFF059669)),
                ),
                title: const Text(
                  'Llamar a Soporte Técnico',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Llamada rápida directa al 0180098765'),
                trailing: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.primaryContainer,
                  ),
                  icon: const Icon(Icons.call),
                  onPressed: () async {
                    final success = await phoneViewModel.launchCall('0180098765');
                    if (!success && context.mounted) {
                      _showSnackBar(context, phoneViewModel.errorMessage ?? 'Error al llamar');
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Quick Email Card
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFFFFBEB),
                  child: const Icon(Icons.mail, color: Color(0xFFD97706)),
                ),
                title: const Text(
                  'Enviar Consulta Comercial',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Pre-carga plantilla e inicia tu app de correo'),
                trailing: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                  ),
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () {
                    // Pre-fill template in email view model
                    emailViewModel.applyTemplate(emailViewModel.templates[2]);
                    // Go to email tab
                    navigationViewModel.changeTab(2);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 32,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
