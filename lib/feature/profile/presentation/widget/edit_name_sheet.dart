import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';
import 'package:spendly/core/utils/validators.dart';
import 'package:spendly/core/widgets/app_button.dart';
import 'package:spendly/core/widgets/app_text_field.dart';

/// Returns the new full name, or null if dismissed.
Future<String?> showEditNameSheet(
  BuildContext context, {
  required String currentName,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) =>
        _EditNameSheet(currentName: currentName),
  );
}

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet({required this.currentName});

  final String currentName;

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.currentName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
              'Edit Profile',
              style: AppTextStyle.headlineMd
                  .copyWith(color: AppColor.inverseSurface),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Full name',
              hint: 'Alex Morgan',
              prefixIcon: Icons.person_outline_rounded,
              controller: _controller,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _onSave(),
              validator: (String? value) =>
                  Validators.requiredField(value, fieldName: 'Full name'),
            ),
            const SizedBox(height: 20),
            AppButton(label: 'Save', onPressed: _onSave),
          ],
        ),
      ),
    );
  }
}