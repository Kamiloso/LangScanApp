import 'package:domain/entities/flashcard.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/flashcards/flashcards_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:presentation/views/pages/flashcards/flashcard_dialogs.dart';
import 'package:provider/provider.dart';

Color masteryColor(Mastery m) => switch (m) {
      Mastery.fluent => AppColors.lightGreen,
      Mastery.review => AppColors.yellow,
      Mastery.challenging => AppColors.red,
    };

String masteryLabel(Mastery m) => switch (m) {
      Mastery.fluent => AppText.fluent,
      Mastery.review => AppText.review,
      Mastery.challenging => AppText.challenging,
    };

/// Shows: hint (no set) -> list of cards (set) -> single flashcard (card).
class FlashcardsDetailPane extends StatelessWidget {
  const FlashcardsDetailPane({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FlashcardsViewModel>();
    final set = vm.selectedSet;

    if (set == null) {
      return Panel(
        color: AppColors.almostBlack,
        child: Text(AppText.selectSet,
            textAlign: TextAlign.center, style: context.title()),
      );
    }
    final card = vm.selectedCard;
    if (card != null) return _FlashcardDetail(card: card);
    return _CardList(set: set);
  }
}

class _CardList extends StatelessWidget {
  final FlashcardSet set;
  const _CardList({required this.set});

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final vm = context.read<FlashcardsViewModel>();

    return Panel(
      color: AppColors.almostBlack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(set.name, style: context.title(size: BaseSizes.textTitle)),
          SizedBox(height: home.spacer),
          if (set.cards.isEmpty)
            Text(AppText.noCards, style: context.title()),
          for (final c in set.cards)
            GestureDetector(
              onTap: () => vm.selectCard(c.id),
              child: Container(
                margin: EdgeInsets.only(bottom: home.spacer),
                padding: EdgeInsets.all(home.spacer * 1.5),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(
                      GlobalMetrics(context).radiusSmall * 2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                          color: masteryColor(c.mastery),
                          shape: BoxShape.circle),
                    ),
                    SizedBox(width: home.spacer),
                    Expanded(child: Text(c.word, style: context.title())),
                    Text(
                      c.translation,
                      style: context
                          .title(size: BaseSizes.textMedium)
                          .copyWith(fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FlashcardDetail extends StatelessWidget {
  final Flashcard card;
  const _FlashcardDetail({required this.card});

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    final vm = context.read<FlashcardsViewModel>();

    return Panel(
      color: AppColors.almostBlack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(
              icon: AppIcons.arrowUUpLeft,
              label: AppText.back,
              color: AppColors.lightGreen,
              onTap: () => vm.selectCard(null),
            ),
          ),
          SizedBox(height: home.spacer * 1.5),
          Container(
            padding: EdgeInsets.symmetric(vertical: home.spacer * 2),
            decoration: BoxDecoration(
              color: AppColors.pink,
              borderRadius: BorderRadius.circular(g.radiusSmall * 2),
            ),
            child: Text(
              card.word.toUpperCase(),
              textAlign: TextAlign.center,
              style: context
                  .title(size: BaseSizes.textTitle * 1.3)
                  .copyWith(color: AppColors.almostBlack),
            ),
          ),
          SizedBox(height: home.spacer * 1.5),
          _MasterySelector(current: card.mastery, onChanged: vm.setMastery),
          SizedBox(height: home.spacer * 1.5),
          _Field(label: AppText.translation, value: card.translation),
          _Field(label: AppText.definition, value: card.definition),
          _Field(label: AppText.example, value: card.example),
          Wrap(
            spacing: home.spacer,
            runSpacing: home.spacer,
            children: [
              PillButton(
                icon: AppIcons.pencil,
                label: AppText.edit,
                color: AppColors.yellow,
                onTap: () => showEditCardDialog(context, card),
              ),
              if (card.isModified)
                PillButton(
                  icon: AppIcons.arrowUUpLeft,
                  label: AppText.restoreOriginal,
                  color: AppColors.blue,
                  onTap: vm.restoreCard,
                ),
              PillButton(
                icon: AppIcons.bin,
                label: AppText.delete,
                color: AppColors.red,
                onTap: vm.deleteCard,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MasterySelector extends StatelessWidget {
  final Mastery current;
  final ValueChanged<Mastery> onChanged;
  const _MasterySelector({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(g.radiusNormal),
      child: Row(
        children: [
          for (final m in Mastery.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(m),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: masteryColor(m)
                      .withValues(alpha: m == current ? 1 : 0.3),
                  alignment: Alignment.center,
                  child: Text(
                    masteryLabel(m).toUpperCase(),
                    style: context
                        .title(size: BaseSizes.textSmall)
                        .copyWith(color: AppColors.almostBlack),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;
  const _Field({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    return Padding(
      padding: EdgeInsets.only(bottom: home.spacer * 1.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: context.title()),
          SizedBox(height: home.spacer / 2),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(home.spacer * 1.5),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(g.radiusSmall * 2),
            ),
            child: Text(
              value,
              style: context
                  .title(size: BaseSizes.textMedium)
                  .copyWith(color: AppColors.almostBlack),
            ),
          ),
        ],
      ),
    );
  }
}