import 'package:flutter/widgets.dart';

Type _typeOf<T>() => T;

abstract class BlocBase {
  void dispose();
}

/// Provides the same bloc instance to its children
///
/// *To provide a subclass use*
///
///     BlocProvider<OverviewBloc>(
///       bloc: InverseBloc(),  // InverseBloc extends OverviewBloc
///       child: FlashcardPage())
///
/// *To provide the same instance to one child only, pass it as a parameter*
///
///     FlashcardPage(bloc);
/// *(Passing it in BlocProvider calls dispose() when the child is destroyed)*
class BlocProvider<T extends BlocBase> extends StatefulWidget {
  BlocProvider({
    Key key,
    @required this.child,
    @required this.bloc,
  }) : super(key: key);

  final Widget child;
  final T bloc;

  @override
  _BlockProviderState<T> createState() => _BlockProviderState<T>();

  static T of<T extends BlocBase>(BuildContext ctx) {
    final type = _typeOf<_BlocProviderInherited<T>>();
    _BlocProviderInherited<T> provider =
        ctx.ancestorInheritedElementForWidgetOfExactType(type).widget;
    return provider.bloc;
  }
}

class _BlockProviderState<T extends BlocBase> extends State<BlocProvider<T>> {
  @override
  void dispose() {
    widget.bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx) {
    return Container(
      child: _BlocProviderInherited<T>(
        child: widget.child,
        bloc: widget.bloc,
      ),
    );
  }
}

class _BlocProviderInherited<T> extends InheritedWidget {
  _BlocProviderInherited({
    Key key,
    @required Widget child,
    @required this.bloc,
  }) : super(key: key, child: child);

  final T bloc;

  @override
  bool updateShouldNotify(_BlocProviderInherited oldWidget) => false;
}