import 'package:remem_me/dao/label_dao.dart';
import 'package:remem_me/model/label.dart';
import 'package:remem_me/repository/repository.dart';

/// Proxy bridge between different data sources
class LabelRepository extends Repository<Label> {
  LabelRepository._constructor();
  static final LabelRepository _instance = LabelRepository._constructor();
  static LabelRepository get instance => _instance;
  final LabelDao dao = LabelDao();

  Function(int) get list => dao.getLabels;

  Function(int) get listWithSize => dao.getLabelsWithSize;

  Function(int) get labelsOfVerse => dao.getLabelsOfVerse;

  Function(List<int>, int) get attachLabel => dao.attachLabel;

  Function(List<int>, int) get removeLabel => dao.removeLabel;

  Function(List<int>, int) get eachHasLabel => dao.eachHasLabel;

  Function(List<int>) get selectedLabels => dao.selectedLabels;
}

