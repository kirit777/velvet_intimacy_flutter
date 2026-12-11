import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../screens/privacy_settings_screen.dart';
import 'language_picker_sheet.dart';

class VelvetTopBar extends StatelessWidget {
  const VelvetTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final lang = appState.currentLanguage;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: VelvetColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            appState.appDisplayTitle,
            style: GoogleFonts.playfairDisplay(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: VelvetColors.primary,
            ),
          ),
          if (appState.isTimerRunning) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: VelvetColors.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer_rounded, size: 12, color: VelvetColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    appState.formattedTimer,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: VelvetColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Spacer(),
          // Direct Language Selector Pill
          Material(
            color: VelvetColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: const BorderSide(color: VelvetColors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: () => showLanguagePickerSheet(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(lang.flag, style: const TextStyle(fontSize: 15)),
                    const SizedBox(width: 5),
                    Text(
                      lang.code.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: VelvetColors.textPrimary,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: VelvetColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: VelvetColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: const BorderSide(color: VelvetColors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: () {
                appState.triggerHaptic();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrivacySettingsScreen(),
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(8.5),
                child: Icon(
                  Icons.shield_outlined,
                  size: 18,
                  color: VelvetColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}