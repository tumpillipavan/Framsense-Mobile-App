import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_router.dart';
import '../../features/auth/domain/auth_notifier.dart';
import '../../core/constants/app_constants.dart';
import '../providers/localization_providers.dart';

/// Profile and Menu widget with dropdown
class ProfileMenu extends ConsumerWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translatorProvider);
    final user = ref.watch(authProvider).user;
    final String initial = (user != null && user.fullName.isNotEmpty) 
        ? user.fullName[0].toUpperCase() 
        : 'U';

    final selectedLang = ref.watch(selectedLanguageProvider);

    return MenuAnchor(
      style: MenuStyle(
        shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        elevation: WidgetStateProperty.all(8),
      ),
      builder: (context, controller, child) {
        return GestureDetector(
          onTap: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          child: CircleAvatar(
            backgroundColor: FarmColors.warning,
            radius: 20,
            child: Text(
              initial,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        );
      },
      menuChildren: [
        // Profile Item
        MenuItemButton(
          onPressed: () => context.pushNamed('profile'),
          leadingIcon: const Icon(Icons.person, color: FarmColors.primaryGreen, size: 20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              tr.t('profile.title'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),

        // Farm management
        if (user != null) ...[
          if (user.ownedFarm != null)
            MenuItemButton(
              onPressed: () => context.pushNamed('manage-labourers'),
              leadingIcon: const Icon(Icons.group, color: FarmColors.primaryGreen, size: 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  tr.t('profile.manageLabourers'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            )
          else
            MenuItemButton(
              onPressed: () => context.pushNamed('join-farm'),
              leadingIcon: const Icon(Icons.warehouse, color: FarmColors.primaryGreen, size: 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  tr.t('profile.joinFarm'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],

        // Language Submenu
        SubmenuButton(
          leadingIcon: const Icon(Icons.language_rounded, color: FarmColors.primaryGreen, size: 20),
          menuChildren: [
            for (var lang in AppConstants.supportedLanguages)
              MenuItemButton(
                onPressed: () {
                  if (lang == selectedLang) return;
                  ref.read(selectedLanguageProvider.notifier).setLanguage(lang);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xFF1E293B),
                      margin: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      content: Row(
                        children: [
                          const Icon(Icons.check_circle, color: FarmColors.primaryGreen, size: 18),
                          const SizedBox(width: 12),
                          Text(
                            '${tr.t('common.loading')}...',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                leadingIcon: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: lang == selectedLang ? FarmColors.primaryGreen.withOpacity(0.1) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _getCountryCode(lang),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: lang == selectedLang ? FarmColors.primaryGreen : const Color(0xFF64748B),
                    ),
                  ),
                ),
                trailingIcon: lang == selectedLang 
                    ? const Icon(Icons.check_circle, color: FarmColors.primaryGreen, size: 14)
                    : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppConstants.languageNames[lang] ?? lang,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: lang == selectedLang ? FontWeight.bold : FontWeight.w500,
                          color: lang == selectedLang ? FarmColors.primaryGreen : const Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        _getLanguageNameLocal(lang),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr.t('profile.changeLanguage'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${_getLanguageNameLocal(selectedLang)})',
                   style: const TextStyle(fontSize: 12, color: FarmColors.grey, fontWeight: FontWeight.normal),
                ),
              ],
            ),
          ),
        ),

        const Divider(height: 1),

        // Logout Item
        MenuItemButton(
          onPressed: () => _showLogoutDialog(context, ref, tr),
          leadingIcon: const Icon(Icons.logout, color: FarmColors.error, size: 20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              tr.t('profile.logout'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: FarmColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref, Translator tr) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.t('profile.logout')),
        content: Text(tr.t('profile.logoutConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr.t('common.cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).logout();
              context.goNamed('login');
            },
            child: Text(tr.t('profile.logout'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _getCountryCode(String languageCode) {
    switch (languageCode) {
      case 'en': return 'US';
      case 'hi': return 'IN';
      case 'mr': return 'IN';
      case 'gu': return 'IN';
      default: return 'US';
    }
  }

  String _getLanguageNameLocal(String languageCode) {
    switch (languageCode) {
      case 'en': return 'English';
      case 'hi': return 'हिंदी';
      case 'mr': return 'मराठी';
      case 'gu': return 'ગુજરાતી';
      default: return 'English';
    }
  }
}

