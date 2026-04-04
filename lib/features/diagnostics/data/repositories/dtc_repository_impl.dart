import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/logger.dart';
import '../../../../data/datasources/obd/obd_connection_service.dart';
import '../../../../data/datasources/obd/obd_command_service.dart';
import '../../../../core/utils/obd_parser.dart';
import '../datasources/dtc_local_data_source.dart';
import '../models/dtc_model.dart';
import '../../../connection/presentation/providers/connection_provider.dart';

final dtcRepositoryProvider = Provider<DtcRepository>((ref) {
  return DtcRepositoryImpl(
    ref.watch(activeConnectionServiceProvider),
    DtcLocalDataSource(),
  );
});

abstract class DtcRepository {
  Future<List<DtcModel>> getStoredDtcs();
  Future<void> clearDtcs();
  Future<List<DtcModel>> getAllDtcsFromDatabase();
}

class DtcRepositoryImpl implements DtcRepository {
  final ObdConnectionService? _socketService;
  final DtcLocalDataSource _localDataSource;
  StreamSubscription? _dataSubscription;

  // Cache the database
  List<DtcModel> _dtcDatabase = [];

  DtcRepositoryImpl(this._socketService, this._localDataSource);

  Future<void> _ensureDatabaseLoaded() async {
    if (_dtcDatabase.isEmpty) {
      _dtcDatabase = await _localDataSource.loadDtcDatabase();
    }
  }

  @override
  Future<List<DtcModel>> getAllDtcsFromDatabase() async {
    await _ensureDatabaseLoaded();
    return _dtcDatabase;
  }

  @override
  Future<List<DtcModel>> getStoredDtcs() async {
    await _ensureDatabaseLoaded();

    if (!(_socketService?.isConnected ?? false)) {
      return [];
    }

    try {
      final completer = Completer<List<String>>();
      final buffer = StringBuffer();

      _dataSubscription?.cancel();
      _dataSubscription = _socketService?.dataStream.listen((bytes) {
        final response = String.fromCharCodes(bytes);
        buffer.write(response);
        if (response.contains('>')) {
          completer.complete(ObdDataParser.parseDTCs(buffer.toString()));
          _dataSubscription?.cancel();
        }
      });

      _socketService?.sendCommand(ObdCommandService.modeDtc);

      final codes = await completer.future.timeout(const Duration(seconds: 3));

      return _dtcDatabase
          .where((dtc) => codes.contains(dtc.code))
          .toList();
    } catch (e) {
      logger.e('Error fetching DTCs', error: e);
      return [];
    }
  }

  @override
  Future<void> clearDtcs() async {
    if (!(_socketService?.isConnected ?? false)) return;
    _socketService?.sendCommand(ObdCommandService.modeClearDtc);
    logger.i('Sent Clear DTC command');
  }
}
