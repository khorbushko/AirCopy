import 'package:ac_storage/ac_storage.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_ui_components/ac_ui_components.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:aircopy/features/settings/cubit/settings_cubit.dart';
import 'package:aircopy/features/settings/cubit/settings_state.dart';
import 'package:aircopy/features/settings/view/settings_scaffold.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:aircopy/features/shared/view/ac_text_dialog.dart';
import 'package:aircopy/main/app/ac_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  static const _maxNameLength = 40;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final gray = context.theme.appColors.gray;
    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) =>
          current.saveFolderFailures > previous.saveFolderFailures,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('settings.folder.failed'))),
      ),
      builder: (context, state) => SettingsScaffold(
        title: context.tr('settings.title'),
        children: [
          ACGroupedSurface(
            children: [
              ACGroupedRow(
                title: context.tr('settings.language'),
                subtitle: state.language.nativeName(),
                trailing: Icon(Icons.chevron_right, color: gray),
                onTap: () => AppNavigator.navigateWith<void>(
                  context,
                  to: AppNavRoute.language,
                ),
              ),
              ACGroupedRow(
                title: context.tr('settings.device.name'),
                subtitle: state.deviceName,
                trailing: Icon(Icons.edit_outlined, size: 18, color: gray),
                onTap: () => _rename(context, state.deviceName),
              ),
              ACGroupedRow(
                title: context.tr('settings.folder'),
                subtitle: state.saveFolder,
                trailing: IconButton(
                  tooltip: context.tr('settings.folder.reset'),
                  icon: Icon(Icons.restart_alt, size: 18, color: gray),
                  onPressed: cubit.resetSaveFolder,
                ),
                onTap: cubit.pickSaveFolder,
              ),
            ],
          ),
          ACSectionLabel(context.tr('settings.theme')),
          ACGroupedSurface(
            children: [
              for (final theme in const [
                InterfaceTheme.light,
                InterfaceTheme.dark,
                InterfaceTheme.system,
              ])
                ACGroupedRow(
                  title: context.tr('settings.theme.${theme.name}'),
                  selected: theme == state.theme,
                  onTap: () => cubit.selectTheme(theme),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            context.tr('settings.version', {'version': state.appVersion}),
            textAlign: TextAlign.center,
            style: TextStyle(color: gray, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _rename(BuildContext context, String current) async {
    final cubit = context.read<SettingsCubit>();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => ACTextDialog<String>(
        title: context.tr('settings.device.name'),
        confirmTitle: context.tr('common.save'),
        initialText: current,
        maxLength: _maxNameLength,
        parse: (text) => text,
      ),
    );
    if (name != null) {
      await cubit.rename(name);
    }
  }
}
