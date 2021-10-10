class Photo {
  final String color;
  final String thumb;
  final String regular;
  final String author;
  final String profile;

  Photo(this.color, this.thumb, this.regular, this.author, this.profile);

  static Photo fromJson(Map<String, dynamic> json) {
    return Photo(
      json['color'] as String,
      json['urls']['thumb'] as String,
      json['urls']['regular'] as String,
      json['user']['name'] as String,
      json['user']['links']['self'] as String,
    );
  }
}