import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class LanguageSwitch extends StatelessWidget {
  final bool value;
  final Function(bool) onChanged;
  final bool showLabels;
  final double size;

  const LanguageSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.showLabels = true,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildOption('🇺🇸', 'EN', false, !value),
          _buildOption('🇵🇰', 'UR', true, value),
        ],
      ),
    );
  }

  Widget _buildOption(String flag, String label, bool isUrdu, bool isSelected) {
    return GestureDetector(
      onTap: () => onChanged(isUrdu),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: showLabels ? 14 : 10,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              flag,
              style: TextStyle(
                fontSize: size * 0.5,
              ),
            ),
            if (showLabels) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}