import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Soft elevated rounded card matching the EnatSafe mockups.
class EnatCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double borderRadius;
  final VoidCallback? onTap;
  final Border? border;

  const EnatCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = EnatColors.cardWhite,
    this.borderRadius = 22,
    this.onTap,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      border: border,
      boxShadow: [
        BoxShadow(
          color: EnatColors.deepPlum.withOpacity(0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Ink(
            decoration: decoration,
            padding: padding,
            child: child,
          ),
        ),
      );
    }

    return Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );
  }
}

/// Full-width or inline pill button (minimum 48px touch target).
class EnatPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final Color? color;
  final Color? textColor;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final double height;
  final bool expand;

  const EnatPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.color,
    this.textColor,
    this.trailingIcon,
    this.leadingIcon,
    this.height = 54,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? EnatColors.primaryPurple;
    final fgColor =
        textColor ?? (outlined ? bgColor : Colors.white);

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leadingIcon != null) ...[
          Icon(leadingIcon, size: 18, color: fgColor),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: EnatTheme.headingStyle(
              size: 15,
              weight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: 18, color: fgColor),
        ],
      ],
    );

    final style = outlined
        ? OutlinedButton.styleFrom(
            minimumSize: Size(expand ? double.infinity : 44, height),
            side: BorderSide(color: bgColor, width: 1.4),
            shape: const StadiumBorder(),
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22),
          )
        : ElevatedButton.styleFrom(
            minimumSize: Size(expand ? double.infinity : 44, height),
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            elevation: 0,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 22),
          );

    return outlined
        ? OutlinedButton(onPressed: onPressed, style: style, child: child)
        : ElevatedButton(onPressed: onPressed, style: style, child: child);
  }
}

/// Selectable pill chip with >= 44px height for accessibility.
class EnatChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const EnatChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? EnatColors.primaryPurple : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected
                  ? EnatColors.primaryPurple
                  : EnatColors.borderLight,
              width: 1.2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: EnatColors.primaryPurple.withOpacity(0.22),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ]
                : null,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: EnatTheme.bodyStyle(
                size: 13.5,
                weight: FontWeight.w600,
                color: selected ? Colors.white : EnatColors.deepPlum,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular white back button (>= 44px touch target).
class EnatBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool translucent;

  const EnatBackButton({
    super.key,
    required this.onPressed,
    this.translucent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Material(
        color: translucent
            ? Colors.white.withOpacity(0.16)
            : Colors.white,
        shape: const CircleBorder(),
        elevation: translucent ? 0 : 2,
        shadowColor: EnatColors.deepPlum.withOpacity(0.1),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              Icons.chevron_left_rounded,
              size: 26,
              color: translucent ? Colors.white : EnatColors.deepPlum,
            ),
          ),
        ),
      ),
    );
  }
}

/// Outlined red Quick exit pill button shown on every private screen.
class QuickExitButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const QuickExitButton({
    super.key,
    required this.onPressed,
    this.label = 'Quick exit',
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          backgroundColor: Colors.white,
          foregroundColor: EnatColors.dangerRed,
          side: const BorderSide(color: EnatColors.dangerRed, width: 1.2),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        child: Text(
          label,
          style: EnatTheme.bodyStyle(
            size: 13.5,
            weight: FontWeight.w600,
            color: EnatColors.dangerRed,
          ),
        ),
      ),
    );
  }
}

/// Standard private-screen header with Back button, Title, and Quick exit.
class EnatPrivateHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leadingBadge;
  final VoidCallback onBack;
  final VoidCallback onQuickExit;
  final String quickExitLabel;

  const EnatPrivateHeader({
    super.key,
    required this.title,
    required this.onBack,
    required this.onQuickExit,
    this.subtitle,
    this.leadingBadge,
    this.quickExitLabel = 'Quick exit',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          EnatBackButton(onPressed: onBack),
          const SizedBox(width: 12),
          if (leadingBadge != null) ...[
            leadingBadge!,
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EnatTheme.headingStyle(
                    size: 20,
                    weight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EnatTheme.bodyStyle(
                      size: 12.5,
                      color: EnatColors.mutedText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          QuickExitButton(
            onPressed: onQuickExit,
            label: quickExitLabel,
          ),
        ],
      ),
    );
  }
}

