import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:fpdart/fpdart.dart';
import '../../../core/utils/logger.dart';
import '../../../core/errors/failure.dart';
import 'obd_connection_service.dart';

class BleService implements ObdConnectionService {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _writeCharacteristic;
  BluetoothCharacteristic? _readCharacteristic;
  StreamSubscription? _dataSubscription;
  final StreamController<List<int>> _dataController = StreamController.broadcast();

  @override
  Stream<List<int>> get dataStream => _dataController.stream;

  @override
  bool get isConnected => _device != null && _device!.isConnected;

  @override
  Future<Either<Failure, Unit>> connect(String address, [int port = 0]) async {
    try {
      logger.i('Attempting to connect to BLE Device $address');
      _device = BluetoothDevice.fromId(address);
      await _device!.connect(license: License.free);

      // Discover services to find RX/TX characteristics (standard BLE UART)
      List<BluetoothService> services = await _device!.discoverServices();
      for (var service in services) {
        for (var c in service.characteristics) {
          if (c.properties.write || c.properties.writeWithoutResponse) {
            _writeCharacteristic = c;
          }
          if (c.properties.notify || c.properties.read) {
            _readCharacteristic = c;
          }
        }
      }

      if (_writeCharacteristic == null || _readCharacteristic == null) {
        disconnect();
        return Left(ConnectionFailure('Required BLE characteristics not found'));
      }

      await _readCharacteristic!.setNotifyValue(true);
      _dataSubscription = _readCharacteristic!.onValueReceived.listen((value) {
        _dataController.add(value);
      });

      logger.i('Connected to BLE Device');
      return const Right(unit);
    } catch (e) {
      logger.e('BLE connection failed', error: e);
      return Left(ConnectionFailure(e.toString()));
    }
  }

  @override
  void sendCommand(String command) async {
    if (_writeCharacteristic == null || !isConnected) {
      logger.e('Cannot send command: BLE not connected');
      return;
    }
    try {
      final cmd = command.endsWith('\r') ? command : '$command\r';
      await _writeCharacteristic!.write(cmd.codeUnits, withoutResponse: false);
    } catch (e) {
      logger.e('Error sending BLE command: $e');
      disconnect();
    }
  }

  @override
  void disconnect() {
    _dataSubscription?.cancel();
    _device?.disconnect();
    _device = null;
    _writeCharacteristic = null;
    _readCharacteristic = null;
    logger.i('BLE Disconnected');
  }

  @override
  void dispose() {
    disconnect();
    _dataController.close();
  }
}
