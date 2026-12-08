import 'package:domain/entities/language.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/responsive%20ui/column_layout_settings.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/account/account_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:provider/provider.dart';

class AccountPage extends StatelessWidget implements ColumnLayoutSettings {
  const AccountPage({super.key});

  @override
  ColumnLayoutMode get columnLayoutMode => ColumnLayoutMode.singleChild;

  @override
  bool get isSecondaryColumnActive => false;

  Widget _title(BuildContext context, String text) =>
      Text(text.toUpperCase(),
          style: context.title().copyWith(color: AppColors.almostBlack));

  @override
  Widget buildPrimaryColumn(BuildContext context) {
    final vm = context.watch<AccountViewModel>();
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    final canRemove = vm.learning.length > 1;
    final addable = vm.availableToAdd;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // native language (= interface language)
          _title(context, AppText.nativeLanguage),
          SizedBox(height: home.spacer),
          Wrap(
            spacing: home.spacer,
            runSpacing: home.spacer,
            children: [
              for (final l in Language.nativeOptions)
                PillButton(
                  label: l.nativeName,
                  color: AppColors.yellow,
                  selected: vm.nativeLanguage == l,
                  onTap: () => vm.setNative(l),
                ),
            ],
          ),
          SizedBox(height: home.spacer * 3),

          // languages to learn + CEFR level
          _title(context, AppText.learningLanguages),
          SizedBox(height: home.spacer),
          for (final l in vm.learning)
            Container(
              margin: EdgeInsets.only(bottom: home.spacer),
              padding: EdgeInsets.symmetric(
                horizontal: home.spacer * 1.5,
                vertical: home.spacer / 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.almostBlack,
                borderRadius: BorderRadius.circular(g.radiusSmall * 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l.language.nativeName,
                        style: context.title(size: BaseSizes.textLarge)),
                  ),
                  Text('${AppText.level}: ',
                      style: context
                          .title(size: BaseSizes.textMedium)
                          .copyWith(fontWeight: FontWeight.w400)),
                  DropdownButton<CefrLevel>(
                    value: l.level,
                    underline: const SizedBox.shrink(),
                    dropdownColor: AppColors.almostBlack,
                    style: context.title().copyWith(color: AppColors.yellow),
                    items: [
                      for (final c in CefrLevel.values)
                        DropdownMenuItem(value: c, child: Text(c.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) vm.setLevel(l.language, v);
                    },
                  ),
                  SizedBox(width: home.spacer),
                  Opacity(
                    opacity: canRemove ? 1 : 0.3,
                    child: GestureDetector(
                      onTap: canRemove
                          ? () => vm.removeLearning(l.language)
                          : null,
                      child: Icon(AppIcons.bin,
                          size: g.iconSize, color: AppColors.red),
                    ),
                  ),
                ],
              ),
            ),

          if (addable.isNotEmpty) ...[
            SizedBox(height: home.spacer),
            _title(context, AppText.addLanguage),
            SizedBox(height: home.spacer),
            Wrap(
              spacing: home.spacer,
              runSpacing: home.spacer,
              children: [
                for (final l in addable)
                  PillButton(
                    icon: Icons.add,
                    label: l.nativeName,
                    color: AppColors.blue,
                    onTap: () => vm.addLearning(l),
                  ),
              ],
            ),
          ],
          SizedBox(height: home.spacer * 3),

          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(
              icon: AppIcons.arrowBlockRight,
              label: AppText.logout,
              color: AppColors.red,
              onTap: vm.logout,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget? buildSecondaryColumn(BuildContext context) => null;

  @override
  Widget build(BuildContext context) {
    return AdaptiveTwoColumnLayout(child: this);
  }
}