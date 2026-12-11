import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_picker_sheet.dart';
import 'pin_lock_screen.dart';

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  Future<void> _showPartnerDialog(BuildContext context, AppState appState) async {
    final p1 = TextEditingController(text: appState.partnerOne);
    final p2 = TextEditingController(text: appState.partnerTwo);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VelvetColors.surface,
        title: Text(appState.t('edit')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: p1,
              decoration: const InputDecoration(labelText: 'Partner 1'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: p2,
              decoration: const InputDecoration(labelText: 'Partner 2'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(appState.t('cancel')),
          ),
          SizedBox(
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                appState.updatePartners(p1.text, p2.text);
                Navigator.pop(ctx);
              },
              child: Text(appState.t('save')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, AppState appState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VelvetColors.surface,
        title: Text(appState.t('reset_history')),
        content: Text(appState.t('reset_history_desc')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(appState.t('cancel')),
          ),
          SizedBox(
            height: 42,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: VelvetColors.danger),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(appState.t('reset')),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await appState.resetAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: VelvetColors.primary,
            content: Text(appState.t('reset_history')),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final lang = appState.currentLanguage;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: VelvetColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          appState.t('privacy_settings'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Language Selector Card
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VelvetColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(lang.flag, style: const TextStyle(fontSize: 22)),
                ),
                title: Text(
                  appState.t('language'),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: VelvetColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${lang.nativeName} (${lang.name})',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () => showLanguagePickerSheet(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(82, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(
                      appState.t('change'),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Discreet Mode Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appState.t('discreet_mode'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appState.t('discreet_desc'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: VelvetColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _ModePill(
                          label: appState.t('classic'),
                          selected: appState.discreetMode == 'classic',
                          onTap: () => appState.setDiscreetMode('classic'),
                        ),
                        const SizedBox(width: 8),
                        _ModePill(
                          label: appState.t('discreet'),
                          selected: appState.discreetMode == 'discreet',
                          onTap: () => appState.setDiscreetMode('discreet'),
                        ),
                        const SizedBox(width: 8),
                        _ModePill(
                          label: appState.t('minimal'),
                          selected: appState.discreetMode == 'minimal',
                          onTap: () => appState.setDiscreetMode('minimal'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Security & Privacy Controls (Both PIN & Biometrics)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        appState.t('security_privacy'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    SwitchListTile(
                      title: Text(
                        appState.t('pin_lock'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        appState.t('pin_lock_desc'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: appState.pinEnabled,
                      onChanged: (enabled) async {
                        if (enabled) {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PinLockScreen(isSetupMode: true),
                            ),
                          );
                        } else {
                          await appState.disablePin();
                        }
                      },
                    ),
                    const Divider(height: 1, color: VelvetColors.border),
                    SwitchListTile(
                      title: Text(
                        appState.t('biometric_lock'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        appState.t('biometric_lock_desc'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: appState.biometricEnabled,
                      onChanged: (enabled) async {
                        final ok = await appState.setBiometricEnabled(enabled);
                        if (enabled && !ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: VelvetColors.primary,
                              content: Text(appState.t('bio_unavailable')),
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1, color: VelvetColors.border),
                    SwitchListTile(
                      title: Text(
                        appState.t('blur_previews'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        appState.t('blur_previews_desc'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: appState.blurImages,
                      onChanged: appState.setBlurImages,
                    ),
                    const Divider(height: 1, color: VelvetColors.border),
                    SwitchListTile(
                      title: Text(
                        appState.t('hide_switcher'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        appState.t('hide_switcher_desc'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: appState.hideInSwitcher,
                      onChanged: appState.setHideInSwitcher,
                    ),
                    const Divider(height: 1, color: VelvetColors.border),
                    SwitchListTile(
                      title: Text(
                        appState.t('haptics'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        appState.t('haptics_desc'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: appState.hapticsEnabled,
                      onChanged: appState.setHapticsEnabled,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Partner Profile Card (Proper 40px button height)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                title: Text(
                  '${appState.partnerOne} ♥ ${appState.partnerTwo}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: VelvetColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${appState.triedIds.length}/53 • ${appState.wishlistIds.length} ${appState.t('saved')}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () => _showPartnerDialog(context, appState),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(76, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: Text(
                      appState.t('edit'),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Reset Data Card (Proper 40px button height)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                title: Text(
                  appState.t('reset_history'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: VelvetColors.danger,
                  ),
                ),
                subtitle: Text(
                  appState.t('reset_history_desc'),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () => _confirmReset(context, appState),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: VelvetColors.danger,
                      side: const BorderSide(color: VelvetColors.danger),
                      minimumSize: const Size(76, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: Text(
                      appState.t('reset'),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? VelvetColors.primary : VelvetColors.background,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected ? VelvetColors.primary : VelvetColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : VelvetColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}