import 'package:material_ui/material_ui.dart';
import '../core/app_colors.dart';

class PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;
  final Color backgroundColor;

  const PinnedHeaderDelegate({
    required this.height,
    required this.child,
    this.backgroundColor = AppColors.white,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: backgroundColor,
      elevation: overlapsContent ? 2 : 0,
      shadowColor: const Color(0x14000000),
      child: SizedBox(height: height, child: child),
    );
  }

  @override
  bool shouldRebuild(covariant PinnedHeaderDelegate oldDelegate) => true;
}
