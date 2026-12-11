import 'dart:math';
import 'package:flutter/material.dart';
import '../data/poses_data.dart';
import '../models/pose_model.dart';
import '../models/session_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_press_scale.dart';
import '../widgets/pose_image_view.dart';
import 'pose_detail_screen.dart';

class CoupleModeScreen extends StatefulWidget {
  const CoupleModeScreen({super.key});

  @override
  State<CoupleModeScreen> createState() => _CoupleModeScreenState();
}

class _CoupleModeScreenState extends State<CoupleModeScreen> {
  final _random = Random();
  late List<PoseModel> _deck;
  int _currentIndex = 0;
  final List<PoseModel> _matchedPoses = [];
  int _promptIndex = 0;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _buildFreshDeck();
  }

  void _buildFreshDeck() {
    final copy = List<PoseModel>.from(PosesData.allPoses)..shuffle(_random);
    _deck = copy.take(10).toList();
    _currentIndex = 0;
    _matchedPoses.clear();
    _dragOffset = Offset.zero;
    _promptIndex = _random.nextInt(PosesData.couplePrompts.length);
  }

  void _handleDecision({required bool liked}) {
    if (_currentIndex >= _deck.length) return;
    final appState = AppStateScope.of(context);
    appState.triggerHaptic(heavy: liked);

    final pose = _deck[_currentIndex];
    if (liked) {
      _matchedPoses.add(pose);
      appState.addToWishlist(pose.id);
    }

    setState(() {
      _dragOffset = Offset.zero;
      _currentIndex++;
    });
  }

  void _nextPrompt() {
    AppStateScope.of(context).triggerHaptic();
    setState(() {
      _promptIndex = (_promptIndex + 1) % PosesData.couplePrompts.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isComplete = _currentIndex >= _deck.length;
    final progress = _currentIndex / _deck.length;
    final MoodPrompt prompt = PosesData.couplePrompts[_promptIndex];

    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  appState.t('couple_mode'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                Text(
                  '${appState.partnerOne} ♥ ${appState.partnerTwo}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: VelvetColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          isComplete
                              ? appState.t('deck_complete')
                              : '${appState.t('round')} ${_currentIndex + 1} ${appState.t('of')} ${_deck.length}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: VelvetColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_matchedPoses.length} ${appState.t('selected')}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VelvetColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: VelvetColors.primarySoft,
                        valueColor: const AlwaysStoppedAnimation(VelvetColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (isComplete)
              _buildCompletionCard(appState)
            else
              _buildInteractiveCard(_deck[_currentIndex], appState),

            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: VelvetColors.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${appState.t('mood_spark')} • ${prompt.category.toUpperCase()}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: VelvetColors.primary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _nextPrompt,
                          style: TextButton.styleFrom(
                            foregroundColor: VelvetColors.primary,
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: Text(appState.t('new_prompt')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: Text(
                        prompt.prompt,
                        key: ValueKey(prompt.prompt),
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: VelvetColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveCard(PoseModel pose, AppState appState) {
    final rotation = (_dragOffset.dx / 300).clamp(-0.18, 0.18);
    final likeOpacity = (_dragOffset.dx / 110).clamp(0.0, 1.0);
    final passOpacity = (-_dragOffset.dx / 110).clamp(0.0, 1.0);

    return GestureDetector(
      onPanUpdate: (details) => setState(() => _dragOffset += details.delta),
      onPanEnd: (_) {
        if (_dragOffset.dx > 95) {
          _handleDecision(liked: true);
        } else if (_dragOffset.dx < -95) {
          _handleDecision(liked: false);
        } else {
          setState(() => _dragOffset = Offset.zero);
        }
      },
      child: AnimatedContainer(
        duration: _dragOffset == Offset.zero
            ? const Duration(milliseconds: 220)
            : Duration.zero,
        curve: Curves.easeOutBack,
        transform: Matrix4.identity()
          ..translate(_dragOffset.dx, _dragOffset.dy * 0.25)
          ..rotateZ(rotation),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PoseDetailScreen(pose: pose),
                        ),
                      ),
                      child: PoseImageView(pose: pose, height: 215),
                    ),
                    if (likeOpacity > 0.08)
                      Positioned(
                        top: 14,
                        left: 14,
                        child: Opacity(
                          opacity: likeOpacity,
                          child: _SwipeStamp(
                            label: appState.t('lets_try').toUpperCase(),
                            color: VelvetColors.success,
                          ),
                        ),
                      ),
                    if (passOpacity > 0.08)
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Opacity(
                          opacity: passOpacity,
                          child: _SwipeStamp(
                            label: appState.t('skip').toUpperCase(),
                            color: VelvetColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pose.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    Text(
                      '${pose.code} • ${appState.t('diff_${pose.difficulty}')}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: VelvetColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  pose.tagline,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: VelvetColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AnimatedPressScale(
                        onTap: () => _handleDecision(liked: false),
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => _handleDecision(liked: false),
                            child: Text(appState.t('skip')),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedPressScale(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PoseDetailScreen(pose: pose),
                          ),
                        ),
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PoseDetailScreen(pose: pose),
                              ),
                            ),
                            child: Text(appState.t('guide')),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: AnimatedPressScale(
                        onTap: () => _handleDecision(liked: true),
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _handleDecision(liked: true),
                            child: Text(appState.t('lets_try')),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionCard(AppState appState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: VelvetColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_rounded,
                size: 28,
                color: VelvetColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              appState.t('tonights_picks'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (_matchedPoses.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _matchedPoses.map((pose) {
                  return ActionChip(
                    backgroundColor: VelvetColors.surfaceTint,
                    side: const BorderSide(color: VelvetColors.border),
                    label: Text(
                      '${pose.code} ${pose.name}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: VelvetColors.primary,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PoseDetailScreen(pose: pose),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => setState(_buildFreshDeck),
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: Text(appState.t('deal_new_deck')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeStamp extends StatelessWidget {
  final String label;
  final Color color;

  const _SwipeStamp({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: VelvetColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}