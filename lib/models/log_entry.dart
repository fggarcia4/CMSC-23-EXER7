class LogEntry {
  final String filePath;
  final double latitude;
  final double longitude;
  final double avgMotion;
  final DateTime timestamp;

  LogEntry({
    required this.filePath,
    required this.latitude,
    required this.longitude,
    required this.avgMotion,
    required this.timestamp,
  });
}