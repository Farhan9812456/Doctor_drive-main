import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/obd_pids.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/obd_parser.dart';
import '../../../../data/datasources/obd/obd_connection_service.dart';
import '../../../../data/datasources/obd/obd_command_service.dart';
import '../../../connection/presentation/providers/connection_provider.dart';

// Repository Provider
final liveDataRepositoryProvider = Provider<LiveDataRepository>((ref) {
  return LiveDataRepositoryImpl(ref.watch(activeConnectionServiceProvider));
});

abstract class LiveDataRepository {
  Stream<double?> get rpmStream;
  Stream<double?> get speedStream;
  Stream<double?> get coolantTempStream;
  Stream<double?> get batteryVoltageStream;
  void startPolling();
  void stopPolling();
}

class LiveDataRepositoryImpl implements LiveDataRepository {
  final ObdConnectionService? _socketService;
  Timer? _pollingTimer;

  // We use broadcast streams derived from the main socket stream
  late final Stream<String> _textStream;

  LiveDataRepositoryImpl(this._socketService) {
    if (_socketService == null) {
      _textStream = const Stream.empty();
    } else {
      _textStream = _socketService.dataStream
          .map((bytes) => String.fromCharCodes(bytes))
          .asBroadcastStream();
    }
  }

  @override
  Stream<double?> get rpmStream => _textStream.map(
    (response) => ObdDataParser.parse(response, ObdPids.engineRpm),
  );

  @override
  Stream<double?> get speedStream => _textStream.map(
    (response) => ObdDataParser.parse(response, ObdPids.vehicleSpeed),
  );

  @override
  Stream<double?> get coolantTempStream => _textStream.map(
    (response) => ObdDataParser.parse(response, ObdPids.coolantTemp),
  );

  @override
  Stream<double?> get batteryVoltageStream => _textStream.map(
    (response) => ObdDataParser.parse(response, ObdPids.controlModuleVoltage),
  );

  @override
  void startPolling() {
    _pollingTimer?.cancel();
    // Alternating poll between metrics every 200ms
    int counter = 0;
    _pollingTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!(_socketService?.isConnected ?? false)) return;

      final pidsToPoll = [
        ObdPids.engineRpm,
        ObdPids.vehicleSpeed,
        ObdPids.coolantTemp,
        ObdPids.controlModuleVoltage,
      ];
      final cmd = ObdCommandService.formatPid(
        pidsToPoll[counter % pidsToPoll.length],
      );

      _socketService?.sendCommand(cmd);
      counter++;
    });
    logger.i('Started polling Live Data');
  }

  @override
  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    logger.i('Stopped polling Live Data');
  }
}
