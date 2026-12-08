import 'package:domain/entities/flashcard.dart';
import 'package:domain/entities/language.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/flashcards/flashcards_viewmodel.dart';
import 'package:provider/provider.dart';

InputDecoration _decoration(BuildContext context, String hint) =>
    InputDecoration(
      hintText: hint,
      hintStyle:
          context.title().copyWith(color: AppColors.pale.withValues(alpha: 0.5)),
      enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.lightGreen)),
    );

Future<void> showCreateSetDialog(BuildContext context) async {
  final vm = context.read<FlashcardsViewModel>();
  final controller = TextEditingController();
  var language = Language.english;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        backgroundColor: AppColors.almostBlack,
        title: Text(AppText.newSet, style: ctx.title()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              style: ctx.title(),
              decoration: _decoration(ctx, AppText.setName),
            ),
            const SizedBox(height: 16),
            DropdownButton<Language>(
              value: language,
              isExpanded: true,
              dropdownColor: AppColors.almostBlack,
              style: ctx.title(),
              items: [
                for (final l in Language.learnable)
                  DropdownMenuItem(value: l, child: Text(l.nativeName)),
              ],
              onChanged: (v) => setState(() => language = v ?? language),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppText.cancel, style: ctx.title()),
          ),
          TextButton(
            onPressed: () {
              vm.createSet(controller.text, language);
              Navigator.pop(ctx);
            },
            child: Text(AppText.save,
                style: ctx.title().copyWith(color: AppColors.yellow)),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
}

Future<void> showEditCardDialog(BuildContext context, Flashcard card) async {
  final vm = context.read<FlashcardsViewModel>();
  final translation = TextEditingController(text: card.translation);
  final definition = TextEditingController(text: card.definition);
  final example = TextEditingController(text: card.example);

  Widget field(BuildContext ctx, TextEditingController c, String label) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          style: ctx.title(),
          maxLines: null,
          decoration: _decoration(ctx, label),
        ),
      );

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.almostBlack,
      title: Text(card.word, style: ctx.title()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            field(ctx, translation, AppText.translation),
            field(ctx, definition, AppText.definition),
            field(ctx, example, AppText.example),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(AppText.cancel, style: ctx.title()),
        ),
        TextButton(
          onPressed: () {
            vm.editCard(
              translation: translation.text.trim(),
              definition: definition.text.trim(),
              example: example.text.trim(),
            );
            Navigator.pop(ctx);
          },
          child: Text(AppText.save,
              style: ctx.title().copyWith(color: AppColors.yellow)),
        ),
      ],
    ),
  );

  translation.dispose();
  definition.dispose();
  example.dispose();
}