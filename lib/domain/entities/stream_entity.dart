class LiveStreamEntity {
  final int? id;
  final int serverId;
  final int categoryId;
  final String streamId;
  final String name;
  final String? streamIcon;
  final String? epgChannelId;
  final String? added;

  LiveStreamEntity({
    this.id,
    required this.serverId,
    required this.categoryId,
    required this.streamId,
    required this.name,
    this.streamIcon,
    this.epgChannelId,
    this.added,
  });
}

class VodStreamEntity {
  final int? id;
  final int serverId;
  final int categoryId;
  final String streamId;
  final String name;
  final String? streamIcon;
  final String? containerExtension;
  final String? rating;
  final String? year;
  final String? duration;

  VodStreamEntity({
    this.id,
    required this.serverId,
    required this.categoryId,
    required this.streamId,
    required this.name,
    this.streamIcon,
    this.containerExtension,
    this.rating,
    this.year,
    this.duration,
  });
}

class SeriesEntity {
  final int? id;
  final int serverId;
  final int categoryId;
  final String seriesId;
  final String name;
  final String? cover;
  final String? plot;
  final String? cast;
  final String? releaseDate;
  final String? rating;

  SeriesEntity({
    this.id,
    required this.serverId,
    required this.categoryId,
    required this.seriesId,
    required this.name,
    this.cover,
    this.plot,
    this.cast,
    this.releaseDate,
    this.rating,
  });
}

