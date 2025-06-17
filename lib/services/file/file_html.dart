import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart';

class FileWriter {
  Future<bool> write(String text, String name) {
    // Encode the content
    List<int> bytes = utf8.encode(text);
    final uint8List = Uint8List.fromList(bytes);

    // Create a blob from the Uint8List
    final array = <JSAny>[uint8List.toJS];
    final blobParts = array.toJS;
    final options = BlobPropertyBag();
    final blob = Blob(blobParts, options);

    // Generate a URL for the blob
    final url = URL.createObjectURL(blob);

    // Create a download link
    final anchor = document.createElement('a') as HTMLAnchorElement;
    anchor.href = url;
    anchor.download = name;
    anchor.style.display = 'none';

    // Add to the DOM and trigger download
    document.body!.appendChild(anchor);
    anchor.click();

    // Clean up
    document.body!.removeChild(anchor);
    URL.revokeObjectURL(url);
    return Future.value(true);
  }
}
