import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:flutter/material.dart';
import 'package:ui_components/ui_components.dart';

final class ACAppStyledButton extends StyledButton {
  ACAppStyledButton.styled({
    super.key,
    required ACAppButtonStyle style,
    required BuildContext context,
    required super.title,
    super.fixedHeight,
    super.fullWidth,
    super.verticalPadding,
    super.horizontalPadding,
    super.customFontSize,
    super.onTap,
    super.loading,
    bool? enableShadow,
  }) : super(
         enableColor: style.enableColor(context),
         enableTintColor: style.enableTintColor(context),
         disableColor: style.disableColor(context),
         disableTintColor: style.disableTintColor(context),
         borderColor: style.borderColor(context),
         borderWidth: style.borderWidth(context),
         borderRadius: style.cornerRadius(context),
         loaderColor: style.loadinColor(context),
         enableShadow: enableShadow ?? style.enableShadow(context),
       );
}
