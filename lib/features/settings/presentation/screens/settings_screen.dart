import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../providers/theme_mode_provider.dart';
import '../../../security/presentation/providers/security_provider.dart';
import '../../data/backup_service.dart';
import '../../data/export_service.dart';
import '../../../transactions/presentation/screens/recurring_transactions_screen.dart';
import '../../../transactions/presentation/screens/debt_tracker_screen.dart';
import 'package:finance_tracker/features/budget/presentation/screens/budget_screen.dart';
import 'package:finance_tracker/features/gamification/presentation/screens/achievements_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final isDark = themeMode == ThemeMode.dark;
    final currentLocale = ref.watch(localeProvider).value ?? const Locale('id');

    return Scaffold(
      backgroundColor: context.appBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          context.tr('settings_title'),
          style: TextStyle(
            color: context.appPrimaryTextColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.appPrimaryTextColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader(context.tr('settings_appearance')),
          _buildSettingsTile(
            icon: isDark ? Icons.dark_mode : Icons.light_mode,
            title: context.tr('settings_dark_mode'),
            subtitle: context.tr('settings_dark_mode_sub'),
            trailing: Switch.adaptive(
              value: isDark,
              onChanged: (_) => ref.read(themeModeProvider.notifier).toggleLightDark(),
              activeColor: context.appActionColor,
            ),
          ),
          _buildSettingsTile(
            icon: Icons.language_rounded,
            title: context.tr('settings_language'),
            subtitle: '${localeFlags[currentLocale.languageCode] ?? '🌐'} ${localeLabels[currentLocale.languageCode] ?? currentLocale.languageCode}',
            onTap: () => _showLanguagePicker(context, ref, currentLocale),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context.tr('settings_security')),
          _buildSettingsTile(
            icon: Icons.fingerprint,
            title: context.tr('settings_biometric'),
            subtitle: context.tr('settings_biometric_sub'),
            onTap: () {
              // Implementation depends on security_provider
            },
          ),
          _buildSettingsTile(
            icon: Icons.account_balance_wallet_outlined,
            title: context.tr('settings_budgeting'),
            subtitle: context.tr('settings_budgeting_sub'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BudgetScreen()),
              );
            },
          ),
          _buildSettingsTile(
            icon: Icons.autorenew_rounded,
            title: context.tr('settings_recurring'),
            subtitle: context.tr('settings_recurring_sub'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RecurringTransactionsScreen()),
              );
            },
          ),
          _buildSettingsTile(
            icon: Icons.handshake_outlined,
            title: context.tr('settings_debt'),
            subtitle: context.tr('settings_debt_sub'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DebtTrackerScreen()),
              );
            },
          ),
          _buildSettingsTile(
            icon: Icons.emoji_events_outlined,
            title: context.tr('achievement_title'),
            subtitle: context.tr('achievement_trans_pro_desc'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AchievementsScreen()),
              );
            },
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context.tr('settings_data')),
          _buildSettingsTile(
            icon: Icons.cloud_upload_outlined,
            title: context.tr('settings_backup'),
            subtitle: context.tr('settings_backup_sub'),
            onTap: () async {
              try {
                await BackupService.exportBackup();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${context.tr("success")}!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${context.tr("error")}: $e')),
                  );
                }
              }
            },
          ),
          _buildSettingsTile(
            icon: Icons.table_chart_outlined,
            title: context.tr('settings_export_excel'),
            subtitle: context.tr('settings_export_excel_sub'),
            onTap: () async {
              try {
                await ExportService.exportToExcel();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${context.tr("success")}!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${context.tr("error")}: $e')),
                  );
                }
              }
            },
          ),
          _buildSettingsTile(
            icon: Icons.file_download_outlined,
            title: context.tr('settings_export_csv'),
            subtitle: context.tr('settings_export_csv_sub'),
            onTap: () async {
              try {
                await ExportService.exportToCSV();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${context.tr("success")}!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${context.tr("error")}: $e')),
                  );
                }
              }
            },
          ),
          _buildSettingsTile(
            icon: Icons.cloud_download_outlined,
            title: context.tr('settings_restore'),
            subtitle: context.tr('settings_restore_sub'),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(context.tr('settings_restore')),
                  content: Text(context.tr('settings_restore_warning')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(context.tr('cancel')),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(context.tr('restore'), style: const TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                try {
                  final success = await BackupService.importBackup();
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${context.tr("success")}!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${context.tr("error")}: $e')),
                    );
                  }
                }
              }
            },
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context.tr('settings_about')),
          _buildSettingsTile(
            icon: Icons.info_outline,
            title: context.tr('settings_version'),
            subtitle: '1.0.0',
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref, Locale currentLocale) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.appBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            Text(
              context.tr('settings_language'),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.appPrimaryTextColor),
            ),
            const SizedBox(height: 24),
            ...supportedLocales.map((locale) {
              final isSelected = locale.languageCode == currentLocale.languageCode;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isSelected ? context.appActionColor.withValues(alpha: 0.1) : context.appControlColor,
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected ? Border.all(color: context.appActionColor, width: 2) : null,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Text(
                    localeFlags[locale.languageCode] ?? '🌐',
                    style: const TextStyle(fontSize: 28),
                  ),
                  title: Text(
                    localeLabels[locale.languageCode] ?? locale.languageCode,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.appPrimaryTextColor,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: context.appActionColor)
                      : null,
                  onTap: () {
                    ref.read(localeProvider.notifier).setLocale(locale);
                    Navigator.pop(context);
                  },
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: Colors.grey, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              )
            : null,
        trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: Colors.grey) : null),
      ),
    );
  }
}
