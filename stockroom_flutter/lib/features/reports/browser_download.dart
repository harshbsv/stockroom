import 'dart:js_interop';
import 'package:web/web.dart' as web;

void downloadCsv(String filename, String csv) {
  final blob = web.Blob(
    [csv.toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  try {
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = filename;
    link.click();
  } finally {
    // Give the browser time to start reading the object URL.
    Future<void>.delayed(
      const Duration(seconds: 30),
      () => web.URL.revokeObjectURL(url),
    );
  }
}
