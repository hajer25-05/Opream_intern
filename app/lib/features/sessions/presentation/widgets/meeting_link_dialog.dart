import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/widgets/feedback.dart';
import 'session_tokens.dart';

class MeetingLinkDialog extends StatelessWidget {
  const MeetingLinkDialog({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Join call', style: msT(18, FontWeight.w600, msInk)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: msT(14, FontWeight.w500, msMuted)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: msGrey3,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(url, style: msT(14, FontWeight.w500, msBlue)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: msBlue),
          icon: const Icon(Icons.copy, size: 18),
          label: const Text('Copy link'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url));
            if (context.mounted) {
              Navigator.pop(context);
              showMessage(
                context,
                'Meeting link copied — paste it in your browser',
              );
            }
          },
        ),
      ],
    );
  }
}
