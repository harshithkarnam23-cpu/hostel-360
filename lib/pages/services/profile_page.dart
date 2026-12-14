import 'package:hostel_360/pages/netid_page.dart';
import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/services/session_service.dart';
import 'package:hostel_360/widgets/ad_banner_widget.dart';
import 'package:hostel_360/widgets/segmented_control.dart';
import 'package:material_ui/material_ui.dart';

/// Resident profile, hostel room info, theme switcher, and sign-out page.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.netId,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String netId;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _hasLaundry = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF0B0D10) : const Color(0xFFF8F9FA);
    final cardColor = isDark ? const Color(0xFF13161B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF252A33) : const Color(0xFFE8EAED);
    final foreground =
        isDark ? const Color(0xFFE8EAED) : const Color(0xFF202124);
    final muted = isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368);
    final lowerNetId = widget.netId.toLowerCase();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            color: foreground,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Top Profile Card: Avatar, lowercase NetID, Name, Registration Number
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: foreground,
                      foregroundColor:
                          isDark ? const Color(0xFF09090B) : Colors.white,
                      child: Text(
                        lowerNetId.substring(0, 2),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Harshith Kumar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: foreground,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            lowerNetId,
                            style: TextStyle(fontSize: 13.5, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Divider(height: 24, color: borderColor),
                _DetailRow(
                  label: 'Registration No.',
                  value: 'RA2211003010304',
                  foreground: foreground,
                  muted: muted,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Hostel Details Card: Hostel, Room Number, Mess, Laundry (Yes + Bag No / No)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _DetailRow(
                  label: 'Hostel',
                  value: 'Paari Block',
                  foreground: foreground,
                  muted: muted,
                ),
                Divider(height: 22, color: borderColor),
                _DetailRow(
                  label: 'Room Number',
                  value: '304',
                  foreground: foreground,
                  muted: muted,
                ),
                Divider(height: 22, color: borderColor),
                _DetailRow(
                  label: 'Mess',
                  value: 'Veg / Non-Veg',
                  foreground: foreground,
                  muted: muted,
                ),
                Divider(height: 22, color: borderColor),
                InkWell(
                  onTap: () => setState(() => _hasLaundry = !_hasLaundry),
                  borderRadius: BorderRadius.circular(8),
                  child: _DetailRow(
                    label: 'Laundry',
                    value: _hasLaundry ? 'Yes' : 'No',
                    foreground: foreground,
                    muted: muted,
                  ),
                ),
                if (_hasLaundry) ...[
                  Divider(height: 22, color: borderColor),
                  _DetailRow(
                    label: 'Bag Number',
                    value: 'LB-204',
                    foreground: foreground,
                    muted: muted,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Theme / Appearance Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 10),
                HairlineSegmentedControl<ThemeMode>(
                  options: const [
                    (value: ThemeMode.system, label: 'Auto'),
                    (value: ThemeMode.light, label: 'Light'),
                    (value: ThemeMode.dark, label: 'Dark'),
                  ],
                  value: widget.themeMode,
                  onChanged: (next) {
                    SessionService.saveThemeMode(next);
                    widget.onThemeModeChanged(next);
                  },
                ),
              ],
            ),
          ),

        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (AdService.adsEnabled)
              const AdBannerWidget(slot: AdBannerSlot.profile),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    await SessionService.clearSession();
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute<void>(builder: (_) => const NetIdPage()),
                      (_) => false,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: const Text(
                    'Sign out',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.foreground,
    required this.muted,
  });

  final String label;
  final String value;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13.5, color: muted),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ],
    );
  }
}
