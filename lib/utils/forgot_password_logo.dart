import 'package:flutter/material.dart';
import 'package:e_commerce_2/utils/colors.dart';

class ForgotPasswordLogo extends StatelessWidget {
  const ForgotPasswordLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.seed,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.lock,
        color: AppColors.primary,
        size: 24,
      ),
    );
  }
}