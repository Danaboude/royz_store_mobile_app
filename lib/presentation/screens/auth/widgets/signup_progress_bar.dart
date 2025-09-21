import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_theme.dart';

class SignupProgressBar extends StatelessWidget {
  final int currentStage;
  final List<String> stages;

  const SignupProgressBar({
    super.key,
    required this.currentStage,
    required this.stages,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = context.locale.languageCode == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Text(
            'auth.signup'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 32 : 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          
          // Progress Line
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (currentStage + 1) / stages.length,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          
          // Stage Indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: stages.asMap().entries.map((entry) {
              final index = entry.key;
              final stage = entry.value;
              final isActive = index == currentStage;
              final isCompleted = index < currentStage;
              
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < stages.length - 1 ? 8 : 0),
                  child: Column(
                    children: [
                      Container(
                        width: isTablet ? 40 : 32,
                        height: isTablet ? 40 : 32,
                        decoration: BoxDecoration(
                          color: isCompleted 
                              ? AppTheme.secondary 
                              : isActive 
                                  ? AppTheme.white 
                                  : AppTheme.white.withOpacity(0.5),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isActive ? AppTheme.secondary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: isCompleted
                              ? Icon(
                                  Icons.check,
                                  color: AppTheme.primary,
                                  size: isTablet ? 20 : 16,
                                )
                              : Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: isActive ? AppTheme.primary : AppTheme.textSecondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isTablet ? 16 : 14,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        stage.tr(),
                        style: TextStyle(
                          color: isActive ? AppTheme.white : AppTheme.white.withOpacity(0.7),
                          fontSize: isTablet ? 12 : 10,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
} 