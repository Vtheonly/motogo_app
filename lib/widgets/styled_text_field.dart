import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class StyledTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final String? label;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final TextInputType keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;

  const StyledTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.label, this.prefixIcon, this.suffixIcon, this.onSuffixTap,
    this.obscureText = false, this.keyboardType = TextInputType.text,
    this.maxLines = 1, this.validator, this.onChanged,
    this.readOnly = false, this.onTap,
  });

  @override
  State<StyledTextField> createState() => _StyledTextFieldState();
}

class _StyledTextFieldState extends State<StyledTextField> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(widget.label!,
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500,
                color: _isFocused ? AppTheme.primaryColor : AppTheme.textPrimary)),
          ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: _isFocused ? [
              BoxShadow(color: AppTheme.primaryColor.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 4)),
            ] : [],
          ),
          child: Focus(
            onFocusChange: (f) => setState(() => _isFocused = f),
            child: TextFormField(
              controller: widget.controller, obscureText: widget.obscureText,
              keyboardType: widget.keyboardType, maxLines: widget.maxLines,
              validator: widget.validator, onChanged: widget.onChanged,
              readOnly: widget.readOnly, onTap: widget.onTap,
              style: GoogleFonts.poppins(fontSize: 15, color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: widget.hint,
                prefixIcon: widget.prefixIcon != null ? Icon(widget.prefixIcon,
                  color: _isFocused ? AppTheme.primaryColor : AppTheme.textSecondary) : null,
                suffixIcon: widget.suffixIcon != null ? GestureDetector(
                  onTap: widget.onSuffixTap,
                  child: Icon(widget.suffixIcon, color: AppTheme.textSecondary)) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
