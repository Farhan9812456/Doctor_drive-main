import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:fpdart/fpdart.dart';
import '../../../core/utils/logger.dart';
import '../../../core/errors/failure.dart';
import 'obd_connection_service.dart';

class BluetoothClassicService implements ObdConnectionService {
  BluetoothConnection? _connection;
  final StreamController<List<int>> _dataController = StreamController.broadcast();

  @override
  Stream<List<int>> get dataStream => _dataController.stream;

  @override
  bool get isConnected => _connection?.isConnected ?? false;

  @override
  Future<Either<Failure, Unit>> connect(String address, [int port = 0]) async {
    try {
      logger.i('Attempting to connect to Bluetooth Classical Device $address');
      _connection = await BluetoothConnection.toAddress(address);
      
      _connection!.input!.listen((data) {
        _dataController.add(data);
      }).onDone(() {
        logger.w('Bluetooth connection closed by remote');
        disconnect();
      });

      logger.i('Connected to Bluetooth ELM327');
      return const Right(unit);
    } catch (e) {
      logger.e('Bluetooth Classical connection failed', error: e);
      return Left(ConnectionFailure(e.toString()));
    }
  }

  @override
  void sendCommand(String command) async {
    if (_connection == null || !isConnected) {
      logger.e('Cannot send command: Bluetooth not connected');
      return;
    }
    try {
      final cmd = command.endsWith('\r') ? command : '$command\r';
      _connection!.output.add(Uint8List.fromList(cmd.codeUnits));
      await _connection!.output.allSent;
    } catch (e) {
      logger.e('Error sending Bluetooth command: $e');
      disconnect();
    }
  }

  @override
  void disconnect() {
    _connection?.dispose();
    _connection = null;
    logger.i('Bluetooth Disconnected');
  }

  @override
  void dispose() {
    disconnect();
    _dataController.close();
  }
}
