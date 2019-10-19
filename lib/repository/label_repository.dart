import 'package:remem_me/dao/label_dao.dart';
import 'package:remem_me/model/label.dart';
import 'package:remem_me/repository/repository.dart';

/// Proxy bridge between different data sources
class LabelRepository extends Repository<Label> {
  LabelRepository._constructor();
  static final LabelRepository _instance = LabelRepository._constructor();
  static LabelRepository get instance => _instance;
  final LabelDao dao = LabelDao();

  Future<List<Label>> list(int collectionId) => dao.getLabels(collectionId);
}
