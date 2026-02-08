import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shoes_app/core/providers/locale_provider.dart';
import 'package:shoes_app/core/providers/theme_provider.dart';
import 'package:shoes_app/core/providers/auth_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(localeProvider.translate('settings'), style: Theme.of(context).appBarTheme.titleTextStyle),
        centerTitle: true,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User Profile Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    backgroundImage: user?.avatarUrl != null 
                        ? NetworkImage(user!.avatarUrl!) 
                        : const AssetImage("assets/logo/logo-nike.png") as ImageProvider,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.email ?? localeProvider.translate('guest_login'),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  if (user != null)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {},
                    )
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Settings List
            _buildSettingItem(
              context,
              icon: Icons.dark_mode_outlined,
              title: localeProvider.translate('dark_mode'),
              trailing: Switch(
                value: theme.isDarkMode,
                onChanged: (val) {
                  theme.toggleTheme();
                },
                activeColor: Theme.of(context).primaryColor,
              ),
            ),
            _buildSettingItem(
              context,
              icon: Icons.language,
              title: localeProvider.translate('language'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localeProvider.locale.languageCode == 'en' ? "English" : 
                    localeProvider.locale.languageCode == 'ru' ? "Русский" : "O'zbekcha",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ],
              ),
              onTap: () => _showLanguageSelector(context, localeProvider),
            ),
            _buildSettingItem(
              context,
              icon: Icons.notifications_outlined,
              title: localeProvider.translate('notifications'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {},
            ),
             _buildSettingItem(
              context,
              icon: Icons.lock_outline,
              title: localeProvider.translate('privacy_security'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {},
            ),
            
            const SizedBox(height: 30),
            
            // Logout
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  context.read<AuthProvider>().logout();
                  context.go('/access');
                },
                child: Text(
                  localeProvider.translate('log_out'), 
                  style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(BuildContext context, {
    required IconData icon, 
    required String title, 
    Widget? trailing,
    VoidCallback? onTap
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).canvasColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Theme.of(context).iconTheme.color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: trailing,
    );
  }

  void _showLanguageSelector(BuildContext context, LocaleProvider localeProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption(context, localeProvider, "English", "en"),
              _buildLanguageOption(context, localeProvider, "Русский", "ru"),
              _buildLanguageOption(context, localeProvider, "O'zbekcha", "uz"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(BuildContext context, LocaleProvider localeProvider, String label, String code) {
    bool isSelected = localeProvider.locale.languageCode == code;
    return ListTile(
      title: Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
      onTap: () {
        localeProvider.setLocale(Locale(code));
        Navigator.pop(context);
      },
    );
  }
}
