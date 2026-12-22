import 'package:flutter/material.dart';

enum StyledButtonIconPosition { left, right }

enum StyledButtonRepresentationKind { normal, large }

class StyledButton extends StatelessWidget {
  const StyledButton({
    super.key,
    required this.title,
    this.icon,
    this.iconPosition = StyledButtonIconPosition.left,
    this.onTap,
    this.loading = false,
    this.representation = StyledButtonRepresentationKind.normal,
    this.enableColor,
    this.enableTintColor,
    this.disableColor,
    this.disableTintColor,
    this.borderColor = const Color.fromRGBO(255, 255, 255, 0),
    this.borderWidth = 0,
    this.borderRadius,
    this.enableShadow = false,
    this.loaderColor,
    this.fixedHeight = true,
    this.customFontSize,
    this.fullWidth = true,
    this.verticalPadding = 4.0,
    this.horizontalPadding = 4.0,
  });

  final String title;

  final Image? icon;
  final StyledButtonIconPosition iconPosition;

  final VoidCallback? onTap;

  final Color? enableColor;
  final Color? enableTintColor;
  final Color? disableColor;
  final Color? disableTintColor;

  final Color borderColor;
  final double? borderWidth;
  final double? borderRadius;

  final bool enableShadow;

  final bool loading;
  final Color? loaderColor;

  final StyledButtonRepresentationKind representation;

  final double? customFontSize;

  final bool fixedHeight;
  final bool fullWidth;
  final double verticalPadding;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onTap != null && !loading;
    final Color? backgroundColor = isEnabled ? enableColor : disableColor;
    final Color textColor = isEnabled
        ? (enableTintColor ?? Colors.black)
        : (disableTintColor ?? Colors.grey);

    final double? fontHeight = fixedHeight
        ? (12 * 2 + (customFontSize ?? 24))
        : null;
    final double? elementHeight =
        representation == StyledButtonRepresentationKind.normal
        ? fontHeight
        : (fontHeight == null ? null : fontHeight * 1.5);

    final radius = borderRadius ?? 8.0;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor, width: borderWidth ?? 0),
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: verticalPadding,
        horizontal: horizontalPadding,
      ),
      child: Material(
        color: backgroundColor ?? Colors.transparent,
        clipBehavior: Clip.antiAlias,
        elevation: isEnabled && enableShadow ? 6 : 0,
        shadowColor: backgroundColor?.withAlpha(75),
        shape: shape,
        child: InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox(
            height: elementHeight,
            width: fullWidth ? double.infinity : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: loading
                  ? Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            loaderColor ?? Colors.white,
                          ),
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: fullWidth
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      children: [
                        if (icon != null &&
                            iconPosition == StyledButtonIconPosition.left) ...[
                          icon!,
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: customFontSize ?? 16,
                              fontWeight: FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                        ),
                        if (icon != null &&
                            iconPosition == StyledButtonIconPosition.right) ...[
                          const SizedBox(width: 8),
                          icon!,
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
