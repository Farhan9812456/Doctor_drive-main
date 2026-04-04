import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/logger.dart';
import '../../../../data/datasources/obd/obd_connection_service.dart';
import '../../../../data/datasources/obd/tcp_socket_service.dart';
import '../../../../data/datasources/obd/bluetooth_classic_service.dart';
import '../../../../data/datasources/obd/ble_service.dart';
import '../../../../data/datasources/obd/obd_command_service.dart';
import '../../data/models/obd_device.dart';
import '../../data/models/connection_type.dart';
import 'connection_state.dart';

// Logic Provider
final connectionProvider =
    StateNotifierProvider<ConnectionNotifier, SocketConnectionState>((ref) {
      return ConnectionNotifier();
    });

// Provides the active service
final activeConnectionServiceProvider = Provider<ObdConnectionService?>((ref) {
  ref.watch(connectionProvider);
  return ref.read(connectionProvider.notifier).socketService;
});

class ConnectionNotifier extends StateNotifier<SocketConnectionState> {
  ObdConnectionService? _socketService;

  ConnectionNotifier() : super(const SocketConnectionState());

  Future<void> connect(ObdDevice device) async {
    if (state.status == ConnectionStatus.connecting) return;

    ObdConnectionService service;
    String targetAddress;
    int targetPort = 35000;

    switch (device.type) {
      case ConnectionType.wifi:
        service = TcpSocketService();
        targetAddress = device.host ?? AppConstants.defaultObdIp;
        targetPort = device.port ?? AppConstants.defaultObdPort;
        break;
      case ConnectionType.bluetoothClassic:
        service = BluetoothClassicService();
        targetAddress = device.address ?? '';
        break;
      case ConnectionType.ble:
        service = BleService();
        targetAddress = device.address ?? '';
        break;
    }

    _socketService?.dispose();
    _socketService = service;

    state = state.copyWith(
      status: ConnectionStatus.connecting,
      ipAddress: targetAddress,
      port: targetPort,
      errorMessage: null,
    );

    final result = await _socketService!.connect(targetAddress, targetPort);

    result.fold(
      (failure) {
        state = state.copyWith(
          status: ConnectionStatus.error,
          errorMessage: failure.message,
        );
      },
      (_) {
        state = state.copyWith(status: ConnectionStatus.connected);
        _initializeObd();
      },
    );
  }


  ObdConnectionService? get socketService => _socketService;

  void _initializeObd() {
    // Basic initialization sequence
    _socketService?.sendCommand(ObdCommandService.reset);
    Future.delayed(const Duration(seconds: 1), () {
      _socketService?.sendCommand(ObdCommandService.echoOff);
      _socketService?.sendCommand(ObdCommandService.headersOff);
      _socketService?.sendCommand(ObdCommandService.protocolAuto);
    });
  }

  Future<void> autoReconnect(ObdDevice device) async {
    const int maxRetries = 3;
    int attempts = 0;
    while (state.status != ConnectionStatus.connected &&
        attempts < maxRetries) {
      attempts++;
      logger.i('Auto-reconnect attempt $attempts');
      await connect(device);
      if (state.status == ConnectionStatus.connected) break;
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  void disconnect() {
    _socketService?.disconnect();
    state = state.copyWith(status: ConnectionStatus.disconnected);
  }
}
