import '../core/constants/qr_formats.dart';
import '../core/errors/app_exceptions.dart';

enum QrKind { location, room }

class ParsedQr {
  const ParsedQr({required this.kind, required this.value, required this.raw});

  final QrKind kind;
  final String value;
  final String raw;
}

class QrParserService {
  ParsedQr parse(String rawPayload) {
    final payload = rawPayload.trim();
    if (payload.isEmpty) {
      throw QrAppException('Empty QR code. Please scan a campus QR.');
    }
    if (QrFormats.isLocationPayload(payload)) {
      final nodeId = QrFormats.locationNodeId(payload);
      if (nodeId.isEmpty) {
        throw QrAppException('Malformed location QR. Expected CAMPUS:LOC:<NODE_ID>.');
      }
      return ParsedQr(kind: QrKind.location, value: nodeId, raw: payload);
    }
    if (QrFormats.isRoomPayload(payload)) {
      final roomId = QrFormats.roomId(payload);
      if (roomId.isEmpty) {
        throw QrAppException('Malformed room QR. Expected CAMPUS:ROOM:<ROOM_ID>.');
      }
      return ParsedQr(kind: QrKind.room, value: roomId, raw: payload);
    }
    throw QrAppException(
      'Invalid campus QR. Expected CAMPUS:LOC:<NODE_ID> or CAMPUS:ROOM:<ROOM_ID>.',
    );
  }
}
