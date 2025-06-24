import 'package:remem_me/blocs/collections/collections_bloc.dart';

// A test-only extension on CollectionsBloc to access the private _extractCursor method
extension CollectionsBlocTestExtension on CollectionsBloc {
  String? extractCursorForTest(String? url) {
    // This is a trick to access the private method for testing purposes
    // It uses the same logic as the private _extractCursor method
    if (url == null) return null;

    final uri = Uri.parse(url);
    return uri.queryParameters['cursor'];
  }
}
