import 'package:flutter/material.dart';
import '../models/log_entry.dart';

class LogProvider with ChangeNotifier {
  final List<LogEntry> _logs = [];

  List<LogEntry> get logs => _logs;

  void addLog(LogEntry log) {
    _logs.add(log);
    notifyListeners();
  }
}