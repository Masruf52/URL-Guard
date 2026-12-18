class UrlUtils {
  UrlUtils._();

  /// Validates standard URL syntax
  static bool isValidUrl(String url) {
    if (url.trim().isEmpty) return false;
    final trimmed = url.trim();

    // Add http scheme if missing for URI parse test
    final candidate = trimmed.contains('://') ? trimmed : 'https://$trimmed';
    try {
      final uri = Uri.parse(candidate);
      return uri.hasAuthority && uri.host.isNotEmpty && uri.host.contains('.');
    } catch (_) {
      return false;
    }
  }

  /// Safely normalizes raw URL strings
  static String normalizeUrl(String rawUrl) {
    var trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }

    try {
      final uri = Uri.parse(trimmed);
      final scheme = uri.scheme.toLowerCase();
      final host = uri.host.toLowerCase();
      final port = (uri.port != 80 && uri.port != 443 && uri.port != 0) ? ':${uri.port}' : '';
      final path = uri.path;
      final query = uri.hasQuery ? '?${uri.query}' : '';

      return '$scheme://$host$port$path$query';
    } catch (_) {
      return trimmed;
    }
  }

  /// Extracts domain from URL
  static String extractDomain(String rawUrl) {
    try {
      final normalized = normalizeUrl(rawUrl);
      final uri = Uri.parse(normalized);
      return uri.host.toLowerCase();
    } catch (_) {
      return rawUrl;
    }
  }

  /// Checks if URL uses explicit IP address as domain (e.g. 192.168.1.1)
  static bool isIpAddressUrl(String url) {
    final domain = extractDomain(url);
    final ipv4Regex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');
    final ipv6Regex = RegExp(r'^\[?[0-9a-fA-F:]+\]?$');
    return ipv4Regex.hasMatch(domain) || ipv6Regex.hasMatch(domain);
  }

  /// Checks if domain uses a known URL shortener service
  static bool isUrlShortener(String url) {
    final domain = extractDomain(url);
    const shorteners = {
      'bit.ly',
      'tinyurl.com',
      't.co',
      'is.gd',
      'buff.ly',
      'ow.ly',
      'goo.gl',
      'rebrand.ly',
      'cutt.ly',
      'bl.ink',
      'shorturl.at',
      'rb.gy',
    };
    return shorteners.contains(domain);
  }

  /// Checks for lookalike domain patterns (homograph attacks / character substitution)
  static bool isHomographOrLookalike(String domain) {
    final lower = domain.toLowerCase();

    // Check for Punycode encoding (XN--)
    if (lower.startsWith('xn--') || lower.contains('.xn--')) {
      return true;
    }

    // Check for common brand typo substitutions (e.g. paypaI with capital i, g00gle)
    const brandPatterns = [
      'paypa1',
      'paypaI',
      'paypa1-security',
      'g00gle',
      'micros0ft',
      'app1e',
      'amaz0n',
      'binance-verify',
      'metamask-sec',
    ];

    for (final pattern in brandPatterns) {
      if (lower.contains(pattern)) return true;
    }

    return false;
  }
}
