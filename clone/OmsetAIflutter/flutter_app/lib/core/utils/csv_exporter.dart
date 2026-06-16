import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:universal_html/html.dart' as html;
import '../../core/theme/colors.dart';

class CsvExporter {
  /// Export data as CSV.
  /// Web  → triggers browser download.
  /// Mobile → shares via share_plus.
  static Future<void> export({
    required BuildContext context,
    required String filename,
    required List<String> headers,
    required List<List<String>> rows,
  }) async {
    final csv = _buildCsv(headers, rows);

    try {
      if (kIsWeb) {
        _downloadWeb(filename, csv);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File "$filename" berhasil diunduh'),
              backgroundColor: AppColors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        await _shareMobile(context, filename, csv);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export gagal: $e')),
        );
      }
    }
  }

  // ── CSV builder ────────────────────────────────────────────────────────────

  static String _buildCsv(List<String> headers, List<List<String>> rows) {
    final buf = StringBuffer();
    buf.write('\uFEFF'); // UTF-8 BOM – makes Excel happy
    buf.writeln(headers.map(_escape).join(','));
    for (final row in rows) {
      buf.writeln(row.map(_escape).join(','));
    }
    return buf.toString();
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('\n') || value.contains('"')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  // ── Web download ───────────────────────────────────────────────────────────

  static void _downloadWeb(String filename, String csv) {
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  // ── Mobile share ───────────────────────────────────────────────────────────

  static Future<void> _shareMobile(
      BuildContext context, String filename, String csv) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(utf8.encode(csv));
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: filename,
    );
  }
}
