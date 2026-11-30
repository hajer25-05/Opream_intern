import 'package:flutter/material.dart';

import 'exam_primary_button.dart';
import 'exam_take_header.dart';
import 'exam_take_style.dart';

/// Full-screen message state (already submitted / no questions).
class ExamMessageView extends StatelessWidget {
  const ExamMessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.onBack,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Column(
        children: [
          ExamTakeHeader(onBack: onBack),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: ExamTokens.tint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 28,
                        color: ExamTokens.primaryBright,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: examInter(
                        18,
                        FontWeight.w600,
                        ExamTokens.text,
                        height: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: examInter(
                        14,
                        FontWeight.w400,
                        ExamTokens.textSecondary,
                        height: 20,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ExamPrimaryButton(label: actionLabel, onPressed: onAction),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
