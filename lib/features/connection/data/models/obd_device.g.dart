// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'obd_device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ObdDeviceImpl _$$ObdDeviceImplFromJson(Map<String, dynamic> json) =>
    _$ObdDeviceImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      type: $enumDecodeNullable(_$ConnectionTypeEnumMap, json['type']) ??
          ConnectionType.wifi,
      host: json['host'] as String?,
      port: (json['port'] as num?)?.toInt(),
      address: json['address'] as String?,
      isLastConnected: json['isLastConnected'] as bool? ?? false,
    );

Map<String, dynamic> _$$ObdDeviceImplToJson(_$ObdDeviceImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$ConnectionTypeEnumMap[instance.type]!,
      'host': instance.host,
      'port': instance.port,
      'address': instance.address,
      'isLastConnected': instance.isLastConnected,
    };

const _$ConnectionTypeEnumMap = {
  ConnectionType.wifi: 'wifi',
  ConnectionType.bluetoothClassic: 'bluetoothClassic',
  ConnectionType.ble: 'ble',
};
