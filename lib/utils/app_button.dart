import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? icon;
  final bool isLoading;
  final bool isFullWidth;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  const AppButton.primary({
    super.key,
    required this.text,
    this.onPressed,
    this.size = AppButtonSize.large,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.text,
    this.onPressed,
    this.size = AppButtonSize.large,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.danger({
    super.key,
    required this.text,
    this.onPressed,
    this.size = AppButtonSize.large,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  }) : variant = AppButtonVariant.danger;

  const AppButton.outlined({
    super.key,
    required this.text,
    this.onPressed,
    this.size = AppButtonSize.large,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.small({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
  }) : size = AppButtonSize.small;

  bool get _isEnabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    // Outlined variant uses a completely different build path
    if (variant == AppButtonVariant.outlined) {
      return _buildOutlinedButton();
    }

    final gradientColors = _getGradientColors();
    final textColor = _getTextColor();
    final shadowColor = _getShadowColor();
    final padding = _getPadding();
    final fontSize = _getFontSize();

    return Container(
      width: isFullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(50),
        boxShadow: _isEnabled
            ? [
                BoxShadow(
                  color: shadowColor.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 8),
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(50),
          splashColor: _isEnabled
              ? Colors.white.withOpacity(0.1)
              : Colors.transparent,
          highlightColor: _isEnabled
              ? Colors.white.withOpacity(0.05)
              : Colors.transparent,
          child: Container(
            padding: padding,
            alignment: Alignment.center,
            child: isLoading
                ? SizedBox(
                    height: fontSize * 1.2,
                    width: fontSize * 1.2,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(textColor),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        text,
                        style: TextStyle(
                          color: textColor,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                      if (icon != null) ...[
                        SizedBox(width: size == AppButtonSize.small ? 8 : 12),
                        IconTheme(
                          data: IconThemeData(
                            color: textColor,
                            size: fontSize * 1.2,
                          ),
                          child: icon!,
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // ─── Outlined Button Build ──────────────────────────────────────────────────

  Widget _buildOutlinedButton() {
    final fontSize = _getFontSize();

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: OutlinedButton(
        onPressed: _isEnabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF20272A),
          side: BorderSide(
            color: _isEnabled ? Colors.grey.shade300 : Colors.grey.shade200,
            width: 1.5,
          ),
          padding: _getPadding(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          disabledForegroundColor: const Color(0xFF20272A).withOpacity(0.4),
        ),
        child: isLoading
            ? SizedBox(
                height: fontSize * 1.2,
                width: fontSize * 1.2,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF20272A)),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      color: _isEnabled
                          ? const Color(0xFF20272A)
                          : const Color(0xFF20272A).withOpacity(0.4),
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  if (icon != null) ...[
                    SizedBox(width: size == AppButtonSize.small ? 8 : 12),
                    IconTheme(
                      data: IconThemeData(
                        color: _isEnabled
                            ? const Color(0xFF20272A)
                            : const Color(0xFF20272A).withOpacity(0.4),
                        size: fontSize * 1.2,
                      ),
                      child: icon!,
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  List<Color> _getGradientColors() {
    if (!_isEnabled) {
      return [const Color(0xFFA8D5DC), const Color(0xFF8BC4CC)];
    }

    switch (variant) {
      case AppButtonVariant.primary:
        return const [Color(0xFF11A0B3), Color(0xFF01626D)];
      case AppButtonVariant.secondary:
        return const [Color(0xFF868787), Color(0xFF1F2020)];
      case AppButtonVariant.danger:
        return const [Color(0xFFB85450), Color(0xFF7A3B38)];
      case AppButtonVariant.outlined:
        return const [Colors.transparent, Colors.transparent];
    }
  }

  Color _getTextColor() {
    if (!_isEnabled) {
      return Colors.white.withOpacity(0.7);
    }
    return Colors.white;
  }

  Color _getShadowColor() {
    switch (variant) {
      case AppButtonVariant.primary:
        return const Color(0xFF01626D);
      case AppButtonVariant.secondary:
        return const Color(0xFF1F2020);
      case AppButtonVariant.danger:
        return const Color(0xFF7A3B38);
      case AppButtonVariant.outlined:
        return Colors.transparent;
    }
  }

  EdgeInsets _getPadding() {
    switch (size) {
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(vertical: 18, horizontal: 32);
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(vertical: 14, horizontal: 28);
    }
  }

  double _getFontSize() {
    switch (size) {
      case AppButtonSize.large:
        return 16;
      case AppButtonSize.small:
        return 14;
    }
  }
}

enum AppButtonVariant { primary, secondary, danger, outlined }

enum AppButtonSize { large, small }
