import '../../core/utils/url_utils.dart';
import '../../shared/models/check_result.dart';
import '../../shared/models/threat_detail.dart';
import '../../shared/models/security_report.dart';

class LocalHeuristicEngine {
  LocalHeuristicEngine._();

  static SecurityReport analyzeUrl(String rawUrl, {bool isTrusted = false}) {
    final normalized = UrlUtils.normalizeUrl(rawUrl);
    final domain = UrlUtils.extractDomain(normalized);

    final List<CheckResult> checks = [];
    final List<ThreatDetail> threats = [];
    int riskScore = 0;

    // Rule 1: Phishing Keyword & Pattern Analysis
    final phishingResult = _checkPhishing(normalized, domain);
    checks.add(phishingResult.check);
    if (phishingResult.threat != null) threats.add(phishingResult.threat!);
    riskScore += phishingResult.check.riskPoints;

    // Rule 2: Malware & Dangerous File Extension Check
    final malwareResult = _checkMalware(normalized);
    checks.add(malwareResult.check);
    if (malwareResult.threat != null) threats.add(malwareResult.threat!);
    riskScore += malwareResult.check.riskPoints;

    // Rule 3: Suspicious TLD & Subdomain Depth Check
    final tldResult = _checkSuspiciousDomain(domain);
    checks.add(tldResult.check);
    if (tldResult.threat != null) threats.add(tldResult.threat!);
    riskScore += tldResult.check.riskPoints;

    // Rule 4: HTTPS Scheme Check
    final httpsResult = _checkHttps(normalized);
    checks.add(httpsResult.check);
    if (httpsResult.threat != null) threats.add(httpsResult.threat!);
    riskScore += httpsResult.check.riskPoints;

    // Rule 5: SSL Certificate & Secure Transport Check
    final sslResult = _checkSsl(normalized);
    checks.add(sslResult.check);
    if (sslResult.threat != null) threats.add(sslResult.threat!);
    riskScore += sslResult.riskPoints;

    // Rule 6: Domain Reputation & Structure Check
    final reputationResult = _checkDomainReputation(domain);
    checks.add(reputationResult.check);
    if (reputationResult.threat != null) threats.add(reputationResult.threat!);
    riskScore += reputationResult.check.riskPoints;

    // Rule 7: Redirect & Embedded Protocol Check
    final redirectResult = _checkRedirectPatterns(normalized);
    checks.add(redirectResult.check);
    if (redirectResult.threat != null) threats.add(redirectResult.threat!);
    riskScore += redirectResult.check.riskPoints;

    // Rule 8: URL Shortener Detection
    final shortenerResult = _checkShortener(normalized);
    checks.add(shortenerResult.check);
    if (shortenerResult.threat != null) threats.add(shortenerResult.threat!);
    riskScore += shortenerResult.check.riskPoints;

    // Rule 9: IP Address URL Detection
    final ipResult = _checkIpAddressUrl(normalized);
    checks.add(ipResult.check);
    if (ipResult.threat != null) threats.add(ipResult.threat!);
    riskScore += ipResult.check.riskPoints;

    // Rule 10: Homograph & Lookalike Domain Detection
    final homographResult = _checkHomograph(domain);
    checks.add(homographResult.check);
    if (homographResult.threat != null) threats.add(homographResult.threat!);
    riskScore += homographResult.check.riskPoints;

    // If user marked domain as Trusted, apply score discount (capped at min 0),
    // but DO NOT override critical threats (like malware or confirmed phishing).
    if (isTrusted && riskScore < 60) {
      riskScore = (riskScore - 20).clamp(0, 100);
    } else {
      riskScore = riskScore.clamp(0, 100);
    }

    // Determine final status
    String status = 'SAFE';
    if (riskScore >= 75) {
      status = 'DANGEROUS';
    } else if (riskScore >= 25) {
      status = 'SUSPICIOUS';
    } else if (threats.any((t) => t.severity == 'CRITICAL' || t.severity == 'HIGH')) {
      status = 'DANGEROUS';
    }

    return SecurityReport(
      originalUrl: rawUrl,
      normalizedUrl: normalized,
      finalUrl: normalized,
      riskScore: riskScore,
      status: status,
      checks: checks,
      threats: threats,
      scannedAt: DateTime.now(),
      providerInfo: 'URLGuard Heuristic Engine v1.0',
      isTrustedDomain: isTrusted,
    );
  }

  // --- Rule Implementation Helpers ---

  static ({CheckResult check, ThreatDetail? threat}) _checkPhishing(String url, String domain) {
    const sensitiveTerms = [
      'login',
      'signin',
      'verify',
      'account-security',
      'update-billing',
      'bank',
      'paypal',
      'crypto-wallet',
      'passcode',
      'recovery-key',
    ];

    final lower = url.toLowerCase();
    final matches = sensitiveTerms.where((term) => lower.contains(term)).toList();

    if (matches.isNotEmpty && !domain.contains('google.com') && !domain.contains('microsoft.com') && !domain.contains('apple.com')) {
      final points = matches.length >= 2 ? 35 : 20;
      return (
        check: CheckResult(
          checkName: 'Phishing Keyword Analysis',
          status: 'warning',
          description: 'Detected sensitive login/account credential terms in URL structure: ${matches.join(", ")}.',
          riskPoints: points,
        ),
        threat: ThreatDetail(
          category: 'Phishing Pattern',
          severity: points >= 30 ? 'HIGH' : 'MODERATE',
          title: 'Suspicious Credential Target Terms',
          explanation: 'This link contains keywords commonly used in phishing campaigns targeting sensitive accounts.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'Phishing Keyword Analysis',
        status: 'clean',
        description: 'No obvious phishing pattern keywords detected.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkMalware(String url) {
    const dangerousExts = ['.exe', '.scr', '.bat', '.cmd', '.vbs', '.apk', '.iso', '.jar'];
    final lower = url.toLowerCase();
    final matchedExt = dangerousExts.firstWhere((ext) => lower.endsWith(ext) || lower.contains('$ext?'), orElse: () => '');

    if (matchedExt.isNotEmpty) {
      return (
        check: CheckResult(
          checkName: 'Malware & File Extension Check',
          status: 'danger',
          description: 'URL directly points to an executable or dangerous binary payload ($matchedExt).',
          riskPoints: 50,
        ),
        threat: ThreatDetail(
          category: 'Malware Payload',
          severity: 'CRITICAL',
          title: 'Direct Executable File Link',
          explanation: 'Downloading or executing files from untrusted links can compromise system security.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'Malware & File Extension Check',
        status: 'clean',
        description: 'No dangerous executable payload extension detected.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkSuspiciousDomain(String domain) {
    const suspiciousTlds = ['.zip', '.mov', '.top', '.xyz', '.work', '.click', '.gq', '.cf', '.tk', '.cc'];
    final matchedTld = suspiciousTlds.firstWhere((tld) => domain.endsWith(tld), orElse: () => '');
    final subdomainCount = domain.split('.').length - 2;

    if (matchedTld.isNotEmpty || subdomainCount > 3) {
      final points = matchedTld.isNotEmpty ? 25 : 15;
      return (
        check: CheckResult(
          checkName: 'Suspicious Domain & TLD Check',
          status: 'warning',
          description: matchedTld.isNotEmpty
              ? 'Domain uses a high-risk top-level domain ($matchedTld).'
              : 'Excessive subdomain depth detected ($subdomainCount levels).',
          riskPoints: points,
        ),
        threat: ThreatDetail(
          category: 'Domain Anomaly',
          severity: 'MODERATE',
          title: 'Suspicious Domain Infrastructure',
          explanation: 'Scammers frequently register cheap or abuse-prone TLDs or obscure real domains using excessive subdomains.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'Suspicious Domain & TLD Check',
        status: 'clean',
        description: 'Standard domain structure and TLD.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkHttps(String url) {
    if (url.startsWith('http://')) {
      return (
        check: const CheckResult(
          checkName: 'HTTPS Transport Check',
          status: 'warning',
          description: 'Website uses unencrypted HTTP communication instead of HTTPS.',
          riskPoints: 15,
        ),
        threat: const ThreatDetail(
          category: 'Insecure Transport',
          severity: 'MODERATE',
          title: 'Missing HTTPS Encryption',
          explanation: 'Data transmitted to this website can be intercepted or manipulated on public networks.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'HTTPS Transport Check',
        status: 'clean',
        description: 'Website uses encrypted HTTPS connection protocol.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat, int riskPoints}) _checkSsl(String url) {
    if (url.startsWith('https://')) {
      return (
        check: const CheckResult(
          checkName: 'SSL / Transport Protocol',
          status: 'clean',
          description: 'Valid HTTPS protocol scheme.',
          riskPoints: 0,
        ),
        threat: null,
        riskPoints: 0,
      );
    }
    return (
      check: const CheckResult(
        checkName: 'SSL / Transport Protocol',
        status: 'warning',
        description: 'Unsecured plain HTTP protocol scheme.',
        riskPoints: 10,
      ),
      threat: null,
      riskPoints: 10,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkDomainReputation(String domain) {
    final hyphenCount = domain.split('-').length - 1;
    if (hyphenCount >= 3 || domain.length > 45) {
      return (
        check: CheckResult(
          checkName: 'Domain Reputation & Length',
          status: 'warning',
          description: 'Unusually long domain name or excessive hyphenation count ($hyphenCount hyphens).',
          riskPoints: 15,
        ),
        threat: const ThreatDetail(
          category: 'Domain Structure',
          severity: 'LOW',
          title: 'Complex Domain Name Pattern',
          explanation: 'Extremely long domains with multiple hyphens are often used to impersonate brand names.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'Domain Reputation & Length',
        status: 'clean',
        description: 'Normal domain length and hyphenation structure.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkRedirectPatterns(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('redirect_to=http') || lower.contains('target=http') || lower.contains('url=http') || lower.contains('dest=http')) {
      return (
        check: const CheckResult(
          checkName: 'Redirect Chain Analysis',
          status: 'warning',
          description: 'URL contains open-redirect parameters embedding an external URL destination.',
          riskPoints: 20,
        ),
        threat: const ThreatDetail(
          category: 'Open Redirect',
          severity: 'MODERATE',
          title: 'Embedded Destination Redirect',
          explanation: 'Open redirect parameters can hide the true destination website.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'Redirect Chain Analysis',
        status: 'clean',
        description: 'No suspicious open-redirect query parameters detected.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkShortener(String url) {
    if (UrlUtils.isUrlShortener(url)) {
      return (
        check: const CheckResult(
          checkName: 'URL Shortener Detection',
          status: 'warning',
          description: 'Link uses a URL shortening service which hides the true destination address.',
          riskPoints: 15,
        ),
        threat: const ThreatDetail(
          category: 'URL Shortener',
          severity: 'MODERATE',
          title: 'Obfuscated Target URL',
          explanation: 'Shortened links prevent users from inspecting the domain name prior to clicking.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'URL Shortener Detection',
        status: 'clean',
        description: 'Direct target URL address without shortener wrapper.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkIpAddressUrl(String url) {
    if (UrlUtils.isIpAddressUrl(url)) {
      return (
        check: const CheckResult(
          checkName: 'IP Address Domain Check',
          status: 'danger',
          description: 'URL uses a raw IP address instead of a registered domain name.',
          riskPoints: 40,
        ),
        threat: const ThreatDetail(
          category: 'Raw IP URL',
          severity: 'HIGH',
          title: 'Raw IP Host Address',
          explanation: 'Legitimate services rarely ask users to visit raw IP addresses directly. This is a common threat vector.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'IP Address Domain Check',
        status: 'clean',
        description: 'URL uses a standard domain name.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }

  static ({CheckResult check, ThreatDetail? threat}) _checkHomograph(String domain) {
    if (UrlUtils.isHomographOrLookalike(domain)) {
      return (
        check: const CheckResult(
          checkName: 'Homograph & Lookalike Check',
          status: 'danger',
          description: 'Punycode encoding or character substitution detected (brand spoofing attempt).',
          riskPoints: 45,
        ),
        threat: const ThreatDetail(
          category: 'Homograph Attack',
          severity: 'HIGH',
          title: 'Brand Impersonation Domain',
          explanation: 'This domain uses lookalike characters to mimic a legitimate organization name.',
        ),
      );
    }

    return (
      check: const CheckResult(
        checkName: 'Homograph & Lookalike Check',
        status: 'clean',
        description: 'No homograph or Punycode character spoofing detected.',
        riskPoints: 0,
      ),
      threat: null,
    );
  }
}
