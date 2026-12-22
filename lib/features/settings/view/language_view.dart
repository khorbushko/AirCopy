import 'package:ac_ui_components/ac_ui_components.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:aircopy/features/settings/cubit/settings_cubit.dart';
import 'package:aircopy/features/settings/cubit/settings_state.dart';
import 'package:aircopy/features/settings/view/settings_scaffold.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class LanguageView extends StatelessWidget {
  const LanguageView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) => SettingsScaffold(
        title: context.tr('settings.language'),
        children: [
          ACGroupedSurface(
            children: [
              for (final language in AppLanguageCode.values)
                ACGroupedRow(
                  title: '${language.nativeName()} · ${language.shortLabel()}',
                  leading: Text(
                    language.flag(),
                    style: const TextStyle(fontSize: 22),
                  ),
                  selected: language == state.language,
                  onTap: () {
                    context.read<SettingsCubit>().selectLanguage(language);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
