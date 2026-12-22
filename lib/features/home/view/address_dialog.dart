import 'package:aircopy/features/discovery/cubit/device_address.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:aircopy/features/shared/view/ac_text_dialog.dart';
import 'package:flutter/material.dart';

Future<DeviceAddress?> showAddressDialog(BuildContext context) {
  return showDialog<DeviceAddress>(
    context: context,
    builder: (context) => ACTextDialog<DeviceAddress>(
      title: context.tr('address.title'),
      hint: context.tr('address.hint'),
      errorText: context.tr('address.invalid'),
      confirmTitle: context.tr('address.connect'),
      parse: DeviceAddress.parse,
    ),
  );
}
