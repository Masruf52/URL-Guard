const axios = require('axios');

/**
 * Checks URL against Google Web Risk API
 */
async function checkGoogleWebRisk(url, apiKey) {
  if (!apiKey || apiKey === 'your_google_web_risk_api_key_here') {
    return { status: 'skipped', threats: [] };
  }

  try {
    const endpoint = `https://webrisk.googleapis.com/v1/uris:search?key=${apiKey}&uri=${encodeURIComponent(url)}&threatTypes=MALWARE&threatTypes=SOCIAL_ENGINEERING&threatTypes=UNWANTED_SOFTWARE`;
    const res = await axios.get(endpoint, { timeout: 4000 });

    if (res.data && res.data.threat) {
      return {
        status: 'danger',
        threatTypes: res.data.threat.threatTypes || ['SOCIAL_ENGINEERING'],
      };
    }
    return { status: 'clean', threatTypes: [] };
  } catch (err) {
    return { status: 'error', error: err.message };
  }
}

/**
 * Checks URL against VirusTotal API v3
 */
async function checkVirusTotal(url, apiKey) {
  if (!apiKey || apiKey === 'your_virustotal_api_key_here') {
    return { status: 'skipped', stats: null };
  }

  try {
    const urlId = Buffer.from(url).toString('base64').replace(/=/g, '');
    const endpoint = `https://www.virustotal.com/api/v3/urls/${urlId}`;
    const res = await axios.get(endpoint, {
      headers: { 'x-apikey': apiKey },
      timeout: 4000,
    });

    if (res.data && res.data.data && res.data.data.attributes) {
      const stats = res.data.data.attributes.last_analysis_stats;
      const malicious = stats ? stats.malicious : 0;
      return {
        status: malicious > 0 ? 'danger' : 'clean',
        maliciousCount: malicious,
        stats: stats,
      };
    }
  } catch (err) {
    // 404 means VT hasn't scanned this exact URL identifier yet
    return { status: 'unknown', error: err.message };
  }

  return { status: 'clean', stats: null };
}

module.exports = {
  checkGoogleWebRisk,
  checkVirusTotal,
};
