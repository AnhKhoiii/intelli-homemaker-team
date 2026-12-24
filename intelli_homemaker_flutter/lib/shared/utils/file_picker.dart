import 'dart:typed_data';

import 'file_picker_stub.dart'
    if (dart.library.html) 'file_picker_web.dart'
    as platform;

/// Opens the platform file picker to choose an image file (PNG/JPEG/WebP).
Future<Uint8List?> pickImageFile() => platform.pickImageFromDevice();
