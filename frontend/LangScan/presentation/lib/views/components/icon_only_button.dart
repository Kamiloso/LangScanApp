import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';

class IconOnlyButton extends StatelessWidget{
  final IconData icon;
  final VoidCallback onPressed;
  final Color? colorHover;
  final Color? colorPressed;
  final Color colorBackground;
  final Color? colorIcon;
  final double buttonSize;
  final double iconSize;
  final double radius;
  final double paddingRight;

  const IconOnlyButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.buttonSize,
    required this.iconSize,
    required this.radius,
    required this.colorBackground,
    this.colorIcon,
    this.paddingRight = 0.0,
    this.colorHover,
    this.colorPressed,
  });

  @override
  Widget build(BuildContext context) {
    final hover = colorHover ?? AppColors.greenHover;
    final pressed = colorPressed ?? AppColors.green;
    final foreground = colorIcon ?? AppColors.pale;

    return Padding(
    padding: EdgeInsets.only(
      right: paddingRight
    ), 
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: iconSize,
      ),
      
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        minimumSize: WidgetStatePropertyAll(Size(buttonSize, buttonSize)),
        fixedSize: WidgetStatePropertyAll(Size(buttonSize, buttonSize)),
        maximumSize: WidgetStatePropertyAll(Size(buttonSize, buttonSize)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: WidgetStatePropertyAll(colorBackground),
        foregroundColor: WidgetStatePropertyAll(foreground),
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) return pressed;
          if (states.contains(WidgetState.hovered)) return hover;
          return null;
        }),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
    )
    )
    );
  }
}