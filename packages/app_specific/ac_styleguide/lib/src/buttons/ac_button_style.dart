import 'package:ac_styleguide/src/color/app_theme.dart';
import 'package:ac_styleguide/src/color/colors.dart';
import 'package:flutter/material.dart';

enum ACAppButtonStyle { primary, secondary, outline, ghost, destructive }

extension AppButtonStyleTheme on ACAppButtonStyle {
  Color enableColor(BuildContext context) {
    final colors = Theme.of(context).appColors;
    switch (this) {
      case ACAppButtonStyle.primary:
        return colors.primary;
      case ACAppButtonStyle.secondary:
        return colors.secondary;
      case ACAppButtonStyle.outline:
        return colors.outline;
      case ACAppButtonStyle.ghost:
        return colors.ghost;
      case ACAppButtonStyle.destructive:
        return colors.destructive;
    }
  }

  Color enableTintColor(BuildContext context) {
    final colors = Theme.of(context).appColors;
    switch (this) {
      case ACAppButtonStyle.primary:
        return colors.primaryTint;
      case ACAppButtonStyle.secondary:
        return colors.secondaryTint;
      case ACAppButtonStyle.outline:
        return colors.outlineTint;
      case ACAppButtonStyle.ghost:
        return colors.ghostTint;
      case ACAppButtonStyle.destructive:
        return colors.destructiveTint;
    }
  }

  Color disableColor(BuildContext context) {
    final colors = Theme.of(context).appColors;
    switch (this) {
      case ACAppButtonStyle.primary:
        return colors.primaryDisabled;
      case ACAppButtonStyle.secondary:
        return colors.secondaryDisabled;
      case ACAppButtonStyle.outline:
        return colors.outlineDisabled;
      case ACAppButtonStyle.ghost:
        return colors.ghostDisabled;
      case ACAppButtonStyle.destructive:
        return colors.destructiveDisabled;
    }
  }

  Color disableTintColor(BuildContext context) {
    final colors = Theme.of(context).appColors;
    switch (this) {
      case ACAppButtonStyle.primary:
        return colors.primaryDisabledTint;
      case ACAppButtonStyle.secondary:
        return colors.secondaryDisabledTint;
      case ACAppButtonStyle.outline:
        return colors.outlineDisabledTint;
      case ACAppButtonStyle.ghost:
        return colors.ghostDisabledTint;
      case ACAppButtonStyle.destructive:
        return colors.destructiveDisabledTint;
    }
  }

  Color borderColor(BuildContext context) {
    final colors = Theme.of(context).appColors;

    switch (this) {
      case ACAppButtonStyle.primary:
        return colors.primary;
      case ACAppButtonStyle.secondary:
        return colors.secondary;
      case ACAppButtonStyle.outline:
        return colors.lightGray;
      case ACAppButtonStyle.ghost:
        return ColorPallete.transparent;
      case ACAppButtonStyle.destructive:
        return ColorPallete.transparent;
    }
  }

  Color loadinColor(BuildContext context) {
    final colors = Theme.of(context).appColors;
    switch (this) {
      case ACAppButtonStyle.primary:
        return colors.primaryTint;
      case ACAppButtonStyle.secondary:
        return colors.secondaryTint;
      case ACAppButtonStyle.outline:
        return colors.outlineTint;
      case ACAppButtonStyle.ghost:
        return colors.ghostTint;
      case ACAppButtonStyle.destructive:
        return colors.destructiveTint;
    }
  }

  double borderWidth(BuildContext context) {
    switch (this) {
      case ACAppButtonStyle.outline:
        return 1.0;
      default:
        return 0.0;
    }
  }

  double cornerRadius(BuildContext context) => 10;

  bool enableShadow(BuildContext context) => false;
}
