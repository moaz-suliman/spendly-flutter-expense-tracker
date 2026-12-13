import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/money_parser.dart';
import 'package:spendly/core/widgets/app_button.dart';
import 'package:spendly/core/widgets/app_text_field.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/feature/budgets/data/models/budget_model.dart';
import 'package:spendly/core/utils/currency_formatter.dart';

/// What the sheet returns: either a saved budget or a delete request.
class BudgetFormResult {
  const BudgetFormResult.save({required this.categoryId, required this.limit})
    : delete = false;

  const BudgetFormResult.delete({required this.categoryId})
    : limit = null,
      delete = true;

  final String categoryId;
  final Decimal? limit;
  final bool delete;
}

/// Opens the add/edit sheet. Returns null if dismissed.
/// Pass [budget] to edit; [availableCategories] are the expense categories
/// that still have no budget this month (used when adding).
Future<BudgetFormResult?> showBudgetFormSheet(
  BuildContext context, {
  required String title,
  List<CategoryModel> availableCategories = const [],
  BudgetModel? budget,
}) {
  return showModalBottomSheet<BudgetFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return _BudgetFormSheet(
        title: title,
        availableCategories: availableCategories,
        budget: budget,
      );
    },
  );
}

class _BudgetFormSheet extends StatefulWidget {
  const _BudgetFormSheet({
    required this.title,
    required this.availableCategories,
    this.budget,
  });

  final String title;
  final List<CategoryModel> availableCategories;
  final BudgetModel? budget;

  @override
  State<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends State<_BudgetFormSheet> {
  // numeric(14,2) in the database.
  static final Decimal _maxLimit = Decimal.parse('999999999999.99');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _limitController;
  String? _selectedCategoryId;

  bool get _isEditing => widget.budget != null;

  @override
  void initState() {
    super.initState();
    final BudgetModel? budget = widget.budget;
    _selectedCategoryId =
        budget?.categoryId ??
        (widget.availableCategories.isEmpty
            ? null
            : widget.availableCategories.first.id);
    _limitController = TextEditingController(
      text: budget == null ? '' : budget.limit.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  String? _validateLimit(String? value) {
    final Decimal? limit = parseMoney(value);
    if (limit == null) return 'Enter a valid amount (up to 2 decimals)';
    if (limit.compareTo(Decimal.zero) <= 0) {
      return 'Limit must be greater than zero';
    }
    if (limit.compareTo(_maxLimit) > 0) return 'Limit is too large';
    return null;
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    final String? categoryId = _selectedCategoryId;
    final Decimal? limit = parseMoney(_limitController.text);
    if (categoryId == null || limit == null) return;
    Navigator.pop(
      context,
      BudgetFormResult.save(categoryId: categoryId, limit: limit),
    );
  }

  void _onDelete() {
    Navigator.pop(
      context,
      BudgetFormResult.delete(categoryId: widget.budget!.categoryId),
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
  }

  Widget _buildCategoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: AppTextStyle.labelMd.copyWith(color: AppColor.inverseSurface),
        ),
        const SizedBox(height: 6),
        if (_isEditing)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: AppColor.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColor.outlineVariant),
            ),
            child: Text(
              widget.budget!.categoryName,
              style: AppTextStyle.bodyMd.copyWith(color: AppColor.outline),
            ),
          )
        else
          DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: _selectedCategoryId,
            isExpanded: true,
            style: AppTextStyle.bodyMd.copyWith(color: AppColor.inverseSurface),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColor.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              enabledBorder: _border(AppColor.outlineVariant),
              focusedBorder: _border(AppColor.primary),
            ),
            items: [
              for (final CategoryModel category in widget.availableCategories)
                DropdownMenuItem<String>(
                  value: category.id,
                  child: Text(category.name),
                ),
            ],
            onChanged: (String? value) =>
                setState(() => _selectedCategoryId = value),
            validator: (String? value) =>
                value == null ? 'Select a category' : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        // Keeps the sheet above the keyboard.
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: AppTextStyle.headlineMd.copyWith(
                  color: AppColor.inverseSurface,
                ),
              ),
              const SizedBox(height: 16),
              _buildCategoryField(),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Monthly limit (${CurrencyFormatter.code})',
                hint: '0.00',
                prefixIcon: Icons.attach_money_rounded,
                controller: _limitController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _onSave(),
                validator: _validateLimit,
              ),
              const SizedBox(height: 20),
              AppButton(label: 'Save Budget', onPressed: _onSave),
              if (_isEditing) ...[
                const SizedBox(height: 12),
                AppButton(
                  label: 'Delete Budget',
                  variant: AppButtonVariant.destructiveOutlined,
                  icon: Icons.delete_outline_rounded,
                  onPressed: _onDelete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
