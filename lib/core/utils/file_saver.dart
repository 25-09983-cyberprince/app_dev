import 'file_saver_stub.dart'
    if (dart.library.html) 'file_saver_web.dart';

void downloadCsvFile(String content, String filename) {
  saveFileWeb(content, filename);
}
