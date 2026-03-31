import 'dart:async';
import 'dart:math';
import 'package:record/record.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';

class RecorderService {
  final recorder = AudioRecorder();

  StreamSubscription? motionSub;
  StreamSubscription? locationSub;

  List<double> motionSamples = [];
  Position? currentPosition;

  bool isRecording = false;

  Future<String> startRecording() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = "${dir.path}/${DateTime.now().millisecondsSinceEpoch}.m4a";

    await recorder.start(const RecordConfig(), path: path);

    // Motion tracking
    motionSub = accelerometerEventStream().listen((event) {
      double magnitude = sqrt(
        event.x * event.x +
        event.y * event.y +
        event.z * event.z,
      );

      motionSamples.add(magnitude);
    });

    // Location tracking
    locationSub = Geolocator.getPositionStream().listen((pos) {
      currentPosition = pos;
    });

    isRecording = true;
    return path;
  }

  Future<Map<String, dynamic>> stopRecording() async {
    final path = await recorder.stop();

    await motionSub?.cancel();
    await locationSub?.cancel();

    isRecording = false;

    double avgMotion = motionSamples.isEmpty
        ? 0
        : motionSamples.reduce((a, b) => a + b) / motionSamples.length;

    motionSamples.clear();

    return {
      "path": path,
      "lat": currentPosition?.latitude ?? 0,
      "lng": currentPosition?.longitude ?? 0,
      "motion": avgMotion,
    };
  }
}