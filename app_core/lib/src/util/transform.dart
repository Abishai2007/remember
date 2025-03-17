class TransformArgs<T, R> {
  final Iterable<T> items;
  final bool Function(T)? where;
  final R Function(T)? map;

  TransformArgs({required this.items, this.where, this.map});
}


Iterable<R> transform<T, R>(TransformArgs<T, R> args) {
  Iterable<T> items = args.items;
  if (args.where != null) {
    items = args.items.where(args.where!);
  }
  Iterable<R> result;
  if (args.map != null) {
    result = items.map(args.map!);
  } else {
    result = items as Iterable<R>;
  }
  return result;
}
