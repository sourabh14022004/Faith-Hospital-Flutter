import 'package:material_ui/material_ui.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';

/// Form-styled selector that opens its options in a modal bottom sheet
/// instead of a pop-out overlay menu.
class BottomSheetDropdown<T> extends StatelessWidget {
  final T? value;
  final List<T> items;
  final String hint;
  final String? sheetTitle;
  final InputDecoration? decoration;
  final String Function(T)? labelBuilder;
  final ValueChanged<T?> onChanged;

  const BottomSheetDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint = 'Select',
    this.sheetTitle,
    this.decoration,
    this.labelBuilder,
  });

  String _labelOf(T item) =>
      labelBuilder != null ? labelBuilder!(item) : item.toString();

  Future<void> _openSheet(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final title = sheetTitle ?? decoration?.labelText ?? hint;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final maxHeight = MediaQuery.of(ctx).size.height * 0.6;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 10, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontLatoBold,
                          fontSize: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.darkText),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: Color(0xFFF1F3F5)),
                    itemBuilder: (_, idx) {
                      final item = items[idx];
                      final selected = item == value;
                      return InkWell(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          onChanged(item);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _labelOf(item),
                                  style: TextStyle(
                                    fontFamily: selected
                                        ? AppTheme.fontLatoBold
                                        : AppTheme.fontLatoRegular,
                                    fontSize: 15.5,
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.darkText,
                                  ),
                                ),
                              ),
                              if (selected)
                                const Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDecoration = (decoration ?? const InputDecoration()).copyWith(
      suffixIcon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.primary,
      ),
    );
    final hasValue = value != null && items.contains(value);

    return InkWell(
      onTap: items.isEmpty ? null : () => _openSheet(context),
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: effectiveDecoration,
        isEmpty: !hasValue,
        child: Text(
          hasValue ? _labelOf(value as T) : hint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppTheme.fontLatoRegular,
            fontSize: 15.5,
            color: hasValue ? AppColors.darkText : AppColors.hintGrey,
          ),
        ),
      ),
    );
  }
}
