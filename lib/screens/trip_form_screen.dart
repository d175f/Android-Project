import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../utils/trip_actions.dart';
import '../utils/validators.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.tripId});

  final int? tripId;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();

  Trip? _editing;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _dateError;

  @override
  void initState() {
    super.initState();
    if (widget.tripId != null) {
      _editing = context.read<TripProvider>().byId(widget.tripId!);
    }
    final Trip? trip = _editing;
    if (trip != null) {
      _nameController.text = trip.name;
      _destinationController.text = trip.destination;
      _budgetController.text = trip.budget.round().toString();
      _startDate = trip.startDate;
      _endDate = trip.endDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime today = Formatters.dateOnly(DateTime.now());
    final DateTime initial = isStart
        ? (_startDate ?? today)
        : (_endDate ?? _startDate ?? today);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 5),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
      _dateError = null;
    });
  }

  Future<void> _save() async {
    final bool fieldsValid = _formKey.currentState!.validate();
    String? dateError;
    if (_startDate == null || _endDate == null) {
      dateError = 'Choose the start and end dates';
    } else if (_endDate!.isBefore(_startDate!)) {
      dateError = 'End date cannot be earlier than start date';
    }
    setState(() => _dateError = dateError);
    if (!fieldsValid || dateError != null) return;

    final TripProvider trips = context.read<TripProvider>();
    final String name = _nameController.text.trim();
    final String destination = _destinationController.text.trim();
    final double budget = Validators.parseAmount(_budgetController.text)!;

    if (_editing != null) {
      await trips.updateTrip(
        _editing!.copyWith(
          name: name,
          destination: destination,
          startDate: _startDate,
          endDate: _endDate,
          budget: budget,
        ),
      );
      if (!mounted) return;
      popOrGo(context, '/trips/${_editing!.id}');
    } else {
      final Trip trip = await trips.addTrip(
        name: name,
        destination: destination,
        startDate: _startDate!,
        endDate: _endDate!,
        budget: budget,
      );
      if (!mounted) return;
      context.go('/trips/${trip.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isEditing = widget.tripId != null;
    if (isEditing && _editing == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Trip not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit trip' : 'New trip')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextFormField(
                key: const Key('tripNameField'),
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Trip name',
                  hintText: 'Summer in Rome',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
                validator: (String? v) =>
                    Validators.requiredText(v, field: 'Trip name'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('tripDestinationField'),
                controller: _destinationController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  hintText: 'Rome, Italy',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (String? v) =>
                    Validators.requiredText(v, field: 'Destination'),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _DateField(
                      key: const Key('tripStartField'),
                      label: 'Start date',
                      date: _startDate,
                      onTap: () => _pickDate(isStart: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateField(
                      key: const Key('tripEndField'),
                      label: 'End date',
                      date: _endDate,
                      onTap: () => _pickDate(isStart: false),
                    ),
                  ),
                ],
              ),
              if (_dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(
                    _dateError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('tripBudgetField'),
                controller: _budgetController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Total budget (₸)',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                validator: Validators.budget,
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                key: const Key('saveTripButton'),
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(isEditing ? 'Save changes' : 'Create trip'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    super.key,
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
        ),
        child: Text(
          date == null ? 'Select' : Formatters.date(date!),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
