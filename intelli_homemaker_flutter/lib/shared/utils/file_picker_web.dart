// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

/// Web implementation using standard HTML file input.
Future<Uint8List?> pickImageFromDevice() async {
  final uploadInput = html.FileUploadInputElement()..accept = 'image/*';
  uploadInput.click();

  final completer = Completer<Uint8List?>();
  uploadInput.onChange.listen((event) {
    final files = uploadInput.files;
    if (files == null || files.isEmpty) {
      completer.complete(null);
      return;
    }
    final reader = html.FileReader();
    reader.onLoadEnd.listen((e) {
      final result = reader.result;
      if (result is Uint8List) {
        completer.complete(result);
      } else if (result is List<int>) {
        completer.complete(Uint8List.fromList(result));
      } else {
        completer.complete(null);
      }
    });
    reader.onError.listen((_) => completer.complete(null));
    reader.readAsArrayBuffer(files.first);
  });

  return completer.future;
}
