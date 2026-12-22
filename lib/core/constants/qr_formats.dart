class QrFormats {
  static const String locationPrefix = 'CAMPUS:LOC:';
  static const String roomPrefix = 'CAMPUS:ROOM:';

  static bool isLocationPayload(String payload) =>
      payload.startsWith(locationPrefix) && payload.length > locationPrefix.length;

  static bool isRoomPayload(String payload) =>
      payload.startsWith(roomPrefix) && payload.length > roomPrefix.length;

  static String locationNodeId(String payload) =>
      payload.substring(locationPrefix.length).trim();

  static String roomId(String payload) =>
      payload.substring(roomPrefix.length).trim();
}
