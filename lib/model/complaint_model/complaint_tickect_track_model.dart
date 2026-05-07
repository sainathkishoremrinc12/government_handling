class ComplaintTrackingModel {
  final String id;
  final String username;
  final String dateTime;
  final String tokenId;
  final String status;
  final List<Track> track;

  ComplaintTrackingModel({
    required this.id,
    required this.username,
    required this.dateTime,
    required this.tokenId,
    required this.status,
    required this.track,
  });

  factory ComplaintTrackingModel.fromJson(Map<String, dynamic> json) {
    return ComplaintTrackingModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      dateTime: json['date_time'] ?? '',
      tokenId: json['token_id'] ?? '',
      status: json['status'] ?? '',
      track:
          (json['track'] as List<dynamic>?)
              ?.map((e) => Track.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class Track {
  final String trackDate;
  final String trackStatus;
  final String trackResponse;
  final String trackLink;

  Track({
    required this.trackDate,
    required this.trackStatus,
    required this.trackResponse,
    required this.trackLink,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      trackDate: json['track_date'] ?? '',
      trackStatus: json['track_status'] ?? '',
      trackResponse: json['track_response'] ?? '',
      trackLink: json['track_link'] ?? '',
    );
  }
}
