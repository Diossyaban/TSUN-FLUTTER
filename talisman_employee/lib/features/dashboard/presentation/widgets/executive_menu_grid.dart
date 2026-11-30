import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/menu_item.dart';
import 'menu_icons.dart';

/// §4.3 Executive Menu grid — `repeat(auto-fit, minmax(92px, 1fr))`,
/// gap 19.2 × 12, fixed 3 columns at ≤420px.
class ExecutiveMenuGrid extends StatelessWidget {
  const ExecutiveMenuGrid({
    super.key,
    required this.items,
    required this.onSelect,
  });

  final List<MenuItem> items;
  final ValueChanged<MenuItem> onSelect;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 24.8,
      padding: const EdgeInsets.symmetric(horizontal: 17.6, vertical: 20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x85FFFFFF), Color(0x1AFFFFFF)],
        stops: [0.0, 0.1],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          var columns = ((width + 12) / (92 + 12)).floor();
          if (width <= 380) {
            columns = 3;
          } else {
            columns = columns.clamp(3, 6);
          }
          final itemWidth = (width - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 19.2,
            children: [
              for (final item in items)
                SizedBox(
                  width: itemWidth,
                  child: _MenuTile(
                    item: item,
                    onTap: () => onSelect(item),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuTile extends StatefulWidget {
  const _MenuTile({required this.item, required this.onTap});

  final MenuItem item;
  final VoidCallback onTap;

  @override
  State<_MenuTile> createState() => _MenuTileState();
}

class _MenuTileState extends State<_MenuTile> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final asset = MenuIcons.assetFor(widget.item.menuName);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutQuint,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutQuint,
            transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.4),
              color: _hovered ? AppColors.plumAlpha(0.05) : null,
            ),
            child: Column(
              children: [
                IconPedestal(asset: asset),
                const SizedBox(height: 8.8),
                Text(
                  widget.item.menuName,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.menuLabel,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class IconPedestal extends StatelessWidget {
  const IconPedestal({super.key, this.asset, this.icon});

  final String? asset;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.plumAlpha(0.16),
            AppColors.whiteAlpha(0.42),
            AppColors.plumAlpha(0.12),
          ],
          stops: const [0.0, 0.25, 0.85],
        ),
        border: Border.all(
          color: AppColors.plumAlpha(0.16),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.plumAlpha(0.16),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: asset == null
          ? Icon(
              icon ?? FontAwesomeIcons.gem,
              size: 26,
              color: AppColors.plumAlpha(0.65),
            )
          : Image.asset(
              asset!,
              width: 44,
              height: 44,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              errorBuilder: (context, error, stack) => Icon(
                icon ?? FontAwesomeIcons.gem,
                size: 26,
                color: AppColors.plumAlpha(0.65),
              ),
            ),
    );
  }
}
