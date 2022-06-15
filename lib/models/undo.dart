import 'package:repository/repository.dart';

enum Undo { created, updated, deleted }

class Undoable<T extends Entity> {
  final Undo undo;
  final List<T> before;
  final List<T> after;

  Undoable(this.undo, {this.before = const [], this.after = const []});
}