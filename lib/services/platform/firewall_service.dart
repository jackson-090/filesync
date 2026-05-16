import 'dart:io';

class FirewallService {
  static bool _checked = false;

  /// Check and optionally add a Windows Firewall rule for this port.
  /// Returns true if the rule exists (or was added successfully).
  static Future<bool> ensureFirewallRule(int port) async {
    if (_checked) return true;
    _checked = true;

    if (!Platform.isWindows) return true;

    // Check if rule already exists
    try {
      final check = await Process.run('netsh', [
        'advfirewall', 'firewall', 'show', 'rule',
        'name=FileSync-Inbound',
      ]);
      if (check.exitCode == 0 &&
          check.stdout.toString().contains('FileSync-Inbound')) {
        return true;
      }
    } catch (_) {}

    // Rule doesn't exist — try to add it (silent if admin)
    try {
      final result = await Process.run('netsh', [
        'advfirewall', 'firewall', 'add', 'rule',
        'name=FileSync-Inbound',
        'dir=in',
        'action=allow',
        'protocol=TCP',
        'localport=$port',
        'enable=yes',
      ]);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Launch elevated command to add firewall rule (UAC prompt).
  /// Returns true if launched successfully.
  static Future<bool> addFirewallRuleElevated(int port) async {
    if (!Platform.isWindows) return true;

    try {
      await Process.run('powershell', [
        '-NoProfile',
        '-Command',
        'Start-Process netsh -ArgumentList '
            '"advfirewall firewall add rule name=FileSync-Inbound '
            'dir=in action=allow protocol=TCP localport=$port enable=yes" '
            '-Verb runas -Wait',
      ]);
      // Verify rule was added
      final check = await Process.run('netsh', [
        'advfirewall', 'firewall', 'show', 'rule',
        'name=FileSync-Inbound',
      ]);
      return check.exitCode == 0 &&
          check.stdout.toString().contains('FileSync-Inbound');
    } catch (_) {
      return false;
    }
  }
}
