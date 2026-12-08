import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:souqna_anaqa/utils/responsive.dart';

import 'package:souqna_anaqa/getx_controller/app_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/user_api_controller.dart';
import 'package:souqna_anaqa/screen/auth/create_new_account_screen.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/widget/net_image.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await UserApiController().login(
      email: _email.text,
      password: _password.text,
    );
    if (ok) Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final store = Get.find<AppGetxController>().store.value;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: centeredPadding(
              MediaQuery.sizeOf(context).width,
              maxWidth: Responsive.formMaxWidth,
              horizontal: 24,
              bottom: 24,
            ),
            children: [
              Center(
                child: Container(
                  width: 84.r,
                  height: 84.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.line),
                  ),
                  child: ClipOval(child: NetImage(store?.logo)),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'welcome_back'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                'sign_in_to'.trParams({'store': store?.name ?? 'minimal'}),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 36),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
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
                controller: _password,
                obscureText: _hide,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'password'.tr,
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
                validator: (v) =>
                (v ?? '').isEmpty ? 'enter_password'.tr : null,
              ),
              const SizedBox(height: 26),
              FilledButton(
                onPressed: _submit,
                child: Text('sign_in'.tr),
              ),
              const SizedBox(height: 18),
              // Wrap: the link drops to a new line on narrow screens or large fonts.
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'no_account'.tr,
                    style: TextStyle(color: AppColors.muted),
                  ),
                  TextButton(
                    onPressed: () async {
                      final ok = await Get.to(
                            () => const CreateNewAccountScreen(),
                      );
                      if (ok == true) Get.back(result: true);
                    },
                    child: Text(
                      'create_one'.tr,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}