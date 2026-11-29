import 'package:flutter/material.dart';
import '../colors/app_colors.dart';
import 'app_typography.dart';

/// Komponen Shared untuk memproses dan menampilkan teks artikel berformat khusus (Special Text).
/// Mendukung:
/// - Markdown inline: `**tebal**`, `*miring*`, `***tebal miring***`, `<u>garis bawah</u>`, `==sorot==`, `` `kode/label` ``
/// - HTML tag inline: `<b>`, `<strong>`, `<i>`, `<em>`, `<u>`, `<mark>`, `<highlight>`, `<green>`, `<color=#HEX>`
/// - Blok paragraf: multi-line dengan perataan rata kiri-kanan (justify)
/// - Subjudul (#, ##, ###)
/// - Kutipan / Catatan dokter (> teks)
/// - Daftar butir / bullet points (- , * , • )
class AppSpecialText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final double paragraphSpacing;
  final Color? primaryColor;
  final Color? highlightColor;

  const AppSpecialText({
    super.key,
    required this.text,
    this.style,
    this.textAlign = TextAlign.justify,
    this.paragraphSpacing = 18.0,
    this.primaryColor,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ??
        AppTypography.plusJakartaSans(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: AppColors.bodyText,
          height: 1.6,
        );

    final cleanText = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final blocks = cleanText.split(RegExp(r'\n{2,}'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(blocks.length, (index) {
        final block = blocks[index].trim();
        if (block.isEmpty) return const SizedBox.shrink();

        final isLast = index == blocks.length - 1;

        Widget blockWidget = _buildBlock(block, baseStyle);

        if (!isLast) {
          blockWidget = Padding(
            padding: EdgeInsets.only(bottom: paragraphSpacing),
            child: blockWidget,
          );
        }

        return blockWidget;
      }),
    );
  }

  Widget _buildBlock(String block, TextStyle baseStyle) {
    // 1. Heading 1: # Judul
    if (block.startsWith('# ')) {
      return Text(
        block.substring(2).trim(),
        style: AppTypography.h1.copyWith(
          color: AppColors.titleText,
        ),
      );
    }

    // 2. Heading 2: ## Judul
    if (block.startsWith('## ')) {
      return Text(
        block.substring(3).trim(),
        style: AppTypography.h2.copyWith(
          color: AppColors.titleText,
        ),
      );
    }

    // 3. Heading 3: ### Judul
    if (block.startsWith('### ')) {
      return Text(
        block.substring(4).trim(),
        style: AppTypography.h3.copyWith(
          color: AppColors.titleText,
        ),
      );
    }

    // 4. Quote / Callout box: > Kutipan
    if (block.startsWith('>')) {
      final lines = block.split('\n');
      final quoteContent = lines
          .map((line) => line.startsWith('>') ? line.substring(1).trim() : line)
          .join('\n');

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1FBF0),
          borderRadius: BorderRadius.circular(10),
          border: const Border(
            left: BorderSide(
              color: AppColors.mainGreen,
              width: 3.5,
            ),
          ),
        ),
        child: RichText(
          textAlign: textAlign,
          text: TextSpan(
            style: baseStyle.copyWith(
              fontStyle: FontStyle.italic,
              color: AppColors.bodyText,
            ),
            children: parseInlineSpans(
              text: quoteContent,
              baseStyle: baseStyle.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.bodyText,
              ),
              primaryColor: primaryColor,
              highlightColor: highlightColor,
            ),
          ),
        ),
      );
    }

    // 5. Bullet List items
    final lines = block.split('\n');
    final isBulletList = lines.every((line) {
      final trimmed = line.trim();
      return trimmed.startsWith('- ') ||
          trimmed.startsWith('* ') ||
          trimmed.startsWith('• ');
    });

    if (isBulletList && lines.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: lines.map((line) {
          final trimmed = line.trim();
          final itemText = trimmed.replaceFirst(RegExp(r'^[-*•]\s+'), '');
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7, right: 8),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppColors.mainGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: RichText(
                    textAlign: textAlign,
                    text: TextSpan(
                      style: baseStyle,
                      children: parseInlineSpans(
                        text: itemText,
                        baseStyle: baseStyle,
                        primaryColor: primaryColor,
                        highlightColor: highlightColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    // 6. Numbered List items
    final isNumberedList = lines.every((line) {
      return RegExp(r'^\d+\.\s+').hasMatch(line.trim());
    });

    if (isNumberedList && lines.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: lines.map((line) {
          final trimmed = line.trim();
          final match = RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(trimmed);
          final numStr = match?.group(1) ?? '•';
          final itemText = match?.group(2) ?? trimmed;

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    '$numStr.',
                    style: baseStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      color: primaryColor ?? AppColors.mainGreen,
                    ),
                  ),
                ),
                Expanded(
                  child: RichText(
                    textAlign: textAlign,
                    text: TextSpan(
                      style: baseStyle,
                      children: parseInlineSpans(
                        text: itemText,
                        baseStyle: baseStyle,
                        primaryColor: primaryColor,
                        highlightColor: highlightColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    // 7. Paragraf Standar dengan RichText
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        style: baseStyle,
        children: parseInlineSpans(
          text: block,
          baseStyle: baseStyle,
          primaryColor: primaryColor,
          highlightColor: highlightColor,
        ),
      ),
    );
  }

  /// Parser untuk mengubah string berformat khusus menjadi list of [InlineSpan]
  static List<InlineSpan> parseInlineSpans({
    required String text,
    required TextStyle baseStyle,
    Color? primaryColor,
    Color? highlightColor,
  }) {
    final spans = <InlineSpan>[];
    final defaultPrimary = primaryColor ?? AppColors.mainGreen;
    final defaultHighlight = highlightColor ?? const Color(0xFFEAFFCB);

    // Regex pattern untuk mengenali semua tag khusus
    final pattern = RegExp(
      r'(\*\*\*(.*?)\*\*\*)|' // 1, 2: ***bold italic***
      r'(\*\*(.*?)\*\*)|'     // 3, 4: **bold**
      r'(\*(.*?)\*)|'         // 5, 6: *italic*
      r'(___(.*?)___)|'       // 7, 8: ___bold italic___
      r'(__([^_]+)__)|'       // 9, 10: __bold__
      r'(_([^_]+)_)|'         // 11, 12: _italic_
      r'(<b>(.*?)<\/b>)|'     // 13, 14: <b>bold</b>
      r'(<strong>(.*?)<\/strong>)|' // 15, 16: <strong>bold</strong>
      r'(<i>(.*?)<\/i>)|'     // 17, 18: <i>italic</i>
      r'(<em>(.*?)<\/em>)|'   // 19, 20: <em>italic</em>
      r'(<u>(.*?)<\/u>)|'     // 21, 22: <u>underline</u>
      r'(~(.*?)~)|'           // 23, 24: ~underline~
      r'(<mark>(.*?)<\/mark>)|' // 25, 26: <mark>highlight</mark>
      r'(==(.*?)==)|'         // 27, 28: ==highlight==
      r'(<highlight>(.*?)<\/highlight>)|' // 29, 30: <highlight>highlight</highlight>
      r'(<green>(.*?)<\/green>)|' // 31, 32: <green>green</green>
      r'(\[green\](.*?)\[\/green\])|' // 33, 34: [green]green[/green]
      r'(<color=([^>]+)>(.*?)<\/color>)|' // 35, 36 (hex), 37 (text): <color=#HEX>text</color>
      r'(`(.*?)`)|'           // 38, 39: `code/badge`
      r'(<code>(.*?)<\/code>)', // 40, 41: <code>code/badge</code>
      dotAll: true,
    );

    int currentIndex = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(
          text: text.substring(currentIndex, match.start),
          style: baseStyle,
        ));
      }

      if (match.group(2) != null) {
        // ***bold italic***
        spans.add(TextSpan(
          text: match.group(2),
          style: baseStyle.copyWith(
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
        ));
      } else if (match.group(4) != null) {
        // **bold**
        spans.add(TextSpan(
          text: match.group(4),
          style: baseStyle.copyWith(fontWeight: FontWeight.w700),
        ));
      } else if (match.group(6) != null) {
        // *italic*
        spans.add(TextSpan(
          text: match.group(6),
          style: baseStyle.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(8) != null) {
        // ___bold italic___
        spans.add(TextSpan(
          text: match.group(8),
          style: baseStyle.copyWith(
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
        ));
      } else if (match.group(10) != null) {
        // __bold__
        spans.add(TextSpan(
          text: match.group(10),
          style: baseStyle.copyWith(fontWeight: FontWeight.w700),
        ));
      } else if (match.group(12) != null) {
        // _italic_
        spans.add(TextSpan(
          text: match.group(12),
          style: baseStyle.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(14) != null) {
        // <b>bold</b>
        spans.add(TextSpan(
          text: match.group(14),
          style: baseStyle.copyWith(fontWeight: FontWeight.w700),
        ));
      } else if (match.group(16) != null) {
        // <strong>bold</strong>
        spans.add(TextSpan(
          text: match.group(16),
          style: baseStyle.copyWith(fontWeight: FontWeight.w700),
        ));
      } else if (match.group(18) != null) {
        // <i>italic</i>
        spans.add(TextSpan(
          text: match.group(18),
          style: baseStyle.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(20) != null) {
        // <em>italic</em>
        spans.add(TextSpan(
          text: match.group(20),
          style: baseStyle.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(22) != null) {
        // <u>underline</u>
        spans.add(TextSpan(
          text: match.group(22),
          style: baseStyle.copyWith(decoration: TextDecoration.underline),
        ));
      } else if (match.group(24) != null) {
        // ~underline~
        spans.add(TextSpan(
          text: match.group(24),
          style: baseStyle.copyWith(decoration: TextDecoration.underline),
        ));
      } else if (match.group(26) != null) {
        // <mark>highlight</mark>
        spans.add(TextSpan(
          text: match.group(26),
          style: baseStyle.copyWith(
            backgroundColor: defaultHighlight,
            fontWeight: FontWeight.w600,
          ),
        ));
      } else if (match.group(28) != null) {
        // ==highlight==
        spans.add(TextSpan(
          text: match.group(28),
          style: baseStyle.copyWith(
            backgroundColor: defaultHighlight,
            fontWeight: FontWeight.w600,
          ),
        ));
      } else if (match.group(30) != null) {
        // <highlight>highlight</highlight>
        spans.add(TextSpan(
          text: match.group(30),
          style: baseStyle.copyWith(
            backgroundColor: defaultHighlight,
            fontWeight: FontWeight.w600,
          ),
        ));
      } else if (match.group(32) != null) {
        // <green>green</green>
        spans.add(TextSpan(
          text: match.group(32),
          style: baseStyle.copyWith(
            color: defaultPrimary,
            fontWeight: FontWeight.w600,
          ),
        ));
      } else if (match.group(34) != null) {
        // [green]green[/green]
        spans.add(TextSpan(
          text: match.group(34),
          style: baseStyle.copyWith(
            color: defaultPrimary,
            fontWeight: FontWeight.w600,
          ),
        ));
      } else if (match.group(37) != null) {
        // <color=#HEX>text</color>
        final hex = match.group(36)?.replaceAll('#', '') ?? '';
        Color parsedColor;
        try {
          parsedColor = Color(
            int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16),
          );
        } catch (_) {
          parsedColor = defaultPrimary;
        }
        spans.add(TextSpan(
          text: match.group(37),
          style: baseStyle.copyWith(
            color: parsedColor,
            fontWeight: FontWeight.w600,
          ),
        ));
      } else if (match.group(39) != null) {
        // `code`
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F0),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: const Color(0xFFD6E3D4),
                width: 0.8,
              ),
            ),
            child: Text(
              match.group(39)!,
              style: baseStyle.copyWith(
                fontSize: (baseStyle.fontSize ?? 13) * 0.9,
                fontWeight: FontWeight.w600,
                color: defaultPrimary,
              ),
            ),
          ),
        ));
      } else if (match.group(41) != null) {
        // <code>code</code>
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F0),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: const Color(0xFFD6E3D4),
                width: 0.8,
              ),
            ),
            child: Text(
              match.group(41)!,
              style: baseStyle.copyWith(
                fontSize: (baseStyle.fontSize ?? 13) * 0.9,
                fontWeight: FontWeight.w600,
                color: defaultPrimary,
              ),
            ),
          ),
        ));
      }

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentIndex),
        style: baseStyle,
      ));
    }

    return spans;
  }
}
