import 'package:e_commerce_2/modules/auth/signup/signup_controller.dart';
import 'package:e_commerce_2/utils/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../utils/colors.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_label_field.dart';

class SignupScreen extends GetView<SignupController>{
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
      ),
      body: Container(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppLogo(),
              SizedBox(height: 15),
              Text('Create account',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins-bold',
                    fontSize: 22,
                    color: AppColors.primary
                ),
              ),
              Text('Signup to start shopping',
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins-Regular',
                    fontSize: 10,
                    color: AppColors.lightCard
                ),
              ),
              SizedBox(height: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: buildLabeledField(
                          label: 'First Name',
                            hintText: 'First Name',
                          controller: controller.firstNameController
                        )
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: buildLabeledField(
                          label: 'Last name',
                          hintText: 'Last Name',
                          controller: controller.lastNameController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  buildLabeledField(
                    label: 'Username',
                    controller: controller.userNameController,
                  ),
                  const SizedBox(height: 12),
                  buildLabeledField(
                    label: 'Email',
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  buildLabeledField(
                    label: 'Password',
                    controller: controller.passwordController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  buildLabeledField(
                    label: 'Confirm Password',
                    controller: controller.confirmPasswordController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height:18),
                  Obx(
                          () => CustomButton(
                        buttonText: 'Create account',
                        isLoading: controller.isLoading.value,
                        //onTap: handleLogin,
                      )
                  ),
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account?",
                            style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'Poppins-Regular',
                                fontWeight: FontWeight(500),
                                color: AppColors.lightCard
                            ),
                          ),
                          TextButton(
                            onPressed: () => Get.toNamed(Routes.signup),
                            child: const Text(
                              'Sign up',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary
                              ),
                            ),
                          ),
                        ],
                      )
                  )
                ],
              )
            ],
          )
        )
      )
    );
  }
}