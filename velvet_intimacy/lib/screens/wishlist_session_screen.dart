import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/poses_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/pose_image_view.dart';
import 'pose_detail_screen.dart';

class WishlistSessionScreen extends StatefulWidget {
  const WishlistSessionScreen({super.key});

  @override
  State<WishlistSessionScreen> createState() => _WishlistSessionScreenState();
}

class _WishlistSessionScreenState extends State<WishlistSessionScreen> {
  final _ideaController = TextEditingController();
  static const List<int> _presetMinutes = [10, 15, 30, 45];

  @override
  void dispose() {
    _ideaController.dispose();
    super.dispose();
  }

  void _addIdea(AppState appState) {
    final text = _ideaController.text.trim();
    if (text.isEmpty) return;
    appState.addCustomIdea(text);
    _ideaController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final wishlistedPoses = PosesData.allPoses
        .where((p) => appState.wishlistIds.contains(p.id))
        .toList();

    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appState.t('wishlist_session'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 14),

            // Session Timer Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appState.t('session_timer'),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                appState.isTimerRunning
                                    ? appState.t('timer_running')
                                    : appState.t('timer_idle'),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          appState.formattedTimer,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: VelvetColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: appState.timerProgress.clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: VelvetColors.primarySoft,
                        valueColor: const AlwaysStoppedAnimation(VelvetColors.primary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: _presetMinutes.map((mins) {
                        final selected = appState.selectedMinutes == mins;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => appState.setTimerMinutes(mins),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? VelvetColors.primary
                                    : VelvetColors.surfaceTint,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                '${mins}m',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : VelvetColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: appState.resetTimer,
                              child: Text(appState.t('reset')),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: appState.toggleTimer,
                              icon: Icon(
                                appState.isTimerRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 18,
                              ),
                              label: Text(
                                appState.isTimerRunning
                                    ? appState.t('pause_session')
                                    : appState.t('start_session'),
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

            const SizedBox(height: 18),

            // Tonight's Checklist
            Row(
              children: [
                Text(
                  appState.t('tonights_checklist'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  '${appState.checklist.where((c) => c.completed).length}/${appState.checklist.length} ${appState.t('done')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: appState.checklist.asMap().entries.map((entry) {
                  final item = entry.value;
                  final isLast = entry.key == appState.checklist.length - 1;
                  return Column(
                    children: [
                      ListTile(
                        dense: true,
                        onTap: () => appState.toggleChecklistItem(item.id),
                        leading: Icon(
                          item.completed
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: item.completed
                              ? VelvetColors.primary
                              : VelvetColors.textSecondary,
                          size: 20,
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            decoration: item.completed
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: item.completed
                                ? VelvetColors.textSecondary
                                : VelvetColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!isLast)
                        const Divider(height: 1, color: VelvetColors.border),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 18),

            // Couple Wishlist
            Row(
              children: [
                Text(
                  appState.t('couple_wishlist'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  '${wishlistedPoses.length} ${appState.t('saved')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (wishlistedPoses.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Center(
                    child: Text(
                      '♥',
                      style: TextStyle(
                        fontSize: 18,
                        color: VelvetColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
            else
              ...wishlistedPoses.map((pose) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PoseDetailScreen(pose: pose),
                        ),
                      ),
                      leading: SizedBox(
                        width: 50,
                        height: 50,
                        child: PoseImageView(
                          pose: pose,
                          compact: true,
                          allowPeek: false,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      title: Text(
                        pose.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: VelvetColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${pose.code} • ${appState.t('cat_${pose.category}')}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: VelvetColors.textSecondary,
                        ),
                      ),
                      trailing: SizedBox(
                        height: 38,
                        child: OutlinedButton(
                          onPressed: () => appState.toggleWishlist(pose.id),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(74, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(
                            appState.t('remove'),
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),

            const SizedBox(height: 16),

            // Private Ideas Input
            Text(
              appState.t('private_ideas'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: TextField(
                              controller: _ideaController,
                              onSubmitted: (_) => _addIdea(appState),
                              decoration: InputDecoration(
                                hintText: appState.t('add_idea_hint'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _addIdea(appState),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(76, 48),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            child: Text(appState.t('add')),
                          ),
                        ),
                      ],
                    ),
                    if (appState.customIdeas.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ...appState.customIdeas.asMap().entries.map((entry) {
                        return ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                          leading: const Icon(
                            Icons.favorite_outline_rounded,
                            size: 16,
                            color: VelvetColors.primary,
                          ),
                          title: Text(
                            entry.value,
                            style: const TextStyle(
                              fontSize: 13,
                              color: VelvetColors.textPrimary,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: VelvetColors.textSecondary,
                            ),
                            onPressed: () => appState.removeCustomIdea(entry.key),
                          ),
                        );
                      }),
                    ],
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