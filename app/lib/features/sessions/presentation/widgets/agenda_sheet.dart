import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/training_session.dart';
import 'session_buttons.dart';
import 'session_sheet_meta.dart';
import 'session_tokens.dart';

class AgendaSheet extends StatelessWidget {
  const AgendaSheet({
    super.key,
    required this.session,
    required this.now,
    required this.onEdit,
  });

  final TrainingSession session;
  final DateTime now;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final desc = session.description ?? '';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SessionSheetMeta(session: session, now: now),
            const SizedBox(height: 18),
            Text(
              'AGENDA',
              style: msT(11, FontWeight.w600, msMuted, spacing: 0.55),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: msGrey3,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                desc.isEmpty
                    ? 'No agenda has been added for this session yet.'
                    : desc,
                style: msT(
                  14,
                  FontWeight.w400,
                  desc.isEmpty ? msMuted : msInk,
                  height: 20 / 14,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SessionSmallButton(
                label: desc.isEmpty ? 'Add agenda' : 'Edit agenda',
                icon: const FigmaIcon(
                  '$msA/add_notes.svg',
                  width: 10.7,
                  height: 13.3,
                ),
                background: msContainer,
                foreground: msOnContainer,
                onTap: onEdit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
