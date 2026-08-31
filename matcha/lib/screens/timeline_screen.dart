import 'package:flutter/material.dart';
import '../models/location_entry.dart';
import '../services/database_service.dart';
import 'add_manual_entry_screen.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  late Future<List<LocationEntry>> _entriesFuture;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  void _loadEntries() {
    setState(() {
      _entriesFuture = DatabaseService.instance.getAllEntries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Timeline')),
      body: FutureBuilder<List<LocationEntry>>(
        future: _entriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final entries = snapshot.data ?? [];
          if (entries.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No entries yet.\nThey\'ll appear here once GPS logs a location, or you add one manually.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final sorted = entries.reversed.toList(); // newest first
          return RefreshIndicator(
            onRefresh: () async => _loadEntries(),
            child: ListView.builder(
              itemCount: sorted.length,
              itemBuilder: (context, index) {
                final entry = sorted[index];
                return ListTile(
                  leading: Icon(
                    entry.source == LocationSource.gps
                        ? Icons.gps_fixed
                        : Icons.edit_location_alt,
                    color: entry.source == LocationSource.gps
                        ? Colors.blue
                        : Colors.orange,
                  ),
                  title: Text('${entry.city}, ${entry.country}'),
                  subtitle: Text(_formatDateRange(entry)),
                  trailing: (entry.notes?.isNotEmpty ?? false)
                      ? const Icon(Icons.notes, size: 18)
                      : null,
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddManualEntryScreen()),
          );
          _loadEntries(); // refresh in case a new entry was added
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDateRange(LocationEntry entry) {
    String fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
    if (entry.endTimestamp != null) {
      return '${fmt(entry.startTimestamp)} → ${fmt(entry.endTimestamp!)}';
    }
    return fmt(entry.startTimestamp);
  }
}