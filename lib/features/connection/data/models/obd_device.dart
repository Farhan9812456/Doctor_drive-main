import 'package:freezed_annotation/freezed_annotation.dart';
import 'connection_type.dart';

part 'obd_device.freezed.dart';
part 'obd_device.g.dart';

@freezed
class ObdDevice with _$ObdDevice {
  const factory ObdDevice({
    required String id,
    required String name,
    @Default(ConnectionType.wifi) ConnectionType type,
    String? host, // For Wi-Fi
    int? port,    // For Wi-Fi
    String? address, // For Bluetooth MAC or BLE UUID
    @Default(false) bool isLastConnected,
  }) = _ObdDevice;

  factory ObdDevice.fromJson(Map<String, dynamic> json) =>
      _$ObdDeviceFromJson(json);
}
