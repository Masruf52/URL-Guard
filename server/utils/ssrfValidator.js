const net = require('net');

/**
 * Validates whether a target URL host points to a restricted internal network address (SSRF protection).
 */
function isSsrfSafe(url) {
  try {
    const parsed = new URL(url);
    const host = parsed.hostname.toLowerCase();

    // Block localhost, loopback, metadata services, and internal IP ranges
    if (host === 'localhost' || host === '127.0.0.1' || host === '::1') return false;
    if (host === '169.254.169.254') return false; // AWS/Cloud metadata IP

    if (net.isIP(host)) {
      // Private IPv4 ranges: 10.x.x.x, 172.16-31.x.x, 192.168.x.x
      if (host.startsWith('10.') || host.startsWith('192.168.')) return false;
      if (host.startsWith('172.')) {
        const parts = host.split('.');
        const second = parseInt(parts[1], 10);
        if (second >= 16 && second <= 31) return false;
      }
    }

    return true;
  } catch (err) {
    return false;
  }
}

module.exports = { isSsrfSafe };
