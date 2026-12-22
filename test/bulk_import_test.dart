import 'dart:convert';

import 'package:excel/excel.dart' as xl;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:eswari_connects/data/admin_api.dart';
import 'package:eswari_connects/data/bulk_import.dart';

void main() {
  group('parseCsv', () {
    test('reads quoted commas, doubled quotes, CRLF, and a BOM', () {
      final rows = parseCsv('\uFEFFname,phone\r\n"Rao, K","98 765"\r\n"Say ""hi""",1\n');
      expect(rows, [
        ['name', 'phone'],
        ['Rao, K', '98 765'],
        ['Say "hi"', '1'],
      ]);
    });

    test('keeps a last row without a line break', () {
      expect(parseCsv('a,b\n1,2'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
    });
  });

  test('prepareImport keeps the sheet row number of each ready row', () {
    final preview = prepareImport(
      groupCallImport,
      parseCsv('phone,name\n9000000001,A\n,B\n9000000003,C\n'),
    );
    expect(preview.lines, [2, 4]);
    expect(preview.problems.single, startsWith('Row 3:'));
  });

  test('importCsv rewrites checked rows under the API keys', () {
    final preview = prepareImport(
      groupCallImport,
      parseCsv('Phone Number,Name\n9000012321,"Rao, K"\n'),
    );
    final csv = parseCsv(utf8.decode(importCsv(groupCallImport, preview.rows)));
    expect(csv, [
      ['phone', 'name'],
      ['9000012321', 'Rao, K'],
    ]);
  });

  group('importDate', () {
    test('accepts ISO, day-first, and Excel serial days', () {
      expect(importDate('2026-03-05'), '2026-03-05');
      expect(importDate('2026-03-05T10:00:00Z'), '2026-03-05');
      expect(importDate('05/03/2026'), '2026-03-05');
      expect(importDate('5-3-2026'), '2026-03-05');
      expect(importDate('46086'), '2026-03-05');
    });

    test('rejects impossible days and words', () {
      expect(importDate('31/02/2026'), isNull);
      expect(importDate('tomorrow'), isNull);
    });
  });

  group('prepareImport', () {
    test('matches readable headers and converts values', () {
      final preview = prepareImport(groupLeadImport, [
        ['Full Name', 'Phone Number', 'BHK', 'Min Budget', 'Status', 'Lead Source', 'Follow-up Date', 'Colour'],
        ['Asha', '9876543210', '3 BHK', '45,00,000', 'Not Interested', 'Phone Call', '05/03/2026', 'blue'],
      ]);
      expect(preview.ignoredHeaders, ['Colour']);
      expect(preview.problems, isEmpty);
      expect(preview.rows.single, {
        'name': 'Asha',
        'phone': '9876543210',
        'bhk_requirement': '3',
        'budget_min': 4500000,
        'status': 'not_interested',
        'source': 'call',
        'follow_up_date': '2026-03-05',
      });
    });

    test('leaves out rows with an empty required cell or a bad value', () {
      final preview = prepareImport(capitalLoanImport, [
        ['Applicant', 'Phone', 'Amount', 'Tenure'],
        ['Ravi', '99', '100000', '12'],
        ['', '98', '1', '1'],
        ['Mani', '97', 'lots', '1'],
        ['', '', '', ''],
      ]);
      expect(preview.totalRows, 3);
      expect(preview.rows, [
        {'applicant_name': 'Ravi', 'phone': '99', 'loan_amount': 100000, 'tenure_months': 12},
      ]);
      expect(preview.problems, [
        'Row 3: Applicant name is empty.',
        'Row 4: Loan amount “lots” is not a number.',
      ]);
    });

    test('names every missing required column', () {
      expect(
        () => prepareImport(groupLeadImport, [
          ['email'],
          ['a@b.c'],
        ]),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            'The first row needs a column for Name and Phone.',
          ),
        ),
      );
    });

    test('a header row alone is not importable', () {
      expect(
        () => prepareImport(aseCallImport, [
          ['phone'],
        ]),
        throwsA(isA<FormatException>()),
      );
    });

    test('drops the .0 Excel adds to numeric phones', () {
      final preview = prepareImport(aseCallImport, [
        ['name', 'phone', 'call status'],
        ['Ravi', '9876543210.0', 'Busy'],
      ]);
      expect(preview.rows.single, {'name': 'Ravi', 'phone': '9876543210', 'call_status': 'busy'});
    });

    test('a value outside the server choices is left out', () {
      final preview = prepareImport(capitalLoanImport, [
        ['Applicant Name', 'Phone', 'Loan Type'],
        ['Ravi', '99', 'Boat'],
      ]);
      expect(preview.rows, isEmpty);
      expect(preview.problems.single, startsWith('Row 2: Loan type “Boat” is not one of personal,'));
    });
  });

  group('website templates', () {
    test('ASE calls', () {
      final preview = prepareImport(aseCallImport, [
        ['Name*', 'Phone*', 'Email', 'Company Name', 'Services', 'Notes', 'Scheduled Date'],
        [
          'Rahul Kumar',
          '9876543210',
          'rahul@gmail.com',
          'TechCorp',
          'seo, social_media, web_design, Drone shoots',
          'Interested in SEO package',
          '2026-06-15',
        ],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows.single, {
        'name': 'Rahul Kumar',
        'phone': '9876543210',
        'email': 'rahul@gmail.com',
        'company_name': 'TechCorp',
        'service_interests': ['seo', 'social_media', 'web_design', 'custom'],
        'custom_services': 'Drone shoots',
        'notes': 'Interested in SEO package',
        'scheduled_date': '2026-06-15',
      });
    });

    test('ASE leads', () {
      final preview = prepareImport(aseLeadImport, [
        [
          'Company Name',
          'Contact Person',
          'Email',
          'Phone',
          'Website',
          'Industry',
          'Services',
          'Budget',
          'Status',
          'Priority',
          'Marketing Goals',
          'Notes',
        ],
        [
          'Example Corp',
          'John Doe',
          'john@example.com',
          '9876543210',
          'example.com',
          'Retail & E-commerce',
          'SEO, Social Media Marketing',
          '50000',
          'new',
          'medium',
          'Increase brand awareness',
          'Interested in monthly retainer',
        ],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows.single, {
        'company_name': 'Example Corp',
        'contact_person': 'John Doe',
        'email': 'john@example.com',
        'phone': '9876543210',
        'website': 'https://example.com',
        'industry': 'retail',
        'service_interests': ['seo', 'social_media'],
        'budget_amount': '50000',
        'status': 'new',
        'priority': 'medium',
        'marketing_goals': 'Increase brand awareness',
        'notes': 'Interested in monthly retainer',
      });
    });

    test('Eswari Group calls', () {
      final preview = prepareImport(groupCallImport, [
        ['Phone Number', 'Name'],
        ['+1234567890', 'John Doe'],
        ['+1122334455', ''],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows, [
        {'phone': '+1234567890', 'name': 'John Doe'},
        {'phone': '+1122334455'},
      ]);
    });

    test('Eswari Group leads, where the sample status is not a server status', () {
      final preview = prepareImport(groupLeadImport, [
        [
          'Name *',
          'Phone *',
          'Email',
          'Address',
          'Requirement Type (villa/apartment/house/plot)',
          'BHK (1/2/3/4/5+)',
          'Budget Min',
          'Budget Max',
          'Preferred Location',
          'Source (call/walk_in/website/referral)',
          'Status (new/contacted/qualified)',
          'Follow-up Date (YYYY-MM-DD)',
          'Description',
        ],
        [
          'John Doe',
          '9876543210',
          'john@example.com',
          '123 Main St',
          'apartment',
          '3',
          '5000000',
          '8000000',
          'Downtown',
          'website',
          'new',
          '',
          'Looking for 3BHK apartment',
        ],
        [
          'Jane Smith',
          '9123456789',
          'jane@example.com',
          '456 Oak Ave',
          'villa',
          '4',
          '10000000',
          '15000000',
          'Suburbs',
          'referral',
          'contacted',
          '2024-02-15',
          'Family looking for villa',
        ],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows.single, {
        'name': 'John Doe',
        'phone': '9876543210',
        'email': 'john@example.com',
        'address': '123 Main St',
        'requirement_type': 'apartment',
        'bhk_requirement': '3',
        'budget_min': 5000000,
        'budget_max': 8000000,
        'preferred_location': 'Downtown',
        'source': 'website',
        'status': 'new',
        'description': 'Looking for 3BHK apartment',
      });
      expect(preview.problems.single, startsWith('Row 3: Status “contacted” is not one of new,'));
    });

    test('Eswari Group tasks, with a project named instead of numbered', () {
      final preview = prepareImport(
        groupTaskImport,
        [
          [
            'Lead Name *',
            'Lead Phone *',
            'Lead Email',
            'Requirement Type (villa/apartment/house/plot)',
            'BHK (1/2/3/4/5+)',
            'Project ID *',
            'Status (in_progress/site_visit/family_visit)',
            'Next Action Date (YYYY-MM-DD)',
            'Notes',
          ],
          [
            'John Doe',
            '9876543210',
            'john@example.com',
            'apartment',
            '3',
            'Skyline Towers',
            'in_progress',
            '2024-02-15',
            'Initial contact made',
          ],
          ['Jane Smith', '9123456789', '', 'villa', '4', '12', 'site_visit', '', ''],
          ['Ravi', '9000000000', '', '', '', 'project-9', '', '', ''],
        ],
        lookups: {
          'project_id': {importKey('Skyline Towers'): 7},
        },
      );
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows, [
        {
          'title': 'John Doe',
          'lead_phone': '9876543210',
          'lead_email': 'john@example.com',
          'requirement_type': 'apartment',
          'bhk_requirement': '3',
          'project_id': 7,
          'status': 'in_progress',
          'due_date': '2024-02-15',
          'description': 'Initial contact made',
        },
        {
          'title': 'Jane Smith',
          'lead_phone': '9123456789',
          'requirement_type': 'villa',
          'bhk_requirement': '4',
          'project_id': 12,
          'status': 'site_visit',
        },
      ]);
      expect(preview.problems, [
        'Row 4: Project ID “project-9” is not a number or a known name.',
      ]);
    });

    test('Eswari Capital calls', () {
      final preview = prepareImport(capitalCallImport, [
        ['Name', 'Phone', 'Email', 'Company', 'Call Status', 'Interested In', 'Notes'],
        ['John Doe', '9876543210', 'john@example.com', 'ABC Pvt Ltd', 'pending', 'loan', 'Sample note'],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows.single, {
        'name': 'John Doe',
        'phone': '9876543210',
        'email': 'john@example.com',
        'company_name': 'ABC Pvt Ltd',
        'call_status': 'pending',
        'interest': 'loan',
        'notes': 'Sample note',
      });
    });

    test('Eswari Capital loans', () {
      final preview = prepareImport(capitalLoanImport, [
        [
          'Applicant Name',
          'Phone',
          'Email',
          'Address',
          'Loan Type',
          'Loan Amount',
          'Tenure (Months)',
          'Interest Rate',
          'Bank Name',
          'Notes',
        ],
        [
          'John Doe',
          '9876543210',
          'john@example.com',
          '123 Main St',
          'Personal',
          '500000',
          '36',
          '10.5',
          'SBI',
          'Sample note',
        ],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows.single, {
        'applicant_name': 'John Doe',
        'phone': '9876543210',
        'email': 'john@example.com',
        'address': '123 Main St',
        'loan_type': 'personal',
        'loan_amount': 500000,
        'tenure_months': 36,
        'interest_rate': 10.5,
        'bank_name': 'SBI',
        'notes': 'Sample note',
      });
    });

    test('Eswari Capital services', () {
      final preview = prepareImport(capitalServiceImport, [
        [
          'Client Name',
          'Phone',
          'Email',
          'Business',
          'City/State',
          'Service Type',
          'PAN Number',
          'Aadhaar Number',
          'Financial Year',
          'Service Fee',
          'Notes',
        ],
        [
          'Jane Doe',
          '9876543210',
          'jane@example.com',
          'ABC Traders',
          'Chennai, TN',
          'GST Registration',
          'ABCDE1234F',
          '123456789012',
          '2024-25',
          '2000',
          'Sample note',
        ],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      expect(preview.rows.single, {
        'client_name': 'Jane Doe',
        'phone': '9876543210',
        'email': 'jane@example.com',
        'business_name': 'ABC Traders',
        'city_state': 'Chennai, TN',
        'service_type': 'gst_registration',
        'pan_number': 'ABCDE1234F',
        'aadhaar_number': '123456789012',
        'financial_year': '2024-25',
        'service_fee': 2000,
        'notes': 'Sample note',
      });
    });

    test('Eswari Capital tasks keep the due time', () {
      final preview = prepareImport(capitalTaskImport, [
        ['Title', 'Description', 'Status', 'Priority', 'Due Date'],
        ['Follow up with client', 'Call and confirm documents', 'in progress', 'medium', '2025-06-01 10:00'],
      ]);
      expect(preview.ignoredHeaders, isEmpty);
      final row = preview.rows.single;
      expect(row['title'], 'Follow up with client');
      expect(row['description'], 'Call and confirm documents');
      expect(row['status'], 'in_progress');
      expect(row['priority'], 'medium');
      expect(row['due_date'], matches(RegExp(r'^2025-06-01T10:00:00[+-]\d\d:\d\d$')));
    });
  });

  test('readSheet reads the first filled sheet of an xlsx file', () {
    final book = xl.Excel.createExcel();
    final sheet = book[book.getDefaultSheet()!];
    sheet.appendRow([xl.TextCellValue('phone'), xl.TextCellValue('due date')]);
    sheet.appendRow([
      xl.DoubleCellValue(9876543210),
      xl.DateCellValue(year: 2026, month: 3, day: 5),
    ]);
    final bytes = book.encode()!;
    expect(readSheet(bytes, 'Leads.XLSX'), [
      ['phone', 'due date'],
      ['9876543210', '2026-03-05'],
    ]);
  });

  test('readSheet refuses other file types', () {
    expect(() => readSheet(const [1, 2], 'leads.xls'), throwsA(isA<FormatException>()));
  });

  group('ImportResult.fromResponse', () {
    test('reads the ASE bulk_import reply', () {
      final result = ImportResult.fromResponse({
        'imported': 4,
        'duplicates': 2,
        'skipped': 1,
        'errors': [
          {'row': 3, 'phone': '99', 'error': 'Already added', 'assigned_to': 'Kiran'},
          'Row 5 has no phone',
        ],
      });
      expect(result.imported, 4);
      expect(result.duplicates, 2);
      expect(result.skipped, 1);
      expect(result.errors, ['Row 3 · 99: Already added (Kiran)', 'Row 5 has no phone']);
    });

    test('reads the Eswari Group file import summary', () {
      final result = ImportResult.fromResponse({
        'success': true,
        'summary': {
          'total_rows': 100,
          'success_count': 95,
          'duplicate_count': 3,
          'error_count': 2,
          'errors': [
            {'row': 5, 'phone': '123', 'name': 'John', 'error': 'Invalid phone format'},
          ],
        },
      });
      expect(result.imported, 95);
      expect(result.duplicates, 3);
      expect(result.errors, ['Row 5 · 123: Invalid phone format']);
    });

    test('an empty reply has no count', () {
      expect(ImportResult.fromResponse(null).imported, isNull);
    });
  });

  group('AdminApi imports', () {
    test('groupLeadIdForPhone takes the lead with the same last ten digits', () async {
      final client = _Recorder(
        jsonEncode({
          'results': [
            {'id': 7, 'phone': '9000012331 0'},
            {'id': 8, 'phone': '+91 90000 12331'},
          ],
        }),
      );
      final id = await AdminApi(client: client).groupLeadIdForPhone(
        access: 'token',
        phone: '9000012331',
      );
      expect(id, 8);
      expect(
        client.requests.single.url.toString(),
        'https://eswariconnects.com/api/leads/?company=1&search=9000012331',
      );
    });

    test('importRows posts JSON and returns the reply', () async {
      final client = _Recorder(jsonEncode({'imported': 1, 'errors': []}));
      final reply = await AdminApi(client: client).importRows(
        access: 'token',
        path: '/leads/bulk_import/',
        body: {
          'leads': [
            {'name': 'Asha', 'phone': '1'},
          ],
        },
      );
      expect(reply, {'imported': 1, 'errors': []});
      final request = client.requests.single as http.Request;
      expect(request.url.toString(), 'https://eswariconnects.com/api/leads/bulk_import/');
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(request.body), {
        'leads': [
          {'name': 'Asha', 'phone': '1'},
        ],
      });
    });

    test('importFile sends the file and form fields as multipart', () async {
      final client = _Recorder(jsonEncode({'summary': {'success_count': 2}}));
      await AdminApi(client: client).importFile(
        access: 'token',
        path: '/customers/import/',
        field: 'file',
        bytes: utf8.encode('phone,name\n1,A\n'),
        filename: 'calls.csv',
        fields: const {'import_type': 'csv', 'company': '1'},
      );
      final request = client.requests.single as http.MultipartRequest;
      expect(request.url.path, '/api/customers/import/');
      expect(request.fields, {'import_type': 'csv', 'company': '1'});
      expect(request.files.single.field, 'file');
      expect(request.files.single.filename, 'calls.csv');
      expect(request.files.single.contentType.mimeType, 'text/csv');
    });

    test('a rejected import shows the server message', () {
      final api = AdminApi(
        client: _Recorder(jsonEncode({'error': 'No file uploaded'}), status: 400),
      );
      expect(
        api.importFile(
          access: 'token',
          path: '/ase-leads/bulk-upload/',
          field: 'file',
          bytes: const [1],
          filename: 'leads.xlsx',
        ),
        throwsA(
          isA<AdminApiException>().having(
            (error) => error.message,
            'message',
            'No file uploaded',
          ),
        ),
      );
    });
  });
}

class _Recorder extends http.BaseClient {
  _Recorder(this.body, {this.status = 200});

  final String body;
  final int status;
  final requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    if (request is http.MultipartRequest) await request.finalize().drain<void>();
    return http.StreamedResponse(
      http.ByteStream.fromBytes(utf8.encode(body)),
      status,
      headers: const {'content-type': 'application/json'},
      request: request,
    );
  }
}
