import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';

import '../providers/log_provider.dart';
import '../services/recorder_service.dart';
import '../models/log_entry.dart';
import '../utils/permissions.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final recorder = RecorderService();
  final player = AudioPlayer();

  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    requestPermissions();
  }

  void toggleRecording() async {
    if (!recorder.isRecording) {
      await recorder.startRecording();
    } else {
      final data = await recorder.stopRecording();

      Provider.of<LogProvider>(context, listen: false).addLog(
        LogEntry(
          filePath: data["path"],
          latitude: data["lat"],
          longitude: data["lng"],
          avgMotion: data["motion"],
          timestamp: DateTime.now(),
        ),
      );
    }

    setState(() {});
  }

  void playAudio(String path) async {
    if (isPlaying) {
      await player.stop();
      isPlaying = false;
    } else {
      await player.play(DeviceFileSource(path));
      isPlaying = true;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final logs = Provider.of<LogProvider>(context).logs;

    return Scaffold(
      appBar: AppBar(title: Text("Logger App")),
      body: Column(
        children: [
          ElevatedButton(
            onPressed: toggleRecording,
            child: Text(
              recorder.isRecording ? "Stop Recording" : "Start Recording",
            ),
          ),

          Text(recorder.isRecording ? "Recording..." : "Idle"),

          Expanded(
            child: ListView.builder(
              itemCount: logs.length,
              itemBuilder: (_, i) {
                final log = logs[i];

                return ListTile(
                  title: Text("Motion: ${log.avgMotion.toStringAsFixed(2)}"),
                  subtitle: Text(
                    "Lat: ${log.latitude}, Lng: ${log.longitude}",
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.play_arrow),
                    onPressed: () => playAudio(log.filePath),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}