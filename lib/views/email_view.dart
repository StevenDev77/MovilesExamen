import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/email_view_model.dart';

class EmailView extends StatelessWidget {
  const EmailView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EmailViewModel>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Listen to error updates and show SnackBar if needed
    if (viewModel.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSnackBar(context, viewModel.errorMessage!);
        viewModel.clearError();
      });
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            Text(
              'Correo Electrónico',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Redacta un mensaje o utiliza una plantilla para enviar correos usando la aplicación nativa.',
              style: TextStyle(
                color: isDark ? Colors.grey[400] : const Color(0xFF64748B),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 28),

            // Section: Templates
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Plantillas Rápidas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
                if (viewModel.recipientController.text.isNotEmpty ||
                    viewModel.subjectController.text.isNotEmpty ||
                    viewModel.bodyController.text.isNotEmpty)
                  TextButton.icon(
                    onPressed: viewModel.clearForm,
                    icon: const Icon(Icons.clear_all, size: 18),
                    label: const Text('Limpiar'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(60, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Horizontal List of Templates
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: viewModel.templates.length,
                itemBuilder: (context, index) {
                  final template = viewModel.templates[index];
                  IconData tIcon = Icons.info_outline;
                  if (template['icon'] == 'build') {
                    tIcon = Icons.build_circle_outlined;
                  } else if (template['icon'] == 'lightbulb') {
                    tIcon = Icons.lightbulb_outline;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      elevation: 0,
                      pressElevation: 2,
                      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                      side: BorderSide(
                        color: isDark
                            ? Colors.white.withOpacity(0.06)
                            : Colors.grey.withOpacity(0.12),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      avatar: Icon(tIcon, size: 16, color: theme.colorScheme.primary),
                      label: Text(
                        template['title'] ?? '',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : const Color(0xFF334155),
                        ),
                      ),
                      onPressed: () => viewModel.applyTemplate(template),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),

            // Form Section
            const Text(
              'Detalles del Correo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),

            // Recipient Input
            TextField(
              controller: viewModel.recipientController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Destinatario (Email)',
                hintText: 'ejemplo@correo.com',
                prefixIcon: Icon(Icons.alternate_email, size: 20),
              ),
            ),
            const SizedBox(height: 16),

            // Subject Input
            TextField(
              controller: viewModel.subjectController,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                labelText: 'Asunto',
                hintText: '¿De qué trata el correo?',
                prefixIcon: Icon(Icons.subject, size: 20),
              ),
            ),
            const SizedBox(height: 16),

            // Body Input
            TextField(
              controller: viewModel.bodyController,
              keyboardType: TextInputType.multiline,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Mensaje',
                hintText: 'Escribe tu mensaje aquí...',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 140),
                  child: Icon(Icons.message_outlined, size: 20),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Send Button
            ElevatedButton.icon(
              onPressed: () async {
                final success = await viewModel.sendEmail();
                if (success && context.mounted) {
                  _showSnackBar(context, 'Abriendo aplicación de correo...');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
                shadowColor: theme.colorScheme.primary.withOpacity(0.3),
              ),
              icon: const Icon(Icons.send_rounded),
              label: const Text(
                'Abrir Correo Nativo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),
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
