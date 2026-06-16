import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class _WebCsvDownloader {
  static void download(String filename, String csv) {
    // Not used on mobile
  }
}

class _MobileCsvSharer {
  static Future<void> share(String filename, String csv) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(utf8.encode(csv));
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: filename,
    );
  }
}
