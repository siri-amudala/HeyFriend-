import 'dart:typed_data';
import 'blob_url_creator_stub.dart'
    if (dart.library.html) 'blob_url_creator_web.dart'
    as impl;

class BlobUrlCreator {
  static String createBlobUrl(Uint8List bytes, String mimeType) {
    return impl.createBlobUrl(bytes, mimeType);
  }
}
