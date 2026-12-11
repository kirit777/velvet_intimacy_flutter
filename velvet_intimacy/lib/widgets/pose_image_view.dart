import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/pose_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class PoseImageView extends StatefulWidget {
  final PoseModel pose;
  final double? height;
  final double? width;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final bool allowPeek;
  final bool compact;

  const PoseImageView({
    super.key,
    required this.pose,
    this.height,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.fit = BoxFit.contain,
    this.allowPeek = true,
    this.compact = false,
  });

  @override
  State<PoseImageView> createState() => _PoseImageViewState();
}

class _PoseImageViewState extends State<PoseImageView> {
  bool _peeking = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final shouldBlur = appState.blurImages && !_peeking;

    final imageContent = Container(
      height: widget.height,
      width: widget.width ?? double.infinity,
      decoration: BoxDecoration(
        color: VelvetColors.surfaceTint,
        borderRadius: widget.borderRadius,
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsets.all(widget.compact ? 8 : 14),
              child: Image.asset(
                widget.pose.assetPath,
                fit: widget.fit,
                errorBuilder: (context, error, stackTrace) {
                  return _EditorialFallbackArtwork(
                    pose: widget.pose,
                    compact: widget.compact,
                  );
                },
              ),
            ),
            if (shouldBlur)
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  color: VelvetColors.surfaceTint.withValues(alpha: 0.45),
                  alignment: Alignment.center,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.compact ? 8 : 12,
                      vertical: widget.compact ? 4 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: VelvetColors.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: VelvetColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.visibility_off_outlined,
                          size: widget.compact ? 12 : 14,
                          color: VelvetColors.primary,
                        ),
                        if (!widget.compact) ...[
                          const SizedBox(width: 6),
                          const Text(
                            'Hold to reveal',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: VelvetColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (!widget.allowPeek || !appState.blurImages) {
      return imageContent;
    }

    return GestureDetector(
      onLongPressStart: (_) => setState(() => _peeking = true),
      onLongPressEnd: (_) => setState(() => _peeking = false),
      child: imageContent,
    );
  }
}

class _EditorialFallbackArtwork extends StatelessWidget {
  final PoseModel pose;
  final bool compact;

  const _EditorialFallbackArtwork({
    required this.pose,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WatercolorGlowPainter(seed: pose.id),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(compact ? 8 : 14),
              decoration: BoxDecoration(
                color: VelvetColors.surface.withValues(alpha: 0.86),
                shape: BoxShape.circle,
                border: Border.all(color: VelvetColors.primarySoft, width: 1.5),
              ),
              child: Icon(
                Icons.favorite_rounded,
                size: compact ? 18 : 28,
                color: VelvetColors.primary.withValues(alpha: 0.82),
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: 10),
              Text(
                pose.code,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: VelvetColors.primary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Add ${pose.assetPath.split('/').last}',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: VelvetColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WatercolorGlowPainter extends CustomPainter {
  final int seed;
  _WatercolorGlowPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rosePaint = Paint()
      ..color = VelvetColors.primary.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);

    final goldPaint = Paint()
      ..color = VelvetColors.goldAccent.withValues(alpha: 0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);

    final offsetX = (seed % 3 == 0) ? 0.35 : (seed % 3 == 1 ? 0.65 : 0.5);
    canvas.drawCircle(
      Offset(size.width * offsetX, size.height * 0.45),
      size.shortestSide * 0.36,
      rosePaint,
    );
    canvas.drawCircle(
      Offset(size.width * (1 - offsetX), size.height * 0.6),
      size.shortestSide * 0.28,
      goldPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _WatercolorGlowPainter oldDelegate) =>
      oldDelegate.seed != seed;
}