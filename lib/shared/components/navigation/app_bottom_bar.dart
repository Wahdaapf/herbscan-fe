import 'dart:ui';
import 'package:flutter/material.dart';
import '../colors/app_colors.dart';
import '../icons/app_scan_icon.dart';

class AppBottomBarItem {
  final IconData icon;
  final String? tooltip;
  final double? size;

  const AppBottomBarItem({
    required this.icon,
    this.tooltip,
    this.size,
  });
}

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final VoidCallback? onScanTap;
  final List<AppBottomBarItem>? items;
  final IconData? scanIcon;
  final Widget? scanWidget;

  const AppBottomBar({
    super.key,
    this.currentIndex = 0,
    this.onTap,
    this.onScanTap,
    this.items,
    this.scanIcon,
    this.scanWidget,
  });

  static const List<AppBottomBarItem> defaultItems = [
    AppBottomBarItem(icon: Icons.home_outlined, tooltip: 'Beranda', size: 26),
    AppBottomBarItem(icon: Icons.format_list_bulleted_rounded, tooltip: 'Katalog', size: 24),
    AppBottomBarItem(icon: Icons.newspaper_outlined, tooltip: 'Artikel', size: 24),
    AppBottomBarItem(icon: Icons.bookmark_border_rounded, tooltip: 'Tersimpan', size: 24),
  ];

  @override
  Widget build(BuildContext context) {
    final navItems = items ?? defaultItems;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return SizedBox(
      height: 56,
      child: Center(
        child: SizedBox(
          width: screenWidth * 0.8,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
            // Pill Navigation Bar (Frosted Glass / Translucent)
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    height: 56,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.75),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(navItems.length, (index) {
                        final item = navItems[index];
                        return _NavItem(
                          icon: item.icon,
                          tooltip: item.tooltip,
                          size: item.size ?? 24,
                          isSelected: currentIndex == index,
                          onTap: () => onTap?.call(index),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Scanner Action Button
            _ScanButton(
              onTap: onScanTap,
              icon: scanIcon,
              iconWidget: scanWidget,
            ),
          ],
        ),
      ),
    ),
  );
}
}

class _NavItem extends StatefulWidget {
  final IconData icon;
  final String? tooltip;
  final bool isSelected;
  final double size;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    this.tooltip,
    required this.isSelected,
    this.size = 24,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final inactiveColor =
        _isHovered ? AppColors.mainGreen : const Color(0xFF2C392E);

    final itemWidget = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: widget.isSelected
                ? const Color(0xFF2E3D32)
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              widget.icon,
              color: widget.isSelected ? AppColors.white : inactiveColor,
              size: widget.size,
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        child: itemWidget,
      );
    }

    return itemWidget;
  }
}

class _ScanButton extends StatefulWidget {
  final VoidCallback? onTap;
  final IconData? icon;
  final Widget? iconWidget;

  const _ScanButton({
    this.onTap,
    this.icon,
    this.iconWidget,
  });

  @override
  State<_ScanButton> createState() => _ScanButtonState();
}

class _ScanButtonState extends State<_ScanButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.mainGreen,
                  AppColors.midGreen,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mainGreen.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: widget.iconWidget ??
                  (widget.icon != null &&
                          widget.icon != Icons.crop_free_rounded &&
                          widget.icon != Icons.qr_code_scanner_rounded
                      ? Icon(
                          widget.icon,
                          size: 26,
                          color: AppColors.white,
                        )
                      : const AppScanIcon(
                          size: 26,
                          color: AppColors.white,
                        )),
            ),
          ),
        ),
      ),
    );
  }
}
