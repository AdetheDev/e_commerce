import 'package:e_commerce_2/utils/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/utils/forgot_password_logo.dart';
import 'package:e_commerce_2/modules/screens/forgot_password/forgot_password_controller.dart';

import '../../../widgets/custom_button.dart';

class ForgotPasswordScreen extends GetView<ForgotPasswordController>{
  const ForgotPasswordScreen({super.key});
  Color? get borderColor => null;

  Color? get focusColor => null;

  @override
  Widget build(BuildContext context){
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
               const ForgotPasswordLogo(),
               SizedBox(height: 20),
               Text('Forgot password?',
               style: TextStyle(
                 fontWeight: FontWeight.bold,
                 fontFamily: 'Poppins-bold',
                 fontSize: 25,
                 color: AppColors.primary
               ),
               ),
               SizedBox(height: 10),
               Text("Enter the email linked to your account and we'll\nsend you a reset link",
                 style: TextStyle(
                     fontWeight: FontWeight.w500,
                     fontFamily: 'Poppins-Regular',
                     fontSize: 15,
                     color: AppColors.lightCard
                 ),
               ),
               SizedBox(height: 30),
               Form(
                 key:  controller.formKey,
                 child: Container(
                   width: double.infinity,
                   child: Center(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.stretch,
                       children: [
                         Text('Email',
                             style: TextStyle(
                               fontFamily: 'Poppins-Regular',
                               fontWeight: FontWeight(600),
                               color: AppColors.primary,
                             )
                         ),
                         SizedBox(height: 10),
                         _buildTextField(
                           textController: controller.passwordController,
                           hintText: 'Enter your email',
                           prefixIcon: CupertinoIcons.mail,
                           obscureText: true,
                         ),
                         SizedBox(height: 10),
                         Obx(
                                 () => CustomButton(
                               buttonText: 'Send reset link',
                               isLoading: controller.isLoading.value,
                               //onTap: ,
                             )
                         ),
                         SizedBox(height: 270),
                         Center(
                            child: Text('DummyJSON has no reset endpoint. The app checks the',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins-Regular',
                                  fontSize: 12,
                                  color: AppColors.lightCard
                              ),),
                         ),
                         SizedBox(height:5),
                         Center(
                           child: Text('email exists, then shows the success state.',
                             style: TextStyle(
                                 fontWeight: FontWeight.w500,
                                 fontFamily: 'Poppins-Regular',
                                 fontSize: 12,
                                 color: AppColors.lightCard
                             ),),
                         ),
                       ],
                     )
                   )
                 )
               )
             ],
          ),
        ),
      )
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

}