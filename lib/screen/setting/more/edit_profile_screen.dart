import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:souqna_anaqa/utils/responsive.dart';

import 'package:souqna_anaqa/getx_controller/user_profile_getx_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: Get.find<UserProfileGetxController>().userProfile.value?.name,
  );
  late final _phone = TextEditingController(
    text: Get.find<UserProfileGetxController>().userProfile.value?.phone,
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await Get.find<UserProfileGetxController>().updateProfile(
      name: _name.text,
      phone: _phone.text,
    );
    if (ok) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('edit_profile'.tr)),
      body: Form(
        key: _form,
        child: ListView(
          padding: centeredPadding(
            MediaQuery.sizeOf(context).width,
            maxWidth: Responsive.formMaxWidth,
            horizontal: 24,
            top: 24,
            bottom: 24,
          ),
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'name'.tr,
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
              (v ?? '').trim().length < 2 ? 'enter_your_name'.tr : null,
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
            const SizedBox(height: 26),
            FilledButton(onPressed: _save, child: Text('save'.tr)),
          ],
        ),
      ),
    );
  }
}