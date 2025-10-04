import 'dart:io';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:expence_app/controllars/TransactionControllar.dart';
import 'package:expence_app/models/Transactionmodels.dart';

Future<void> exportTransactionsToPdf(List<TransactionModel> list) async {
  final c = Get.find<TransactionController>();
  final pdf = pw.Document();

  // earning summary
  double dayEarning = c.getDayEarning();
  double weekEarning = c.getWeekEarning();
  double monthEarning = c.getMonthEarning();

  // filter transactions
  final now = DateTime.now();
  final dayTransactions = list.where((t) =>
      t.date.year == now.year &&
      t.date.month == now.month &&
      t.date.day == now.day).toList();

  final weekStart = now.subtract(Duration(days: now.weekday - 1));
  final weekEnd = weekStart.add(const Duration(days: 6));
  final weekTransactions = list.where((t) =>
      t.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
      t.date.isBefore(weekEnd.add(const Duration(days: 1)))).toList();

  final monthTransactions = list.where((t) =>
      t.date.year == now.year && t.date.month == now.month).toList();

  // helper: table builder
  pw.Widget buildTable(String title, List<TransactionModel> txns) {
    if (txns.isEmpty) {
      return pw.Text("No $title transactions found",
          style: pw.TextStyle(fontStyle: pw.FontStyle.italic));
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title,
            style: pw.TextStyle(
                fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
        pw.SizedBox(height: 5),
        pw.TableHelper.fromTextArray(
          border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.5),
          headerDecoration: pw.BoxDecoration(color: PdfColors.blue100),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          cellAlignment: pw.Alignment.centerLeft,
          headerAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerRight,
            2: pw.Alignment.center,
          },
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerRight,
            2: pw.Alignment.center,
          },
          headers: ['Title', 'Amount (PKR)', 'Date'],
          data: txns
              .map((t) => [
                    t.title,
                    t.amount.toStringAsFixed(2),
                    t.date.toLocal().toString().split(' ')[0]
                  ])
              .toList(),
        ),
        pw.SizedBox(height: 20),
      ],
    );
  }

  // main PDF
  pdf.addPage(
    pw.MultiPage(
      margin: const pw.EdgeInsets.all(24),
      build: (context) => [
        // header
        pw.Center(
          child: pw.Text(
            "Transaction Invoice",
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.SizedBox(height: 20),

        // summary box
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.blue800, width: 1),
            borderRadius: pw.BorderRadius.circular(6),
            color: PdfColors.blue50,
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Earnings Summary",
                  style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800)),
              pw.SizedBox(height: 8),
              pw.Text("📅 Today: PKR ${dayEarning.toStringAsFixed(2)}"),
              pw.Text("📆 This Week: PKR ${weekEarning.toStringAsFixed(2)}"),
              pw.Text("📊 This Month: PKR ${monthEarning.toStringAsFixed(2)}"),
            ],
          ),
        ),
        pw.SizedBox(height: 20),

        // tables
        buildTable("Today's Transactions", dayTransactions),
        buildTable("This Week's Transactions", weekTransactions),
        buildTable("This Month's Transactions", monthTransactions),
      ],
    ),
  );

  // save temporary file
  final dir = await getTemporaryDirectory();
  final file = File("${dir.path}/transactions.pdf");
  await file.writeAsBytes(await pdf.save());

  // share PDF
  await Printing.sharePdf(
    bytes: await pdf.save(),
    filename: 'transactions.pdf',
  );
}
