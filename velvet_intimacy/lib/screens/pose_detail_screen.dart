import 'package:flutter/material.dart';
import '../models/pose_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_press_scale.dart';
import '../widgets/pose_image_view.dart';

class PoseDetailScreen extends StatefulWidget {
  final PoseModel pose;

  const PoseDetailScreen({super.key, required this.pose});

  @override
  State<PoseDetailScreen> createState() => _PoseDetailScreenState();
}

class _PoseDetailScreenState extends State<PoseDetailScreen> {
  late final TextEditingController _noteController;
  bool _initializedNote = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedNote) {
      final appState = AppStateScope.of(context);
      _noteController.text = appState.poseNotes[widget.pose.id] ?? '';
      _initializedNote = true;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final pose = widget.pose;
    final isWishlisted = appState.wishlistIds.contains(pose.id);
    final isTried = appState.triedIds.contains(pose.id);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: VelvetColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          pose.name,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          IconButton(
            onPressed: () => appState.toggleWishlist(pose.id),
            icon: Icon(
              isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: VelvetColors.primary,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Hero(
                  tag: 'pose_img_${pose.id}',
                  child: PoseImageView(
                    pose: pose,
                    height: 235,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          pose.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: VelvetColors.primarySoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            pose.code,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: VelvetColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _DetailChip(label: appState.t('cat_${pose.category}')),
                        _DetailChip(label: appState.t('diff_${pose.difficulty}')),
                        _DetailChip(
                          label: '${appState.t('intimacy')} ${pose.intimacy}/5',
                          accent: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      pose.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appState.t('how_to_enjoy'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ...pose.steps.asMap().entries.map((entry) {
                      final stepNum = entry.key + 1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: VelvetColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$stepNum',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                entry.value,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.45,
                                  color: VelvetColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: VelvetColors.surfaceTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.tips_and_updates_outlined,
                            size: 16,
                            color: VelvetColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${appState.t('pro_tip')}: ${pose.tip}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: VelvetColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          appState.t('partners_note'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          '${appState.partnerOne} & ${appState.partnerTwo}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _noteController,
                      maxLines: 2,
                      onChanged: (val) => appState.savePoseNote(pose.id, val),
                      decoration: InputDecoration(
                        hintText: appState.t('note_hint'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedPressScale(
                            onTap: () => appState.toggleTried(pose.id),
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: () => appState.toggleTried(pose.id),
                                icon: Icon(
                                  isTried
                                      ? Icons.check_circle_rounded
                                      : Icons.check_circle_outline_rounded,
                                  size: 17,
                                  color: isTried
                                      ? VelvetColors.success
                                      : VelvetColors.primary,
                                ),
                                label: Text(
                                  isTried
                                      ? appState.t('tried')
                                      : appState.t('mark_tried'),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AnimatedPressScale(
                            onTap: () {
                              appState.addToWishlist(pose.id);
                              if (!appState.isTimerRunning) {
                                appState.toggleTimer();
                              }
                            },
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  appState.addToWishlist(pose.id);
                                  if (!appState.isTimerRunning) {
                                    appState.toggleTimer();
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: VelvetColors.primary,
                                      content: Text('${pose.name} ♥'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.favorite_rounded, size: 16),
                                label: Text(appState.t('try_tonight')),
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
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final String label;
  final bool accent;

  const _DetailChip({required this.label, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent ? VelvetColors.primarySoft : VelvetColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent ? VelvetColors.primarySoft : VelvetColors.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: accent ? VelvetColors.primary : VelvetColors.textSecondary,
        ),
      ),
    );
  }
}