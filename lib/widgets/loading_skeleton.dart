import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Animasi denyut halus untuk skeleton loader tanpa package eksternal.
class SkeletonPulse extends StatefulWidget {
  final Widget Function(BuildContext context, double opacity) builder;

  const SkeletonPulse({super.key, required this.builder});

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final opacity = 0.4 + (_ctrl.value * 0.5);
        return widget.builder(context, opacity);
      },
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFEBE2E6),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Skeleton list untuk halaman daftar (buku, anggota, pinjaman).
class SkeletonList extends StatelessWidget {
  final int count;
  final EdgeInsets padding;
  final bool shrinkWrap;

  const SkeletonList({
    super.key,
    this.count = 5,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.shrinkWrap = false,
  });

  Widget _item() => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: AppTheme.borderHalus),
        ),
        child: const Row(
          children: [
            SkeletonBox(width: 46, height: 46, radius: 14),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 15, radius: 6),
                  SizedBox(height: 8),
                  SkeletonBox(width: 150, height: 12, radius: 6),
                ],
              ),
            ),
            SizedBox(width: 12),
            SkeletonBox(width: 68, height: 26, radius: 20),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      builder: (_, opacity) => Opacity(
        opacity: opacity,
        child: shrinkWrap
            ? Padding(
                padding: padding,
                child: Column(
                  children: List.generate(count, (_) => _item()),
                ),
              )
            : ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: padding,
                itemCount: count,
                itemBuilder: (_, __) => _item(),
              ),
      ),
    );
  }
}

/// Skeleton grid untuk dashboard statistik dan katalog buku.
class SkeletonGrid extends StatelessWidget {
  final int count;
  final double childAspectRatio;
  final bool shrinkWrap;
  final EdgeInsets padding;

  const SkeletonGrid({
    super.key,
    this.count = 4,
    this.childAspectRatio = 1.25,
    this.shrinkWrap = false,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      builder: (_, opacity) => Opacity(
        opacity: opacity,
        child: GridView.builder(
          padding: padding,
          shrinkWrap: shrinkWrap,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: count,
          itemBuilder: (_, __) => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.borderHalus),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 32, height: 32, radius: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 72, height: 22, radius: 6),
                    SizedBox(height: 8),
                    SkeletonBox(width: 100, height: 12, radius: 6),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Animasi fade-in dan geser ringan saat kartu muncul.
class FadeInCard extends StatelessWidget {
  final int index;
  final Widget child;

  const FadeInCard({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delayMs = (index.clamp(0, 6)) * 35;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 240 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - v)),
          child: c,
        ),
      ),
      child: child,
    );
  }
}
