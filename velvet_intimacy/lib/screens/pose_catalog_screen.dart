import 'package:flutter/material.dart';
import '../data/poses_data.dart';
import '../models/pose_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_press_scale.dart';
import '../widgets/pose_image_view.dart';
import 'pose_detail_screen.dart';

class PoseCatalogScreen extends StatefulWidget {
  const PoseCatalogScreen({super.key});

  @override
  State<PoseCatalogScreen> createState() => _PoseCatalogScreenState();
}

class _PoseCatalogScreenState extends State<PoseCatalogScreen> {
  String _selectedCategory = 'All';
  String _query = '';
  bool _onlyTried = false;

  List<PoseModel> _filteredPoses(AppState appState) {
    return PosesData.allPoses.where((pose) {
      final matchesCat =
          _selectedCategory == 'All' || pose.category == _selectedCategory;
      final matchesQuery = _query.isEmpty ||
          pose.name.toLowerCase().contains(_query.toLowerCase()) ||
          pose.category.toLowerCase().contains(_query.toLowerCase()) ||
          pose.code.contains(_query);
      final matchesTried = !_onlyTried || appState.triedIds.contains(pose.id);
      return matchesCat && matchesQuery && matchesTried;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final poses = _filteredPoses(appState);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      appState.t('pose_catalog'),
                      style: Theme.of(context).textTheme.headlineMedium,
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
                        '${poses.length} / 53 ${appState.t('poses_count')}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: VelvetColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (val) => setState(() => _query = val),
                  decoration: InputDecoration(
                    hintText: appState.t('search_hint'),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 19,
                      color: VelvetColors.textSecondary,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        appState.triggerHaptic();
                        setState(() => _onlyTried = !_onlyTried);
                      },
                      icon: Icon(
                        _onlyTried
                            ? Icons.check_circle_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 20,
                        color: _onlyTried
                            ? VelvetColors.success
                            : VelvetColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: PosesData.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = PosesData.categories[index];
                      final selected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () {
                          appState.triggerHaptic();
                          setState(() => _selectedCategory = cat);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? VelvetColors.primary
                                : VelvetColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? VelvetColors.primary
                                  : VelvetColors.border,
                            ),
                          ),
                          child: Text(
                            appState.t('cat_$cat'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : VelvetColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        if (poses.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                appState.t('no_poses_match'),
                style: const TextStyle(color: VelvetColors.textSecondary),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.77,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return _CatalogPoseCard(pose: poses[index], index: index);
                },
                childCount: poses.length,
              ),
            ),
          ),
      ],
    );
  }
}

class _CatalogPoseCard extends StatelessWidget {
  final PoseModel pose;
  final int index;

  const _CatalogPoseCard({required this.pose, required this.index});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isWishlisted = appState.wishlistIds.contains(pose.id);
    final isTried = appState.triedIds.contains(pose.id);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 260 + ((index % 6) * 45)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: AnimatedPressScale(
        onTap: () {
          appState.triggerHaptic();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PoseDetailScreen(pose: pose)),
          );
        },
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      pose.code,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: VelvetColors.textSecondary,
                      ),
                    ),
                    if (isTried) ...[
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.verified_rounded,
                        size: 13,
                        color: VelvetColors.success,
                      ),
                    ],
                    const Spacer(),
                    GestureDetector(
                      onTap: () => appState.toggleWishlist(pose.id),
                      child: Icon(
                        isWishlisted
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                        color: isWishlisted
                            ? VelvetColors.primary
                            : VelvetColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Hero(
                    tag: 'pose_img_${pose.id}',
                    child: PoseImageView(
                      pose: pose,
                      compact: true,
                      allowPeek: false,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pose.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: VelvetColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${appState.t('cat_${pose.category}')} • ${appState.t('diff_${pose.difficulty}')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: VelvetColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}