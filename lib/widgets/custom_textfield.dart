import 'package:flutter/material.dart';

import '../utils/colors.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    this.hintText,
    this.prefixIcon,
    this.isPassword = false,
    this.showLabel = false,
    this.onChange,
    this.borderRadius = 30,
    this.prefixIconColor = AppColors.hintColor,
    this.hintColor = AppColors.hintColor,
    this.backgroundColor = Colors.white,
    this.label = "Field",
    required this.controller,
    this.functionValidate,
  });

  final String? label;
  final String? hintText;
  final TextEditingController controller;
  final IconData? prefixIcon;
  final bool? isPassword;
  final bool? showLabel;
  final Color? hintColor;
  final Color prefixIconColor;
  final double? borderRadius;
  final Color? backgroundColor;
  final dynamic? Function(String)? onChange;
  final String? Function(String)? functionValidate;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          if (widget.showLabel!) Text(widget.label ?? ""),
          TextFormField(
            style: const TextStyle(fontSize: 15.0),
            obscureText: widget.isPassword ?? false,
            controller: widget.controller,
            onChanged: (value) => widget.onChange != null
                ? widget.onChange!(value!)
                : commonValidation(value!, widget.label!),
            validator: (value) => widget.functionValidate != null
                ? widget.functionValidate!(value!)
                : commonValidation(value!, widget.label!),
            decoration: InputDecoration(
              fillColor: widget.backgroundColor,
              filled: true,
              hintStyle: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w400,
                color: widget.hintColor,
              ),
              prefixIcon: Icon(widget.prefixIcon, color: widget.prefixIconColor,),
              suffixIcon: widget.isPassword!
                  ? Icon(Icons.visibility_off)
                  : null,
              hintText: widget.hintText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius!),
                borderSide: BorderSide(color: Colors.grey[300]!, width: 0.0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String? commonValidation(String value, String fieldName) {
  var required = requiredValidator(value, fieldName);
  if (required != null) {
    return required;
  }
  return null;
}

String? requiredValidator(value, fieldName) {
  if (value.isEmpty) {
    return "$fieldName is required";
  }
  return null;
}
