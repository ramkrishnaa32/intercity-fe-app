import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/api_providers.dart';

/// Dropdown of supported cities, populated from `GET /trips/cities`.
class CityDropdown extends ConsumerWidget {
  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;
  final Set<String> exclude;

  const CityDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
    this.exclude = const {},
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citiesAsync = ref.watch(citiesProvider);
    return citiesAsync.when(
      loading: () => InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: const Row(
          children: [
            SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Text('Loading cities...'),
          ],
        ),
      ),
      error: (e, _) => InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: 'Failed to load cities',
        ),
        child: TextButton(
          onPressed: () => ref.invalidate(citiesProvider),
          child: const Text('Retry'),
        ),
      ),
      data: (cities) {
        final items = cities.where((c) => !exclude.contains(c)).toList();
        return DropdownButtonFormField<String>(
          initialValue: items.contains(value) ? value : null,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final c in items)
              DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: onChanged,
          validator: validator,
        );
      },
    );
  }
}
