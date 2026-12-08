import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';

class SearchField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const SearchField({super.key, required this.hint, required this.onChanged});

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      style: context.title(),
      cursorColor: AppColors.pale,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.almostBlack,
        hintText: widget.hint,
        hintStyle: context.title().copyWith(
            color: AppColors.pale.withValues(alpha: 0.5)),
        prefixIcon: Icon(Icons.search, color: AppColors.pale, size: g.iconSize),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(g.radiusNormal),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}