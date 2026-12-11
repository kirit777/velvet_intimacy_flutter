import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class PinLockScreen extends StatefulWidget {
  final bool isSetupMode;

  const PinLockScreen({super.key, this.isSetupMode = false});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen>
    with SingleTickerProviderStateMixin {
  String _entered = '';
  String _firstPin = '';
  String _errorText = '';
  bool _useBiometricTab = false;
  bool _didInitTab = false;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitTab) {
      final appState = AppStateScope.of(context);
      _useBiometricTab = !widget.isSetupMode &&
          appState.biometricEnabled &&
          !appState.pinEnabled;
      _didInitTab = true;

      if (!widget.isSetupMode && appState.biometricEnabled) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _triggerBiometric();
        });
      }
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _triggerBiometric() async {
    final appState = AppStateScope.of(context);
    final ok = await appState.authenticateWithBiometrics();
    if (!ok && mounted) {
      setState(() {
        _errorText = appState.t('bio_unavailable');
      });
    }
  }

  void _triggerShake(String message) {
    setState(() {
      _errorText = message;
      _entered = '';
    });
    _shakeController.forward(from: 0);
  }

  void _onDigitTap(String digit) {
    final appState = AppStateScope.of(context);
    if (_entered.length >= 4) return;
    appState.triggerHaptic();

    setState(() {
      _errorText = '';
      _entered += digit;
    });

    if (_entered.length == 4) {
      Future.delayed(const Duration(milliseconds: 140), () {
        if (!mounted) return;
        if (widget.isSetupMode) {
          if (_firstPin.isEmpty) {
            setState(() {
              _firstPin = _entered;
              _entered = '';
            });
          } else if (_firstPin == _entered) {
            appState.setPin(_entered);
            Navigator.of(context).pop(true);
          } else {
            _firstPin = '';
            _triggerShake('PINs did not match');
          }
        } else {
          if (_entered == appState.pinCode) {
            appState.triggerHaptic(heavy: true);
            appState.unlockApp();
          } else {
            appState.triggerHaptic(heavy: true);
            _triggerShake('Incorrect PIN');
          }
        }
      });
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    AppStateScope.of(context).triggerHaptic();
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final showBothTabs = !widget.isSetupMode &&
        appState.pinEnabled &&
        appState.biometricEnabled;

    final title = widget.isSetupMode
        ? (_firstPin.isEmpty ? appState.t('create_pin') : appState.t('confirm_pin'))
        : appState.t('lock_title');

    return Scaffold(
      appBar: widget.isSetupMode
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: VelvetColors.textPrimary,
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: VelvetColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _useBiometricTab
                      ? Icons.fingerprint_rounded
                      : Icons.lock_outline_rounded,
                  size: 30,
                  color: VelvetColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: VelvetColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                appState.t('lock_subtitle'),
                style: const TextStyle(
                  fontSize: 13.5,
                  color: VelvetColors.textSecondary,
                ),
              ),

              // Two-option Switcher (4-Digit PIN | Face / Fingerprint)
              if (showBothTabs) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: VelvetColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: VelvetColors.border),
                  ),
                  child: Row(
                    children: [
                      _LockOptionTab(
                        icon: Icons.dialpad_rounded,
                        label: appState.t('pin_tab'),
                        selected: !_useBiometricTab,
                        onTap: () => setState(() {
                          _useBiometricTab = false;
                          _errorText = '';
                        }),
                      ),
                      _LockOptionTab(
                        icon: Icons.fingerprint_rounded,
                        label: appState.t('bio_tab'),
                        selected: _useBiometricTab,
                        onTap: () {
                          setState(() {
                            _useBiometricTab = true;
                            _errorText = '';
                          });
                          _triggerBiometric();
                        },
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              if (_useBiometricTab) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.fingerprint_rounded,
                                size: 42, color: VelvetColors.primary),
                            SizedBox(width: 18),
                            Icon(Icons.face_rounded,
                                size: 42, color: VelvetColors.primary),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _triggerBiometric,
                            icon: const Icon(Icons.verified_user_outlined, size: 18),
                            label: Text(appState.t('tap_to_unlock')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _errorText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: VelvetColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ] else ...[
                AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    final dx = _shakeController.isAnimating
                        ? (12 * (0.5 - (_shakeController.value * 4 % 1)).abs() - 3)
                        : 0.0;
                    return Transform.translate(offset: Offset(dx, 0), child: child);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final filled = i < _entered.length;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled ? VelvetColors.primary : Colors.transparent,
                          border: Border.all(
                            color: filled ? VelvetColors.primary : VelvetColors.border,
                            width: 2,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 20,
                  child: Text(
                    _errorText,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: VelvetColors.danger,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildKeypad(showBioShortcut: !widget.isSetupMode && appState.biometricEnabled),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad({required bool showBioShortcut}) {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      [showBioShortcut ? 'bio' : '', '0', 'back'],
    ];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              if (key.isEmpty) return const SizedBox(width: 68, height: 68);
              if (key == 'bio') {
                return SizedBox(
                  width: 68,
                  height: 68,
                  child: IconButton(
                    onPressed: _triggerBiometric,
                    icon: const Icon(
                      Icons.fingerprint_rounded,
                      size: 30,
                      color: VelvetColors.primary,
                    ),
                  ),
                );
              }
              if (key == 'back') {
                return SizedBox(
                  width: 68,
                  height: 68,
                  child: IconButton(
                    onPressed: _onBackspace,
                    icon: const Icon(
                      Icons.backspace_outlined,
                      color: VelvetColors.textPrimary,
                    ),
                  ),
                );
              }
              return Material(
                color: VelvetColors.surface,
                shape: const CircleBorder(
                  side: BorderSide(color: VelvetColors.border),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _onDigitTap(key),
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: Center(
                      child: Text(
                        key,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: VelvetColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _LockOptionTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LockOptionTab({
    required this.icon,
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
          height: 42,
          decoration: BoxDecoration(
            color: selected ? VelvetColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : VelvetColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : VelvetColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}