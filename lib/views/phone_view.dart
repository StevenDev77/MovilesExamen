import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/phone_view_model.dart';
import '../models/contact.dart';

class PhoneView extends StatelessWidget {
  const PhoneView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PhoneViewModel>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Responsive design values based on screen height
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bool isSmallScreen = screenHeight < 820;

    final double titlePaddingTop = isSmallScreen ? 12.0 : 24.0;
    final double titlePaddingBottom = isSmallScreen ? 4.0 : 8.0;
    final double sectionPaddingVertical = isSmallScreen ? 4.0 : 8.0;
    final double contactListHeight = isSmallScreen ? 90.0 : 110.0;
    final double verticalSpacing = isSmallScreen ? 8.0 : 16.0;

    // Listen to error updates and show SnackBar if needed
    if (viewModel.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSnackBar(context, viewModel.errorMessage!);
        viewModel.clearError();
      });
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: EdgeInsets.fromLTRB(24, titlePaddingTop, 24, titlePaddingBottom),
            child: Text(
              'Llamadas',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
          ),

          // Section: Quick Contacts
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: sectionPaddingVertical),
            child: const Text(
              'Contactos Rápidos',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
          ),

          // Horizontal Contacts List
          SizedBox(
            height: contactListHeight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: viewModel.quickContacts.length,
              itemBuilder: (context, index) {
                final contact = viewModel.quickContacts[index];
                return _buildContactBubble(context, contact, isSmallScreen);
              },
            ),
          ),

          SizedBox(height: verticalSpacing),

          // Dialer Screen Area (Displaying the entered number)
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;

                double keySize = 64.0;
                double callBtnSize = 64.0;
                double keyRowPadding = 6.0;
                double verticalSpacing = 12.0;
                double dialNumberHeight = 56.0;
                double keyFontSize = 24.0;

                if (availableHeight < 420) {
                  keySize = 48.0;
                  callBtnSize = 50.0;
                  keyRowPadding = 3.0;
                  verticalSpacing = 6.0;
                  dialNumberHeight = 40.0;
                  keyFontSize = 20.0;
                } else if (availableHeight < 480) {
                  keySize = 54.0;
                  callBtnSize = 56.0;
                  keyRowPadding = 4.0;
                  verticalSpacing = 8.0;
                  dialNumberHeight = 44.0;
                  keyFontSize = 22.0;
                } else if (availableHeight > 560) {
                  keySize = 68.0;
                  callBtnSize = 72.0;
                  keyRowPadding = 8.0;
                  verticalSpacing = 16.0;
                  dialNumberHeight = 60.0;
                  keyFontSize = 26.0;
                }

                final bool isSmallDialer = availableHeight < 480;
                final double callIconSize = isSmallDialer ? 24.0 : 30.0;
                final double backspaceIconSize = isSmallDialer ? 22.0 : 26.0;
                final double clearPadding = isSmallDialer ? 12.0 : 16.0;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Dialed Number Text Display
                      Container(
                        alignment: Alignment.center,
                        height: dialNumberHeight,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 48), // Spacer to balance backspace
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                reverse: true,
                                child: Text(
                                  viewModel.dialedNumber.isEmpty
                                      ? 'Marcar Número'
                                      : viewModel.dialedNumber,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: isSmallDialer ? 26.0 : 32.0,
                                    fontWeight: FontWeight.bold,
                                    color: viewModel.dialedNumber.isEmpty
                                        ? (isDark ? Colors.grey[600] : Colors.grey[400])
                                        : (isDark ? Colors.white : const Color(0xFF0F172A)),
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                            if (viewModel.dialedNumber.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.backspace_outlined),
                                color: theme.colorScheme.primary,
                                iconSize: backspaceIconSize,
                                onPressed: viewModel.deleteDigit,
                              )
                            else
                              const SizedBox(width: 48),
                          ],
                        ),
                      ),
                      SizedBox(height: verticalSpacing),

                      // Keyboard Rows
                      _buildDialerRow(context, ['1', '2', '3'], ['', 'A B C', 'D E F'], keySize, keyFontSize, keyRowPadding),
                      _buildDialerRow(context, ['4', '5', '6'], ['G H I', 'J K L', 'M N O'], keySize, keyFontSize, keyRowPadding),
                      _buildDialerRow(context, ['7', '8', '9'], ['P Q R S', 'T U V', 'W X Y Z'], keySize, keyFontSize, keyRowPadding),
                      _buildDialerRow(context, ['*', '0', '#'], ['', '+', ''], keySize, keyFontSize, keyRowPadding),
                      SizedBox(height: verticalSpacing),

                      // Call Button & Clear Container
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Clear button
                          Opacity(
                            opacity: viewModel.dialedNumber.isNotEmpty ? 1.0 : 0.0,
                            child: IconButton(
                              icon: const Icon(Icons.close),
                              style: IconButton.styleFrom(
                                foregroundColor: Colors.redAccent,
                                padding: EdgeInsets.all(clearPadding),
                              ),
                              onPressed: viewModel.dialedNumber.isNotEmpty
                                  ? viewModel.clearDialer
                                  : null,
                            ),
                          ),

                          // Trigger call button
                          GestureDetector(
                            onTap: () => viewModel.launchCall(viewModel.dialedNumber),
                            child: Container(
                              width: callBtnSize,
                              height: callBtnSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF10B981), // Emerald green
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF10B981).withOpacity(0.3),
                                    blurRadius: isSmallDialer ? 10 : 15,
                                    offset: Offset(0, isSmallDialer ? 4 : 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.phone,
                                color: Colors.white,
                                size: callIconSize,
                              ),
                            ),
                          ),

                          // Symmetric Spacer
                          const SizedBox(width: 48),
                        ],
                      ),
                      SizedBox(height: verticalSpacing),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactBubble(BuildContext context, Contact contact, bool isSmallScreen) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final double bubbleWidth = isSmallScreen ? 90.0 : 100.0;
    final double avatarRadius = isSmallScreen ? 16.0 : 20.0;
    final double avatarIconSize = isSmallScreen ? 16.0 : 20.0;
    final double spacing = isSmallScreen ? 4.0 : 8.0;
    final double fontSizeName = isSmallScreen ? 10.0 : 11.0;
    final double fontSizePhone = isSmallScreen ? 8.0 : 9.0;

    return Container(
      width: bubbleWidth,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: InkWell(
        onTap: () => context.read<PhoneViewModel>().launchCall(contact.phoneNumber),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.06) : Colors.grey.withOpacity(0.12),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  child: Icon(contact.icon, color: theme.colorScheme.primary, size: avatarIconSize),
                ),
                SizedBox(height: spacing),
                Text(
                  contact.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSizeName,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  contact.phoneNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSizePhone,
                    color: isDark ? Colors.grey[400] : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDialerRow(
    BuildContext context,
    List<String> keys, 
    List<String> subtitles, 
    double keySize, 
    double keyFontSize, 
    double rowPadding,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: rowPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(keys.length, (index) {
          return _buildDialKey(context, keys[index], subtitles[index], keySize, keyFontSize);
        }),
      ),
    );
  }

  Widget _buildDialKey(BuildContext context, String key, String subtitle, double keySize, double keyFontSize) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              context.read<PhoneViewModel>().addDigit(key);
            },
            borderRadius: BorderRadius.circular(100),
            child: Ink(
              width: keySize,
              height: keySize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.04) : Colors.transparent,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    key,
                    style: TextStyle(
                      fontSize: keyFontSize,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.grey[400] : const Color(0xFF64748B),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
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
