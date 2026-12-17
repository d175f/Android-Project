import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/itinerary_item.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../utils/trip_actions.dart';
import '../utils/validators.dart';

class ActivityFormScreen extends StatefulWidget {
  const ActivityFormScreen({super.key, required this.tripId, this.activityId});

  final int tripId;
  final int? activityId;

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  Trip? _trip;
  ItineraryItem? _editing;
  late DateTime _date;
  late TimeOfDay _start;
  TimeOfDay? _end;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final TripProvider provider = context.read<TripProvider>();
    _trip = provider.byId(widget.tripId);
    if (widget.activityId != null) {
      final ItineraryItem? found = provider.activityById(widget.activityId!);
      _editing = found?.tripId == widget.tripId ? found : null;
    }
    _date = _editing?.date ?? _trip?.startDate ?? DateTime.now();
    _start =
        _parseTime(_editing?.startTime) ?? const TimeOfDay(hour: 9, minute: 0);
    _end = _parseTime(_editing?.endTime);
    _titleController.text = _editing?.title ?? '';
    _noteController.text = _editing?.note ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 5),
      lastDate: DateTime(_date.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  static TimeOfDay? _parseTime(String? value) {
    if (value == null) return null;
    final List<String> parts = value.split(':');
    if (parts.length != 2) return null;
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  static String _format(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime({required bool isStart}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : (_end ?? _start),
      initialEntryMode: TimePickerEntryMode.inputOnly,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
      _timeError = null;
    });
  }

  Future<void> _save() async {
    final bool fieldsValid = _formKey.currentState!.validate();
    final String? timeError = Validators.timeRange(
      _format(_start),
      _end == null ? null : _format(_end!),
    );
    setState(() => _timeError = timeError);
    if (!fieldsValid || timeError != null) return;
    final TripProvider provider = context.read<TripProvider>();
    final DateTime date = Formatters.dateOnly(_date);
    final String startTime = _format(_start);
    final String? endTime = _end == null ? null : _format(_end!);
    if (_editing != null) {
      await provider.updateActivity(
        _editing!.copyWith(
          title: _titleController.text.trim(),
          date: date,
          startTime: startTime,
          endTime: endTime,
          clearEndTime: endTime == null,
          note: _noteController.text.trim(),
        ),
      );
    } else {
      await provider.addActivity(
        tripId: widget.tripId,
        title: _titleController.text.trim(),
        date: date,
        startTime: startTime,
        endTime: endTime,
        note: _noteController.text.trim(),
      );
    }
    if (!mounted) return;
    popOrGo(context, '/trips/${widget.tripId}/itinerary');
  }

  Future<void> _delete() async {
    final bool confirmed = await confirmDelete(
      context,
      title: 'Delete activity?',
      message: '"${_editing!.title}" will be removed from the itinerary.',
    );
    if (!confirmed || !mounted) return;
    await context.read<TripProvider>().deleteActivity(_editing!.id);
    if (!mounted) return;
    popOrGo(context, '/trips/${widget.tripId}/itinerary');
  }

  @override
  Widget build(BuildContext context) {
    if (_trip == null || (widget.activityId != null && _editing == null)) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Activity not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? 'New activity' : 'Edit activity'),
        actions: <Widget>[
          if (_editing != null)
            IconButton(
              tooltip: 'Delete activity',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextFormField(
                key: const Key('activityTitleField'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Activity',
                  hintText: 'Visit the Colosseum',
                  prefixIcon: Icon(Icons.event_note_outlined),
                ),
                validator: (String? v) =>
                    Validators.requiredText(v, field: 'Activity'),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
                  ),
                  child: Text(Formatters.date(_date)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      key: const Key('startTimeField'),
                      onTap: () => _pickTime(isStart: true),
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'From',
                          prefixIcon: Icon(Icons.schedule_rounded, size: 20),
                        ),
                        child: Text(_format(_start)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      key: const Key('endTimeField'),
                      onTap: () => _pickTime(isStart: false),
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'To (optional)',
                          suffixIcon: _end == null
                              ? null
                              : IconButton(
                                  tooltip: 'Clear end time',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () => setState(() {
                                    _end = null;
                                    _timeError = null;
                                  }),
                                ),
                        ),
                        child: Text(_end == null ? '—' : _format(_end!)),
                      ),
                    ),
                  ),
                ],
              ),
              if (_timeError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 12),
                  child: Text(
                    _timeError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('saveActivityButton'),
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save activity'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
