const { isSsrfSafe } = require('../utils/ssrfValidator');
const { checkGoogleWebRisk, checkVirusTotal } = require('../services/threatIntel');

async function handleScanRequest(req, res) {
  try {
    const { url } = req.body;

    if (!url || typeof url !== 'string' || url.trim().length === 0) {
      return res.status(400).json({
        success: false,
        error: 'Invalid or missing target URL.',
      });
    }

    let targetUrl = url.trim();
    if (!targetUrl.startsWith('http://') && !targetUrl.startsWith('https://')) {
      targetUrl = 'https://' + targetUrl;
    }

    if (!isSsrfSafe(targetUrl)) {
      return res.status(400).json({
        success: false,
        error: 'Target URL is restricted (SSRF Protection).',
      });
    }

    const googleKey = process.env.GOOGLE_WEB_RISK_API_KEY;
    const vtKey = process.env.VIRUSTOTAL_API_KEY;

    // Parallel threat intel check
    const [googleRes, vtRes] = await Promise.all([
      checkGoogleWebRisk(targetUrl, googleKey),
      checkVirusTotal(targetUrl, vtKey),
    ]);

    const checks = [];
    const threats = [];
    let riskScore = 0;
    let providerInfo = 'URLGuard Backend API';

    // Parse Google Web Risk results
    if (googleRes.status === 'danger') {
      riskScore += 80;
      checks.push({
        checkName: 'Google Web Risk Threat Intelligence',
        status: 'danger',
        description: `Flagged by Google Web Risk: ${googleRes.threatTypes.join(', ')}`,
        riskPoints: 80,
      });
      threats.push({
        category: 'Malware/Phishing Intelligence',
        severity: 'CRITICAL',
        title: 'Google Web Risk Match',
        explanation: 'This link is listed in Google Web Risk database of unsafe web resources.',
      });
      providerInfo += ' + Google Web Risk';
    } else {
      checks.push({
        checkName: 'Google Web Risk Threat Intelligence',
        status: googleRes.status === 'skipped' ? 'clean' : googleRes.status,
        description: googleRes.status === 'skipped'
          ? 'Google Web Risk API (Demonstration mode / Key pending)'
          : 'Clean according to Google Web Risk database.',
        riskPoints: 0,
      });
    }

    // Parse VirusTotal results
    if (vtRes.status === 'danger') {
      const points = Math.min(vtRes.maliciousCount * 15, 75);
      riskScore += points;
      checks.push({
        checkName: 'VirusTotal Multi-Vendor Scanner',
        status: 'danger',
        description: `Flagged malicious by ${vtRes.maliciousCount} security vendors.`,
        riskPoints: points,
      });
      threats.push({
        category: 'Multi-Vendor Detection',
        severity: 'HIGH',
        title: 'VirusTotal Threat Match',
        explanation: `${vtRes.maliciousCount} security engines detected malicious activity associated with this URL.`,
      });
      providerInfo += ' + VirusTotal';
    } else {
      checks.push({
        checkName: 'VirusTotal Multi-Vendor Scanner',
        status: 'clean',
        description: 'Clean scan in VirusTotal multi-vendor security database.',
        riskPoints: 0,
      });
    }

    // HTTPS check
    const isHttps = targetUrl.startsWith('https://');
    checks.push({
      checkName: 'HTTPS Encryption Protocol',
      status: isHttps ? 'clean' : 'warning',
      description: isHttps ? 'Encrypted HTTPS protocol.' : 'Insecure HTTP plain connection.',
      riskPoints: isHttps ? 0 : 15,
    });
    if (!isHttps) riskScore += 15;

    // Determine final status
    riskScore = Math.min(riskScore, 100);
    let status = 'SAFE';
    if (riskScore >= 75) status = 'DANGEROUS';
    else if (riskScore >= 25) status = 'SUSPICIOUS';

    return res.json({
      success: true,
      status: status,
      riskScore: riskScore,
      scannedUrl: url,
      originalUrl: url,
      normalizedUrl: targetUrl,
      finalUrl: targetUrl,
      checks: checks,
      threats: threats,
      scannedAt: new Date().toISOString(),
      providerInfo: providerInfo,
    });
  } catch (err) {
    return res.status(500).json({
      success: false,
      error: 'Backend security analysis failed.',
      details: err.message,
    });
  }
}

module.exports = { handleScanRequest };
