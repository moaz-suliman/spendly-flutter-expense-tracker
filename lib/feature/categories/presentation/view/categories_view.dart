import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/widgets/app_back_button.dart';
import 'package:spendly/core/widgets/app_card.dart';
import 'package:spendly/core/widgets/app_segmented_toggle.dart';
import 'package:spendly/core/widgets/confirm_dialog.dart';
import 'package:spendly/core/widgets/empty_state.dart';
import 'package:spendly/core/widgets/error_state.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/feature/categories/presentation/provider/categories_provider.dart';
import 'package:spendly/feature/categories/presentation/widget/category_form_sheet.dart';
import 'package:spendly/feature/categories/presentation/widget/category_list_tile.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  int _tab = 0;

  bool get _isIncomeTab => _tab == 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CategoriesProvider>().load();
    });
  }

  List<CategoryModel> _current(CategoriesProvider provider) =>
      _isIncomeTab ? provider.income : provider.expense;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _onAdd() async {
    final CategoriesProvider provider = context.read<CategoriesProvider>();
    final bool income = _isIncomeTab;
    final String? name = await showCategoryFormSheet(
      context,
      title: 'Add Category',
      existingNames: _current(provider).map((CategoryModel c) => c.name).toList(),
    );
    if (name == null || !mounted) return;
    final String? error = await provider.add(name, isIncome: income);
    if (error != null && mounted) _showMessage(error);
  }

  Future<void> _onEdit(CategoryModel category) async {
    final CategoriesProvider provider = context.read<CategoriesProvider>();
    final String? name = await showCategoryFormSheet(
      context,
      title: 'Edit Category',
      initialName: category.name,
      existingNames: _current(provider)
          .map((CategoryModel c) => c.name)
          .where((String n) => n != category.name)
          .toList(),
    );
    if (name == null || name == category.name || !mounted) return;
    final String? error = await provider.rename(category, name);
    if (error != null && mounted) _showMessage(error);
  }

  Future<void> _onDelete(CategoryModel category) async {
    final CategoriesProvider provider = context.read<CategoriesProvider>();
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete category?',
      message: '"${category.name}" will be removed.',
    );
    if (!confirmed || !mounted) return;
    final String? error = await provider.delete(category);
    if (error != null && mounted) _showMessage(error);
  }

  @override
  Widget build(BuildContext context) {
    final CategoriesProvider provider = context.watch<CategoriesProvider>();

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(enabled: provider.hasLoaded),
              const SizedBox(height: 16),
              AppSegmentedToggle(
                segments: [
                  AppSegment(label: 'Expenses (${provider.expense.length})'),
                  AppSegment(label: 'Income (${provider.income.length})'),
                ],
                selectedIndex: _tab,
                onChanged: (int index) => setState(() => _tab = index),
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildBody(provider)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(CategoriesProvider provider) {
    if (!provider.hasLoaded) {
      if (provider.errorMessage != null) {
        return ErrorState(
          message: provider.errorMessage!,
          onRetry: () => provider.load(force: true),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final List<CategoryModel> items = _current(provider);
    if (items.isEmpty) {
      return const EmptyState(
        title: 'No categories',
        message: 'Tap Add to create a category.',
        icon: Icons.category_outlined,
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, color: AppColor.outlineVariant),
                CategoryListTile(
                  category: items[i],
                  onEdit: items[i].isSystem ? null : () => _onEdit(items[i]),
                  onDelete:
                      items[i].isSystem ? null : () => _onDelete(items[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader({required bool enabled}) {
    return Row(
      children: [
        const AppBackButton(),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Categories',
            style: AppTextStyle.headlineMd
                .copyWith(color: AppColor.inverseSurface),
          ),
        ),
        FilledButton.icon(
          onPressed: enabled ? _onAdd : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColor.primary,
            foregroundColor: Colors.white,
            textStyle: AppTextStyle.labelMd,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add'),
        ),
      ],
    );
  }
}