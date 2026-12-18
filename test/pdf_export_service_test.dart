import 'package:flutter_test/flutter_test.dart';
import 'package:assignment_tracker/services/pdf_export_service.dart';

void main() {
  group('PdfExportService (CR-002, FR-12)', () {
    test('UT-09 builds one row per task with correct columns', () {
      final rows = PdfExportService.buildRows([
        {
          'title': 'SCM Assignment',
          'subject': 'DEQ3093',
          'type': 'Assignment',
          'dueDate': DateTime(2026, 12, 11),
          'isCompleted': false,
        },
      ]);
      expect(rows.length, 1);
      expect(rows.first,
          ['SCM Assignment', 'DEQ3093', 'Assignment', '11/12/2026', 'Pending']);
    });

    test('UT-10 replaces missing fields with a dash', () {
      final rows = PdfExportService.buildRows([
        {'title': 'Lab Report'},
      ]);
      expect(rows.first, ['Lab Report', '-', '-', '-', 'Pending']);
    });

    test('UT-11 formats ISO date string as dd/mm/yyyy', () {
      expect(PdfExportService.formatDate('2026-01-05'), '05/01/2026');
    });
  });
}
