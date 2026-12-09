import 'package:domain/entities/home/shop_item.dart';
import 'package:flutter/material.dart';
import 'package:presentation/viewmodels/home/cat_hand_viewmodel.dart';
import 'package:provider/provider.dart';

class ShopItemDraggable extends StatelessWidget {
  final ShopItem item;
  final Widget child;
  final double feedbackSize;

  const ShopItemDraggable({
    super.key,
    required this.item,
    required this.child,
    this.feedbackSize = 72,
  });

  @override
  Widget build(BuildContext context) {
    final hand = context.read<CatHandViewModel>();

    // LongPressDraggable, żeby nie kłócić się ze scrollowaniem strony na dotyku
    return LongPressDraggable<ShopItem>(
      data: item,
      delay: const Duration(milliseconds: 120),
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: feedbackSize,
          height: feedbackSize,
          child: child,
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: child),
      onDragStarted: () => hand.pickUp(item.id),
      onDragUpdate: (d) => hand.move(d.globalPosition),
      onDragEnd: (_) => hand.release(),
      child: child,
    );
  }
}