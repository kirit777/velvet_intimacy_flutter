import 'dart:math';
import 'package:flutter/material.dart';
import '../data/poses_data.dart';
import '../models/pose_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_press_scale.dart';
import '../widgets/pose_image_view.dart';
import 'pose_detail_screen.dart';

class RandomPoseScreen extends StatefulWidget {
  const RandomPoseScreen({super.key});

  @override
  State<RandomPoseScreen> createState() => _RandomPoseScreenState();
}

class _RandomPoseScreenState extends State<RandomPoseScreen>
    with SingleTickerProviderStateMixin {
  final _random = Random();
  String _selectedDifficulty = 'All';
  late PoseModel _currentPose;
  final List<PoseModel> _recentHistory = [];
  late final AnimationController _flipController;
  bool _isSpinning = false;

  @override
  void initState() {
    super.initState();
    _currentPose = PosesData.allPoses.first;
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  List<PoseModel> get _filteredPool {
    if (_selectedDifficulty == 'All') return PosesData.allPoses;
    return PosesData.allPoses
        .where((p) => p.difficulty == _selectedDifficulty)
        .toList();
  }

  Future<void> _spinNewPose() async {
    if (_isSpinning) return;
    final appState = AppStateScope.of(context);
    appState.triggerHaptic(heavy: true);

    final pool = _filteredPool;
    if (pool.isEmpty) return;

    PoseModel next = pool[_random.nextInt(pool.length)];
    if (pool.length > 1) {
      while (next.id == _currentPose.id) {
        next = pool[_random.nextInt(pool.length)];
      }
    }

    setState(() => _isSpinning = true);
    await _flipController.forward(from: 0);
    setState(() {
      if (!_recentHistory.any((p) => p.id == _currentPose.id)) {
        _recentHistory.insert(0, _currentPose);
        if (_recentHistory.length > 6) _recentHistory.removeLast();
      }
      _currentPose = next;
    });
    await _flipController.reverse();
    if (mounted) setState(() => _isSpinning = false);
  }

  void _openDetail(PoseModel pose) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PoseDetailScreen(pose: pose)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isWishlisted = appState.wishlistIds.contains(_currentPose.id);

    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  appState.t('random_pose'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                Text(
                  '${_filteredPool.length} ${appState.t('ready')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: PosesData.difficulties.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final diff = PosesData.difficulties[index];
                  final selected = _selectedDifficulty == diff;
                  return GestureDetector(
                    onTap: () {
                      appState.triggerHaptic();
                      setState(() {
                        _selectedDifficulty = diff;
                        if (_selectedDifficulty != 'All' &&
                            _currentPose.difficulty != _selectedDifficulty) {
                          _currentPose = _filteredPool.first;
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? VelvetColors.primary : VelvetColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? VelvetColors.primary : VelvetColors.border,
                        ),
                      ),
                      child: Text(
                        appState.t('diff_$diff'),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : VelvetColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            AnimatedBuilder(
              animation: _flipController,
              builder: (context, child) {
                final angle = _flipController.value * (pi / 2);
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(angle),
                  child: child,
                );
              },
              child: Card(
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
                              '${_currentPose.code} • ${appState.t('cat_${_currentPose.category}')}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: VelvetColors.primary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => appState.toggleWishlist(_currentPose.id),
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, anim) =>
                                  ScaleTransition(scale: anim, child: child),
                              child: Icon(
                                isWishlisted
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey(isWishlisted),
                                color: VelvetColors.primary,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currentPose.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => _openDetail(_currentPose),
                        child: Hero(
                          tag: 'pose_img_${_currentPose.id}',
                          child: PoseImageView(
                            pose: _currentPose,
                            height: 215,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _currentPose.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: VelvetColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: VelvetColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 15,
                              color: VelvetColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _currentPose.tip,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: VelvetColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _MetaBadge(
                            label: appState.t('level'),
                            value: appState.t('diff_${_currentPose.difficulty}'),
                          ),
                          const SizedBox(width: 10),
                          _MetaBadge(
                            label: appState.t('intimacy'),
                            value:
                                '${'♥' * _currentPose.intimacy}${'♡' * (5 - _currentPose.intimacy)}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Fixed-height 48px Action Row
            Row(
              children: [
                Expanded(
                  child: AnimatedPressScale(
                    onTap: () => _openDetail(_currentPose),
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _openDetail(_currentPose),
                        icon: const Icon(Icons.menu_book_rounded, size: 17),
                        label: Text(
                          appState.t('how_to_enjoy'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: AnimatedPressScale(
                    onTap: _spinNewPose,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _spinNewPose,
                        icon: const Icon(Icons.casino_rounded, size: 18),
                        label: Text(
                          appState.t('spin_new_pose'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (_recentHistory.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                appState.t('recently_spun'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 68,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _recentHistory.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final pose = _recentHistory[index];
                    return GestureDetector(
                      onTap: () => _openDetail(pose),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: VelvetColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: VelvetColors.border),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: PoseImageView(
                                pose: pose,
                                compact: true,
                                allowPeek: false,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pose.name,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: VelvetColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${pose.code} • ${appState.t('diff_${pose.difficulty}')}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: VelvetColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  final String label;
  final String value;

  const _MetaBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: VelvetColors.surfaceTint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                color: VelvetColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: VelvetColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}