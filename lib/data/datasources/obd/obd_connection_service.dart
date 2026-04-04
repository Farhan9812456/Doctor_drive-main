import 'dart:async';
import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';

abstract class ObdConnectionService {
  Stream<List<int>> get dataStream;
  bool get isConnected;

  Future<Either<Failure, Unit>> connect(String address, [int port = 35000]);
  void sendCommand(String command);
  void disconnect();
  void dispose();
}
