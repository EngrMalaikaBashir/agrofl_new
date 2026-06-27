
import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class SectionCard extends StatelessWidget {
  final Widget child;
  final String? title;
  final IconData? icon;
  final Color titleColor;
  final bool isGradient;
  final EdgeInsets? padding;
  final EdgeInsets? contentPadding;
  final double? elevation;
  final VoidCallback? onTap;

  const SectionCard({
    super.key,
    required this.child,
    this.title,
    this.icon,
    this.titleColor = AppColors.primary,
    this.isGradient = false,
    this.padding,
    this.contentPadding,
    this.elevation,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget cardContent = Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isGradient ? AppColors.primaryGradient : null,
        color: isGradient ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isGradient 
            ? null 
            : Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: elevation != null 
            ? [BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: elevation!,
                offset: const Offset(0, 2),
              )]
            : (isGradient ? [AppColors.shadow] : [AppColors.shadowLight]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: (isGradient ? Colors.white : titleColor)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon, 
                      color: isGradient ? Colors.white : titleColor, 
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    title!,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isGradient ? Colors.white : titleColor,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (isGradient) 
              Container(height: 1, color: Colors.white.withValues(alpha: 0.2)),
            if (isGradient) const SizedBox(height: 14),
          ],
          Padding(
            padding: contentPadding ?? EdgeInsets.zero,
            child: child,
          ),
        ],
      ),
    );

    if (onTap != null) {
      cardContent = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

// Extension for easy card creation
extension SectionCardExtension on SectionCard {
  SectionCard copyWith({
    Widget? child,
    String? title,
    IconData? icon,
    Color? titleColor,
    bool? isGradient,
    EdgeInsets? padding,
    EdgeInsets? contentPadding,
    double? elevation,
    VoidCallback? onTap,
  }) {
    return SectionCard(
      child: child ?? this.child,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      titleColor: titleColor ?? this.titleColor,
      isGradient: isGradient ?? this.isGradient,
      padding: padding ?? this.padding,
      contentPadding: contentPadding ?? this.contentPadding,
      elevation: elevation ?? this.elevation,
      onTap: onTap ?? this.onTap,
    );
  }
}