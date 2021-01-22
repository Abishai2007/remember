import 'package:repository_core/repository_core.dart';

typedef OnSaveCallback<T extends Entity> = Function(T entity);

enum InputType {
  DECIMAL, INTEGER, TEXT
}


// Parent class for all edit screens
// abstract class EditScreen<T extends Entity> extends StatefulWidget {}
