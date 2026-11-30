import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/format.dart';
import '../../../placements/domain/entities/placement.dart';
import '../utils/session_time.dart';
import 'session_tokens.dart';

class AvailabilitySheet extends StatefulWidget {
  const AvailabilitySheet({
    super.key,
    required this.initialStart,
    required this.firstDate,
    required this.placements,
    required this.onSubmit,
  });

  final DateTime initialStart;
  final DateTime firstDate;
  final List<Placement> placements;
  final Future<void> Function(DateTime start, DateTime end, String? placementId)
  onSubmit;

  @override
  State<AvailabilitySheet> createState() => _AvailabilitySheetState();
}

class _AvailabilitySheetState extends State<AvailabilitySheet> {
  late DateTime _date = msDay(widget.initialStart);
  late TimeOfDay _start = TimeOfDay.fromDateTime(widget.initialStart);
  late TimeOfDay _end = TimeOfDay(
    hour: (widget.initialStart.hour + 1) % 24,
    minute: widget.initialStart.minute,
  );
  String? _placementId;
  bool _busy = false;

  DateTime _at(TimeOfDay t) =>
      DateTime(_date.year, _date.month, _date.day, t.hour, t.minute);

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(widget.firstDate) ? widget.firstDate : _date,
      firstDate: widget.firstDate,
      lastDate: DateTime(widget.firstDate.year + 2, 12, 31),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime(bool start) async {
    final t = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (t == null) return;
    setState(() {
      if (start) {
        _start = t;
        if (!_at(_end).isAfter(_at(_start)))
          _end = TimeOfDay(hour: (t.hour + 1) % 24, minute: t.minute);
      } else {
        _end = t;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final valid = _at(_end).isAfter(_at(_start));
    Widget field(
      String label,
      String value,
      VoidCallback onTap,
      IconData icon,
    ) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: msGrey3,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: msT(11, FontWeight.w600, msMuted, spacing: 0.55),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(icon, size: 16, color: msBlue),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(value, style: msT(14, FontWeight.w600, msInk)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Office Hours', style: msT(18, FontWeight.w600, msInk)),
              const SizedBox(height: 4),
              Text(
                'Publish a drop-in slot your students can attend.',
                style: msT(13, FontWeight.w400, msMuted, height: 18 / 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  field(
                    'DATE',
                    DateFormat('EEE, MMM d').format(_date),
                    _pickDate,
                    Icons.event_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  field(
                    'FROM',
                    Fmt.time(_at(_start)),
                    () => _pickTime(true),
                    Icons.schedule,
                  ),
                  const SizedBox(width: 10),
                  field(
                    'TO',
                    Fmt.time(_at(_end)),
                    () => _pickTime(false),
                    Icons.schedule,
                  ),
                ],
              ),
              if (widget.placements.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  initialValue: _placementId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'For student (optional)',
                    filled: true,
                    fillColor: msGrey3,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All my students'),
                    ),
                    for (final p in widget.placements)
                      DropdownMenuItem<String?>(
                        value: p.id,
                        child: Text(
                          p.student.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _placementId = v),
                ),
              ],
              if (!valid) ...[
                const SizedBox(height: 8),
                Text(
                  'End time must be after the start time.',
                  style: msT(12, FontWeight.w500, msDanger),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                height: 44,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: msBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: !valid || _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          await widget.onSubmit(
                            _at(_start),
                            _at(_end),
                            _placementId,
                          );
                          if (mounted) setState(() => _busy = false);
                        },
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Publish office hours',
                          style: msT(14, FontWeight.w600, Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
