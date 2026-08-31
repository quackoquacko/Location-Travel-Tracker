enum LocationSource { gps, manual }

class LocationEntry {
  final String id;
  final DateTime startTimestamp;
  final DateTime? endTimestamp;
  final double? latitude;
  final double? longitude;
  final String city;
  final String country;
  final LocationSource source;
  final String? notes;

  LocationEntry({
    required this.id,
    required this.startTimestamp,
    this.endTimestamp,
    this.latitude,
    this.longitude,
    required this.city,
    required this.country,
    required this.source,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTimestamp': startTimestamp.toIso8601String(),
      'endTimestamp': endTimestamp?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'country': country,
      'source': source.name,
      'notes': notes,
    };
  }

  factory LocationEntry.fromMap(Map<String, dynamic> map) {
    return LocationEntry(
      id: map['id'] as String,
      startTimestamp: DateTime.parse(map['startTimestamp'] as String),
      endTimestamp: map['endTimestamp'] != null
          ? DateTime.parse(map['endTimestamp'] as String)
          : null,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      city: map['city'] as String,
      country: map['country'] as String,
      source: LocationSource.values.byName(map['source'] as String),
      notes: map['notes'] as String?,
    );
  }

  LocationEntry copyWith({
    DateTime? endTimestamp,
    String? notes,
  }) {
    return LocationEntry(
      id: id,
      startTimestamp: startTimestamp,
      endTimestamp: endTimestamp ?? this.endTimestamp,
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
      source: source,
      notes: notes ?? this.notes,
    );
  }
}