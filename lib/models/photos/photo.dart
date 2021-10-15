class Photo {
  final String color;
  final String small;
  final String regular;
  final String download;
  final String author;
  final String profile;

  Photo(this.color, this.small, this.regular, this.download, this.author, this.profile);

  static Photo fromJson(Map<String, dynamic> json) {
    return Photo(
      json['color'] as String,
      json['urls']['small'] as String,
      json['urls']['regular'] as String,
      json['links']['download_location'] as String,
      json['user']['name'] as String,
      json['user']['links']['html'] as String,
    );
  }
}