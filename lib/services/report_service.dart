import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/brain_pro_provider.dart';

// ================= CORES =================
final _purple = PdfColor.fromHex('#6C47FF');
final _blue = PdfColor.fromHex('#47C5FF');
final _orange = PdfColor.fromHex('#FF6C47');
final _green = PdfColor.fromHex('#47FF9B');
final _yellow = PdfColor.fromHex('#FFD447');
final _dark = PdfColor.fromHex('#0F0F0F');
final _card = PdfColor.fromHex('#1C1C2E');
final _white70 = const PdfColor(1, 1, 1, 0.7);

class ReportService {
  static final ReportService instance = ReportService._();
  ReportService._();

  // ================= STREAK LEVEL =================

  String _getStreakLevel(int days) {
    if (days >= 30) return 'Elite';
    if (days >= 15) return 'Disciplina';
    if (days >= 8) return 'Focado';
    if (days >= 4) return 'Consistente';
    return 'Iniciante';
  }

  // ================= PDF =================

  Future<Uint8List> generatePdf(BrainProProvider provider) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final bold = await PdfGoogleFonts.nunitoBold();

    final sessions = provider.sessions;
    final categoryData = _getCategoryData(provider);
    final daysData = provider.getLast7DaysFocus();

    final totalMinutes = sessions.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );

    final bestDay = _getBestDay(daysData);
    final worstDay = _getWorstDay(daysData);
    final bestCategory = _getTopCategory(categoryData);
    final evolution = _fakeMonthlyEvolution();

    final streakLevel = _getStreakLevel(provider.streak);

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: font, bold: bold),
          buildBackground: (_) => pw.Container(color: _dark),
        ),
        build:
            (_) => [
              _wrappedHeader(bold),

              pw.SizedBox(height: 20),

              // 🔥 STREAK
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: pw.BoxDecoration(
                  color: _card,
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Text(
                  'Sequência atual: ${provider.streak} dias — $streakLevel',
                  style: pw.TextStyle(
                    font: bold,
                    fontSize: 13,
                    color: PdfColors.white,
                  ),
                ),
              ),

              pw.SizedBox(height: 20),

              _bigNumber("Tempo total", "$totalMinutes min", bold),

              pw.SizedBox(height: 20),

              _insightText(
                "Você focou mais em ${bestCategory.name} (${bestCategory.percent}%). "
                "Seu dia mais produtivo foi ${bestDay.key} com ${bestDay.value} min. "
                "Seu dia menos produtivo foi ${worstDay.key} com ${worstDay.value} min. "
                "Evolução mensal: +$evolution%. Parabéns!",
                font,
              ),

              pw.SizedBox(height: 20),

              _sectionTitle("Ranking de dias", bold),
              pw.SizedBox(height: 10),
              _daysChart(daysData, font, bold),

              pw.SizedBox(height: 20),

              _sectionTitle("Tempo por categoria", bold),
              pw.SizedBox(height: 10),
              _categoryChart(categoryData, font, bold),

              pw.SizedBox(height: 20),

              _sectionTitle("Evolução", bold),
              pw.SizedBox(height: 10),
              _lineChart(font),

              pw.SizedBox(height: 30),

              _footer(font),
            ],
      ),
    );

    return pdf.save();
  }

  // ================= DADOS =================

  Map<String, int> _getCategoryData(BrainProProvider provider) {
    final Map<String, int> data = {};
    for (final session in provider.sessions) {
      if (provider.tasks.isEmpty) continue;

      final task = provider.tasks.firstWhere(
        (t) => t.id == session.taskId,
        orElse: () => provider.tasks.first,
      );

      data[task.category] =
          (data[task.category] ?? 0) + session.durationMinutes;
    }
    return data;
  }

  MapEntry<String, int> _getBestDay(Map<String, int> data) {
    if (data.isEmpty) return const MapEntry("N/A", 0);
    return data.entries.reduce((a, b) => a.value > b.value ? a : b);
  }

  MapEntry<String, int> _getWorstDay(Map<String, int> data) {
    if (data.isEmpty) return const MapEntry("N/A", 0);
    return data.entries.reduce((a, b) => a.value < b.value ? a : b);
  }

  // ================= CATEGORIA =================

  CategoryInsight _getTopCategory(Map<String, int> data) {
    if (data.isEmpty) return CategoryInsight("Nenhuma", 0);

    final total = data.values.fold<int>(0, (a, b) => a + b);
    final top = data.entries.reduce((a, b) => a.value > b.value ? a : b);

    final pct = total == 0 ? 0 : ((top.value / total) * 100).round();

    return CategoryInsight(top.key, pct);
  }

  int _fakeMonthlyEvolution() {
    return 42;
  }

  // ================= UI =================

  pw.Widget _wrappedHeader(pw.Font bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        gradient: pw.LinearGradient(colors: [_purple, _blue]),
        borderRadius: pw.BorderRadius.circular(16),
      ),
      child: pw.Text(
        "Seu BrainPro Wrapped",
        style: pw.TextStyle(font: bold, fontSize: 22, color: PdfColors.white),
      ),
    );
  }

  pw.Widget _bigNumber(String title, String value, pw.Font bold) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(color: _white70)),
        pw.SizedBox(height: 6),
        pw.Text(
          value,
          style: pw.TextStyle(font: bold, fontSize: 28, color: PdfColors.white),
        ),
      ],
    );
  }

  pw.Widget _insightText(String text, pw.Font font) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _card,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.white),
      ),
    );
  }

  pw.Widget _sectionTitle(String title, pw.Font bold) {
    return pw.Text(
      title,
      style: pw.TextStyle(font: bold, fontSize: 13, color: PdfColors.white),
    );
  }

  // ================= GRÁFICO DIAS =================

  pw.Widget _daysChart(Map<String, int> data, pw.Font font, pw.Font bold) {
    if (data.isEmpty) return _empty(font);

    final max = data.values.reduce((a, b) => a > b ? a : b);

    return pw.Container(
      decoration: pw.BoxDecoration(
        color: _card,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      padding: const pw.EdgeInsets.all(12),
      child: pw.Column(
        children:
            data.entries.map((e) {
              final pct = max == 0 ? 0.0 : (e.value / max).toDouble();

              return pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: 40,
                      child: pw.Text(
                        e.key,
                        style: pw.TextStyle(
                          font: font,
                          fontSize: 9,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    pw.Container(
                      width: (180 * pct).toDouble(),
                      height: 6,
                      decoration: pw.BoxDecoration(
                        color:
                            PdfColors
                                .white, // 🔁 ranking de dias agora em branco
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                    ),
                    pw.SizedBox(width: 6),
                    pw.Text(
                      "${e.value}m",
                      style: pw.TextStyle(
                        font: bold,
                        fontSize: 9,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }

  // ================= CATEGORIA =================

  pw.Widget _categoryChart(Map<String, int> data, pw.Font font, pw.Font bold) {
    if (data.isEmpty) return _empty(font);

    final total = data.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return _empty(font);

    final colors = [_purple, _blue, _orange, _green, _yellow];
    int colorIndex = 0;

    return pw.Container(
      decoration: pw.BoxDecoration(
        color: _card,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      padding: const pw.EdgeInsets.all(12),
      child: pw.Column(
        children:
            data.entries.map((e) {
              final pct = total == 0 ? 0.0 : (e.value / total).toDouble();
              final percentText = (pct * 100).round();
              final color = colors[colorIndex++ % colors.length];

              return pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 6),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      children: [
                        pw.Container(
                          width: 10,
                          height: 10,
                          decoration: pw.BoxDecoration(
                            color: color,
                            borderRadius: pw.BorderRadius.circular(2),
                          ),
                        ),
                        pw.SizedBox(width: 8),
                        pw.Expanded(
                          child: pw.Text(
                            e.key,
                            style: pw.TextStyle(
                              font: font,
                              fontSize: 10,
                              color: PdfColors.white,
                            ),
                          ),
                        ),
                        pw.Text(
                          '${e.value} min ($percentText%)',
                          style: pw.TextStyle(
                            font: bold,
                            fontSize: 10,
                            color: PdfColors.white,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Container(
                      width: (200 * pct).toDouble(),
                      height: 6,
                      decoration: pw.BoxDecoration(
                        color: color,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }

  // ================= OUTROS =================

  pw.Widget _lineChart(pw.Font font) {
    return pw.Text(
      "Evolução crescente",
      style: pw.TextStyle(color: PdfColors.white),
    );
  }

  pw.Widget _footer(pw.Font font) {
    return pw.Center(
      child: pw.Text(
        "BrainPro © Seu foco, sua evolução",
        style: pw.TextStyle(font: font, fontSize: 9, color: _white70),
      ),
    );
  }

  pw.Widget _empty(pw.Font font) {
    return pw.Text(
      'Sem dados ainda.',
      style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey),
    );
  }

  // ================= UTIL =================

  Future<String> savePdf(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/report.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<void> previewPdf(Uint8List bytes) async {
    await Printing.layoutPdf(onLayout: (_) => bytes);
  }

  Future<void> sharePdf(Uint8List bytes) async {
    final path = await savePdf(bytes);
    await Share.shareXFiles([XFile(path)]);
  }
}

// ================= MODEL AUX =================

class CategoryInsight {
  final String name;
  final int percent;

  CategoryInsight(this.name, this.percent);
}
