import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'package:e_commerce_2/utils/colors.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.buttonText,
    this.buttonColor = AppColors.primary,
    this.textColor = Colors.white,
    this.isLoading = false,
    this.onTap,
  });

  final String buttonText;
  final Color? buttonColor;
  final bool? isLoading;
  final Color? textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.primary),
        child: isLoading! ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            SpinKitCircle(color: Colors.white, size: 20,),
            Text("Please wait...", style: TextStyle(color: Colors.white),)
          ],
        ) : Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(25.0)),
          child: Text(buttonText, style: TextStyle(color: textColor, fontSize: 16)),
        ),
      ),
    );
  }
}
