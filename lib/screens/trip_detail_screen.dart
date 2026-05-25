import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/trip.dart';
import '../providers/api_providers.dart';
import '../utils/api_errors.dart';

class TripDetailScreen extends ConsumerStatefulWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  ConsumerState<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends ConsumerState<TripDetailScreen> {
  late Future<Trip> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(tripsServiceProvider).getById(widget.tripId);
  }

  String _fmtDateTime(DateTime dt) {
    final l = dt.toLocal();
    final d = '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
    final t = '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
    return '$d  $t';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip detail')),
      body: FutureBuilder<Trip>(
        future: _future,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            final msg = snap.error is ApiException
                ? (snap.error as ApiException).message
                : snap.error.toString();
            return Center(child: Text(msg));
          }
          final t = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${t.source} → ${t.destination}',
                              style:
                                  Theme.of(context).textTheme.titleLarge),
                          Text('₹${t.pricePerSeat.toStringAsFixed(0)}',
                              style:
                                  Theme.of(context).textTheme.titleLarge),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_fmtDateTime(t.departureTime)),
                      const SizedBox(height: 8),
                      Text('${t.seatsRemaining}/${t.availableSeats} seats available'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(t.driver.name ?? t.driver.phone),
                  subtitle: Text('★ ${t.driver.rating.toStringAsFixed(1)}'),
                ),
              ),
              if (t.vehicleType != null || t.vehicleNumber != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.directions_car),
                    title: Text(t.vehicleType ?? 'Vehicle'),
                    subtitle: t.vehicleNumber != null
                        ? Text(t.vehicleNumber!)
                        : null,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: t.seatsRemaining > 0
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Booking is coming in the next milestone.',
                            ),
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.event_seat),
                label: Text(
                  t.seatsRemaining > 0 ? 'Book a seat' : 'Sold out',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
