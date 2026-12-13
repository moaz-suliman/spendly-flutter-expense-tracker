import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendly/config/routes/app_routes.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/validators.dart';
import 'package:spendly/core/widgets/app_back_button.dart';
import 'package:spendly/core/widgets/app_button.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/app_segmented_toggle.dart';
import 'package:spendly/core/widgets/app_text_field.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/categories/presentation/provider/categories_provider.dart';
import 'package:spendly/feature/transactions/data/model/transaction_draft.dart';
import 'package:spendly/feature/transactions/presentation/provider/transactions_provider.dart';
import 'package:spendly/feature/transactions/presentation/widget/amount_input_card.dart';
import 'package:spendly/feature/transactions/presentation/widget/category_selector.dart';
import 'package:spendly/feature/transactions/presentation/widget/transaction_date_field.dart';

/// Add or edit a transaction. Saves through [TransactionsProvider].
class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key, this.transaction});

  /// When not null the screen works in edit mode.
  final TransactionModel? transaction;

  @override
  State<AddTransactionView> createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  // numeric(14,2) in the database.
  static final Decimal _maxAmount = Decimal.parse('999999999999.99');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;

  late bool _isIncome;
  late DateTime _date;
  String? _selectedCategoryId;
  bool _showCategoryError = false;
  bool _isSaving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final TransactionModel? t = widget.transaction;
    _isIncome = t?.isIncome ?? false;
    _date = t?.date ?? DateTime.now();
    _selectedCategoryId = t?.categoryId;
    _amountController = TextEditingController(
      text: t == null ? '' : t.amount.toStringAsFixed(2),
    );
    _titleController = TextEditingController(text: t?.title ?? '');
    _notesController = TextEditingController(text: t?.description ?? '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CategoriesProvider>().load();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Accepts "5.", ".5" and "5.25".
  Decimal? _parseAmount(String? text) {
    String value = (text ?? '').trim();
    if (value.endsWith('.')) value = value.substring(0, value.length - 1);
    if (value.startsWith('.')) value = '0$value';
    return Decimal.tryParse(value);
  }

  String? _validateAmount(String? value) {
    final Decimal? amount = _parseAmount(value);
    if (amount == null) return 'Enter an amount';
    if (amount.compareTo(Decimal.zero) <= 0) {
      return 'Amount must be greater than zero';
    }
    if (amount.compareTo(_maxAmount) > 0) return 'Amount is too large';
    return null;
  }

  String? _validateTitle(String? value) {
    final String? required =
        Validators.requiredField(value, fieldName: 'Description');
    if (required != null) return required;
    if (value!.trim().length > 100) return 'Use 100 characters or fewer';
    return null;
  }

  void _onTypeChanged(int index) {
    final bool income = index == 1;
    if (income == _isIncome) return;
    setState(() {
      _isIncome = income;
      // Categories differ per type, so the old choice is no longer valid.
      _selectedCategoryId = null;
      _showCategoryError = false;
    });
  }

  Future<void> _onSave() async {
    if (_isSaving) return;
    final bool formValid = _formKey.currentState!.validate();
    final bool hasCategory = _selectedCategoryId != null;
    setState(() => _showCategoryError = !hasCategory);
    if (!formValid || !hasCategory) return;

    final Decimal? amount = _parseAmount(_amountController.text);
    if (amount == null) return;

    final String notes = _notesController.text.trim();
    final TransactionDraft draft = TransactionDraft(
      categoryId: _selectedCategoryId!,
      title: _titleController.text.trim(),
      amount: amount,
      isIncome: _isIncome,
      date: _date,
      description: notes.isEmpty ? null : notes,
    );

    final TransactionsProvider provider = context.read<TransactionsProvider>();
    setState(() => _isSaving = true);
    final String? error = _isEditing
        ? await provider.update(widget.transaction!.id, draft)
        : await provider.add(draft);
    if (!mounted) return;

    if (error != null) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final CategoriesProvider categories = context.watch<CategoriesProvider>();

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                AppSegmentedToggle(
                  segments: const [
                    AppSegment(
                      label: 'Expense',
                      icon: Icons.arrow_upward_rounded,
                      activeColor: AppColor.error,
                    ),
                    AppSegment(
                      label: 'Income',
                      icon: Icons.arrow_downward_rounded,
                      activeColor: AppColor.primary,
                    ),
                  ],
                  selectedIndex: _isIncome ? 1 : 0,
                  onChanged: _onTypeChanged,
                ),
                const SizedBox(height: 16),
                AmountInputCard(
                  controller: _amountController,
                  isIncome: _isIncome,
                  validator: _validateAmount,
                ),
                const SizedBox(height: 16),
                _buildDetailsCard(categories),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const AppBackButton(),
        const SizedBox(width: 12),
        Text(
          _isEditing ? 'Edit Transaction' : 'Add Transaction',
          style:
              AppTextStyle.headlineMd.copyWith(color: AppColor.inverseSurface),
        ),
      ],
    );
  }

  Widget _buildCategoryPicker(CategoriesProvider categories) {
    if (!categories.hasLoaded) {
      if (categories.errorMessage != null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              categories.errorMessage!,
              style: AppTextStyle.bodySm.copyWith(color: AppColor.error),
            ),
            TextButton(
              onPressed: () => categories.load(force: true),
              child: const Text('Try again'),
            ),
          ],
        );
      }
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return CategorySelector(
      categories: _isIncome ? categories.income : categories.expense,
      selectedId: _selectedCategoryId,
      errorText: _showCategoryError ? 'Select a category' : null,
      onSelected: (CategoryModel category) => setState(() {
        _selectedCategoryId = category.id;
        _showCategoryError = false;
      }),
    );
  }

  Widget _buildDetailsCard(CategoriesProvider categories) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Category',
                style: AppTextStyle.labelMd
                    .copyWith(color: AppColor.inverseSurface),
              ),
              InkWell(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.categories),
                child: Text(
                  'Manage',
                  style:
                      AppTextStyle.labelMd.copyWith(color: AppColor.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildCategoryPicker(categories),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Description',
            hint: 'e.g. Grocery Shopping',
            controller: _titleController,
            textInputAction: TextInputAction.next,
            validator: _validateTitle,
          ),
          const SizedBox(height: 16),
          TransactionDateField(
            date: _date,
            onChanged: (DateTime value) => setState(() => _date = value),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Notes (optional)',
            hint: 'Weekly produce and pantry restock',
            controller: _notesController,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Save Transaction',
            isLoading: _isSaving,
            onPressed: _onSave,
          ),
        ],
      ),
    );
  }
}