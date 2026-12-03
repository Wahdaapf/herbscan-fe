import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Widget gambar jaringan dengan fallback otomatis.
///
/// Backend menyimpan foto tanaman di `/static/plants/{class_id}.{ext}` namun
/// ekstensinya tidak seragam (mayoritas `.jpeg`, sebagian `.jpg`). Widget ini
/// mencoba [url] terlebih dahulu, lalu [fallbackUrls], dan otomatis mencoba
/// variasi ekstensi (jpeg/jpg/png/webp) untuk URL `/static/plants/`.
class FallbackNetworkImage extends StatefulWidget {
  final String url;
  final List<String> fallbackUrls;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const FallbackNetworkImage({
    super.key,
    required this.url,
    this.fallbackUrls = const [],
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<FallbackNetworkImage> createState() => _FallbackNetworkImageState();
}

class _FallbackNetworkImageState extends State<FallbackNetworkImage> {
  late List<String> _candidates;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _candidates = _buildCandidates();
  }

  @override
  void didUpdateWidget(covariant FallbackNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        !listEquals(oldWidget.fallbackUrls, widget.fallbackUrls)) {
      _candidates = _buildCandidates();
      _index = 0;
    }
  }

  List<String> _buildCandidates() {
    final result = <String>[];

    void add(String value) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty && !result.contains(trimmed)) {
        result.add(trimmed);
      }
    }

    add(widget.url);
    for (final fallback in widget.fallbackUrls) {
      add(fallback);
    }

    // Variasi ekstensi hanya untuk gambar statis tanaman agar tidak merusak
    // URL eksternal (mis. Unsplash dengan query string).
    if (widget.url.contains('/static/plants/')) {
      final base = widget.url.replaceFirst(
        RegExp(r'\.(jpe?g|png|webp)$', caseSensitive: false),
        '',
      );
      for (final ext in const ['jpeg', 'jpg', 'png', 'webp']) {
        add('$base.$ext');
      }
    }

    return result;
  }

  Widget _buildPlaceholder() {
    return widget.placeholder ??
        const ColoredBox(
          color: Color(0xFFF1F5F9),
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    if (_candidates.isEmpty) {
      return widget.errorWidget ?? const SizedBox.shrink();
    }

    final currentUrl = _candidates[_index];

    return Image.network(
      currentUrl,
      fit: widget.fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildPlaceholder();
      },
      errorBuilder: (context, error, stackTrace) {
        if (_index < _candidates.length - 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _index += 1);
          });
          return _buildPlaceholder();
        }
        return widget.errorWidget ?? const SizedBox.shrink();
      },
    );
  }
}
