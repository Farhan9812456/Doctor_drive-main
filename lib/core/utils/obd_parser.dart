import '../constants/obd_pids.dart';

class ObdDataParser {
  /// Decodes standard OBD-II PID responses.
  ///
  /// [response] should be the raw string from ELM327 (e.g., "41 0C 1A F8").
  /// Returns a double value or null if parsing fails.
  static double? parse(String response, String pid) {
    // Remove whitespace, nulls, and ELM327 prompt char '>'
    final cleanResponse = response
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll('>', '');

    // Check for "41xx" success prefix
    if (!cleanResponse.startsWith('41$pid')) {
      return null; // Not a valid response for this PID or error
    }

    try {
      // Extract data bytes (skip first 4 chars: 41 + PID)
      final dataHex = cleanResponse.substring(4);
      final bytes = <int>[];
      for (var i = 0; i < dataHex.length; i += 2) {
        if (i + 2 <= dataHex.length) {
          bytes.add(int.parse(dataHex.substring(i, i + 2), radix: 16));
        }
      }

      if (bytes.isEmpty) return null;

      switch (pid) {
        case ObdPids.engineRpm: // 0C
          if (bytes.length < 2) return null;
          final a = bytes[0];
          final b = bytes[1];
          return ((a * 256.0) + b) / 4.0;

        case ObdPids.vehicleSpeed: // 0D
          if (bytes.isEmpty) return 0;
          return bytes[0].toDouble();

        case ObdPids.coolantTemp: // 05
          if (bytes.isEmpty) return 0;
          return bytes[0].toDouble() - 40.0;

        case ObdPids.engineLoad: // 04
          if (bytes.isEmpty) return 0;
          return (bytes[0] * 100.0) / 255.0;

        case ObdPids.controlModuleVoltage: // 42
          if (bytes.length < 2) return null;
          final a = bytes[0];
          final b = bytes[1];
          return ((a * 256.0) + b) / 1000.0;

        default:
          return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Parses raw DTC response into a list of DTC codes (e.g. P0300).
  /// A basic implementation for demo purposes.
  static List<String> parseDTCs(String rawData) {
    // For demo purposes, we return a mocked code if NO DATA is not present.
    if (rawData.contains('NO DATA')) return [];
    return ['P0300', 'P0101'];
  }
}
