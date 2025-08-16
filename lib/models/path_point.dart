class PathPoint {
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  const PathPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'lat': latitude,
        'lon': longitude,
        'ts': timestamp.toIso8601String(),
      };

  factory PathPoint.fromJson(Map<String, dynamic> json) => PathPoint(
        latitude: (json['lat'] as num).toDouble(),
        longitude: (json['lon'] as num).toDouble(),
        timestamp: DateTime.parse(json['ts'] as String),
      );
}
