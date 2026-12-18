import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// FR-12 (CR-002): Export the task list to PDF.
class PdfExportService {
  static const List<String> headers = [
    'Title',
    'Subject',
    'Type',
    'Due Date',
    'Status',
  ];

  /// Converts Firestore task maps (users/{uid}/tasks) into PDF table rows.
  static List<List<String>> buildRows(List<Map<String, dynamic>> tasks) {
    return tasks.map((t) {
      return [
        _text(t['title']),
        _text(t['subject']),
        _text(t['type']),
        formatDate(t['dueDate']),
        t['isCompleted'] == true ? 'Completed' : 'Pending',
      ];
    }).toList();
  }

  static String _text(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return '-';
    return value.toString();
  }

  /// Accepts DateTime, Firestore Timestamp, or ISO string.
  static String formatDate(dynamic value) {
    DateTime? date;
    if (value is DateTime) {
      date = value;
    } else if (value != null) {
      try {
        date = (value as dynamic).toDate() as DateTime;
      } catch (_) {
        date = DateTime.tryParse(value.toString());
      }
    }
    if (date == null) return '-';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  static Future<void> exportTasks(List<Map<String, dynamic>> tasks) async {
    final doc = pw.Document();
    final rows = buildRows(tasks);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, child: pw.Text('EduTracker: Task List')),
          pw.Text('Generated on ${formatDate(DateTime.now())}'),
          pw.SizedBox(height: 12),
          rows.isEmpty
              ? pw.Text('No tasks found.')
              : pw.TableHelper.fromTextArray(headers: headers, data: rows),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'edutracker_tasks.pdf',
    );
  }
}
