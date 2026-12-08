import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';

import 'package:e_commerce_2/modules/auth/signin/controllers/signin_controller.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/widgets/custom_button.dart';
import 'package:e_commerce_2/utils/app_logo.dart';
import 'package:e_commerce_2/routes/app_routes.dart';

class SigninScreen extends GetView<SigninController> {
  const SigninScreen({super.key});

  Color? get borderColor => null;

  Color? get focusColor => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppLogo(),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Welcome back',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w700
                ),
              ),
              SizedBox(height: 10),
              const Text(
                'Log in to continue shopping',
                  style: TextStyle(
                    fontFamily: 'Poppins-Regular',
                    fontWeight: FontWeight(600),
                    color: AppColors.lightCard,
                  )
              ),
              const SizedBox(height: 10),
              Form(
                key: controller.formKey,
                child: Container(
                  width: double.infinity,
                  child: Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Username',
                          style: TextStyle(
                          fontFamily: 'Poppins-Regular',
                          fontWeight: FontWeight(600),
                          color: AppColors.primary,
                        )),
                        SizedBox(height: 5),
                        _buildTextField(
                          textController: controller.usernameController,
                          hintText: 'Enter your username',
                          prefixIcon: CupertinoIcons.person,
                          textCapitalization: TextCapitalization.words,
                        ),
                        SizedBox(height: 10),
                        Text('Password',
                          style: TextStyle(
                            fontFamily: 'Poppins-Regular',
                            fontWeight: FontWeight(600),
                            color: AppColors.primary,
                          )),
                        const SizedBox(height:5),
                        _buildTextField(
                          textController: controller.passwordController,
                          hintText: 'Enter your password',
                          prefixIcon: CupertinoIcons.lock_fill,
                          obscureText: true,
                          suffixIcon: const Icon(Icons.visibility_outlined),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Get.toNamed(Routes.forgotPassword),
                              // Navigate to forgot password route
                            child: const Text('Forgot password?',
                            style: TextStyle(
                              color: AppColors.textButton,
                              fontWeight: FontWeight(700)
                            )),
                          ),
                        ),
                        const SizedBox(height:10),
                        Obx(
                            () => CustomButton(
                              buttonText: 'Log in',
                              isLoading: controller.isLoading.value,
                              onTap: handleLogin,
                            )
                        ),
                        const SizedBox(height: 15),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.textBackground.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                           mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Demo Account: emilys / emilyspass (tap to fill)',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 200),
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
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController textController,
    required String hintText,
    required IconData prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
      return TextFormField(
        controller: textController,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(prefixIcon,
          size: 17),
          suffixIcon: suffixIcon,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: borderColor ?? AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: focusColor ?? AppColors.inkDark, width: 1.5),
          ),
        ),
      );

  }

  void handleLogin() {
    if (controller.formKey.currentState?.validate() ?? false) {
      controller.login();
    }
  }
}

