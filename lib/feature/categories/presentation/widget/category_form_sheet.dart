
import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/validators.dart';
import 'package:spendly/core/widgets/app_button.dart';
import 'package:spendly/core/widgets/app_text_field.dart';

/// Opens the add/edit sheet. Returns the entered name, or null if dismissed.
Future<String?> showCategoryFormSheet(
  BuildContext context, {
  required String title,
  required List<String> existingNames,
  String? initialName,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return _CategoryFormSheet(
        title: title,
        initialName: initialName,
        existingNames: existingNames,
      );
    },
  );
}

class _CategoryFormSheet extends StatefulWidget {
  const _CategoryFormSheet({
    required this.title,
    required this.existingNames,
    this.initialName,
  });

  final String title;
  final String? initialName;

  /// Names already used in the same type (the edited one is excluded).
  final List<String> existingNames;

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final String? required =
        Validators.requiredField(value, fieldName: 'Name');
    if (required != null) return required;
    final String name = value!.trim().toLowerCase();
    if (widget.existingNames.any((String n) => n.toLowerCase() == name)) {
      return 'This category already exists';
    }
    return null;
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
              style: AppTextStyle.headlineMd
                  .copyWith(color: AppColor.inverseSurface),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Name',
              hint: 'e.g. Groceries',
              controller: _controller,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _onSave(),
              validator: _validate,
            ),
            const SizedBox(height: 20),
            AppButton(label: 'Save', onPressed: _onSave),
          ],
        ),
      ),
    );
  }
}
