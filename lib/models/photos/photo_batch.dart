import 'package:remem_me/models/photos/photos.dart';

class PhotoBatch {
  final List<Photo> photos;
  final int totalPages;
  final int total;

  const PhotoBatch(
      {this.photos = const <Photo>[], this.totalPages = 0, this.total = 0});
}
