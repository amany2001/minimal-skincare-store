import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:souqna_anaqa/utils/responsive.dart';

import 'package:souqna_anaqa/getx_controller/user_api_controller.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/getx_controller/app_getx_controller.dart';

class CreateNewAccountScreen extends StatefulWidget {
  const CreateNewAccountScreen({super.key});

  @override
  State<CreateNewAccountScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<CreateNewAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await UserApiController().register(
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
      password: _password.text,
    );
    if (ok) Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('create_account'.tr)),
      body: Form(
        key: _form,
        child: ListView(
          padding: centeredPadding(
            MediaQuery.sizeOf(context).width,
            maxWidth: Responsive.formMaxWidth,
            horizontal: 24,
            top: 8,
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Text(
              'join_store'.trParams({
                'store':
                    Get.find<AppGetxController>().store.value?.name ?? 'minimal',
              }),
              style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'register_subtitle'.tr,
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 26),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'full_name'.tr,
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
              (v ?? '').trim().length < 2 ? 'enter_your_name'.tr : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'email'.tr,
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
              validator: (v) => (v ?? '').contains('@')
                  ? null
                  : 'enter_valid_email'.tr,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'phone_number'.tr,
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) =>
              (v ?? '').trim().length < 7 ? 'enter_valid_phone'.tr : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: _hide,
              decoration: InputDecoration(
                labelText: 'password'.tr,
                helperText: 'password_helper'.tr,
                helperMaxLines: 2,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _hide
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
              validator: (v) {
                final p = v ?? '';
                if (p.length < 8) return 'password_too_short'.tr;
                if (!RegExp(r'[A-Za-z]').hasMatch(p) ||
                    !RegExp(r'\d').hasMatch(p)) {
                  return 'password_letters_numbers'.tr;
                }
                return null;
              },
            ),
            const SizedBox(height: 28),
            FilledButton(onPressed: _submit, child: Text('create_account'.tr)),
          ],
        ),
      ),
    );
  }
}