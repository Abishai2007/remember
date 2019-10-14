import 'package:remem_me/dao/collection_dao.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/repository/repository.dart';

/// Proxy bridge between different data sources
class CollectionRepository extends Repository<Collection> {
  CollectionRepository._constructor();
  static final CollectionRepository _instance = CollectionRepository._constructor();
  static CollectionRepository get instance => _instance;
  final CollectionDao dao = CollectionDao();
}
