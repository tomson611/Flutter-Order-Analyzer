// Web implementation for file export
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

Future<void> exportToJsonFile(Map<String, dynamic> jsonData) async {
  final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
  final bytes = utf8.encode(jsonString);
  final blob = web.Blob([bytes.toJS].toJS);
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = 'order_analysis_${DateTime.now().millisecondsSinceEpoch}.json';
  anchor.click();
  web.URL.revokeObjectURL(url);
}
