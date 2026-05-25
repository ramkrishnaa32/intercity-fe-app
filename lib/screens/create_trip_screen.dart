import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/api_providers.dart';
import '../providers/auth_provider.dart';
import '../services/trips_service.dart';
import '../utils/api_errors.dart';
import '../widgets/city_dropdown.dart';

class CreateTripScreen extends ConsumerStatefulWidget {
  const CreateTripScreen({super.key});

  @override
  ConsumerState<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends ConsumerState<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _source;
  String? _destination;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  final _seatsCtrl = TextEditingController(text: '3');
  final _priceCtrl = TextEditingController(text: '300');
  final _vehicleTypeCtrl = TextEditingController();
  final _vehicleNumberCtrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _seatsCtrl.dispose();
    _priceCtrl.dispose();
    _vehicleTypeCtrl.dispose();
    _vehicleNumberCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      initialDate: _date,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  DateTime get _departure => DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_departure.isBefore(DateTime.now())) {
      setState(() => _error = 'Departure must be in the future');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final req = TripCreateRequest(
        source: _source!,
        destination: _destination!,
        departureTime: _departure,
        availableSeats: int.parse(_seatsCtrl.text),
        pricePerSeat: double.parse(_priceCtrl.text),
        vehicleType: _vehicleTypeCtrl.text.trim().isEmpty
            ? null
            : _vehicleTypeCtrl.text.trim(),
        vehicleNumber: _vehicleNumberCtrl.text.trim().isEmpty
            ? null
            : _vehicleNumberCtrl.text.trim(),
      );
      final created = await ref.read(tripsServiceProvider).create(req);
      // The first POST /trips auto-promotes the user to driver; refresh state.
      await ref.read(authControllerProvider.notifier).refreshMe();
      if (!mounted) return;
      context.pushReplacement('/trips/${created.id}');
    } on ApiException catch (e) {
      setState(() => _error = _humanizeError(e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _humanizeError(String code) {
    switch (code) {
      case 'unknown_source_city':
        return 'Source city not supported yet.';
      case 'unknown_destination_city':
        return 'Destination city not supported yet.';
      case 'source_equals_destination':
        return 'Source and destination must differ.';
      case 'departure_in_past':
        return 'Departure must be in the future.';
      default:
        return code;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
    final timeLabel =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    return Scaffold(
      appBar: AppBar(title: const Text('Post a trip')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              CityDropdown(
                label: 'From',
                value: _source,
                exclude: {?_destination},
                onChanged: (v) => setState(() => _source = v),
                validator: (v) => v == null ? 'Pick a source city' : null,
              ),
              const SizedBox(height: 12),
              CityDropdown(
                label: 'To',
                value: _destination,
                exclude: {?_source},
                onChanged: (v) => setState(() => _destination = v),
                validator: (v) => v == null ? 'Pick a destination city' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(dateLabel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: _pickTime,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Time',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(timeLabel),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _seatsCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Seats',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 1 || n > 8) {
                          return '1–8';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price / seat',
                        prefixText: '₹ ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n < 0) return 'Enter price';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _vehicleTypeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vehicle type (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'sedan, suv, hatchback, ...',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _vehicleNumberCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vehicle number (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'OD 02 AB 1234',
                ),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red)),
                ),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Post trip'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
