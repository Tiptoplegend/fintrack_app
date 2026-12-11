import 'package:fintrack_app/Api/firebase_api.dart';
import 'package:fintrack_app/Onboarding/Welcome.dart';
import 'package:fintrack_app/components/page_header.dart';
import 'package:fintrack_app/providers/HelpScreen.dart';
import 'package:fintrack_app/services/notification_settings_service.dart';
import 'package:fintrack_app/providers/theme_provider.dart';
import 'package:fintrack_app/security/app_lock_settings_screen.dart';
import 'package:fintrack_app/providers/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fintrack_app/theme/app_icon.dart';
import 'package:fintrack_app/theme/app_scroll_behavior.dart';
import 'package:provider/provider.dart';

/// Shared brand tokens for settings UI.
abstract final class _SettingsColors {
  static const brandDark = AppColors.brandDark;
  static const brandGreen = AppColors.brandGreen;
}

String _themeModeLabel(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'Match device',
  };
}

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return SettingsSubpageScaffold(
      title: 'Appearance',
      subtitle: 'Choose how Fundelyn looks on this device.',
      child: SettingsGroupedCard(
        children: [
          _ThemeOptionTile(
            icon: CupertinoIcons.sun_max,
            title: 'Light',
            selected: themeProvider.themeMode == ThemeMode.light,
            onTap: () => themeProvider.setTheme(ThemeMode.light),
          ),
          _ThemeOptionTile(
            icon: CupertinoIcons.moon,
            title: 'Dark',
            selected: themeProvider.themeMode == ThemeMode.dark,
            onTap: () => themeProvider.setTheme(ThemeMode.dark),
          ),
          _ThemeOptionTile(
            icon: CupertinoIcons.device_phone_portrait,
            title: 'Match device',
            subtitle: 'Follow system light or dark mode',
            selected: themeProvider.themeMode == ThemeMode.system,
            onTap: () => themeProvider.setTheme(ThemeMode.system),
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _settings = NotificationSettingsService.instance;
  bool _loading = true;
  NotificationPreferences _prefs = const NotificationPreferences(
    masterEnabled: true,
    morningEnabled: true,
    afternoonEnabled: true,
    eveningEnabled: true,
    morningMinutes: NotificationSettingsService.defaultMorningMinutes,
    afternoonMinutes: NotificationSettingsService.defaultAfternoonMinutes,
    eveningMinutes: NotificationSettingsService.defaultEveningMinutes,
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await _settings.loadPreferences();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _loading = false;
    });
  }

  Future<void> _onMasterToggle(bool value) async {
    await _settings.setMasterEnabled(value);
    if (value) {
      await FirebaseApi.instance.initNotifications(requestPermission: true);
    } else {
      await FirebaseApi.instance.disablePushInApp();
    }
    await _reloadPrefs();
  }

  Future<void> _reloadPrefs() async {
    final prefs = await _settings.loadPreferences();
    if (!mounted) return;
    setState(() => _prefs = prefs);
  }

  Future<void> _onSlotToggle(ReminderSlot slot, bool value) async {
    await _settings.setSlotEnabled(slot, value);
    await _reloadPrefs();
  }

  Future<void> _pickTime(ReminderSlot slot) async {
    final minutes = _prefs.slotMinutes(slot);
    final initial = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: _SettingsColors.brandGreen,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;
    final total = picked.hour * 60 + picked.minute;
    await _settings.setSlotTime(slot, total);
    await _reloadPrefs();
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final divider = Theme.of(context).dividerColor;

    if (_loading) {
      return const SettingsSubpageScaffold(
        title: 'Notifications',
        subtitle: 'Budget alerts and reminders.',
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CupertinoActivityIndicator(),
          ),
        ),
      );
    }

    return SettingsSubpageScaffold(
      title: 'Notifications',
      subtitle: 'Budget alerts and daily check-ins.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsGroupedCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppIcon(CupertinoIcons.bell, size: 24),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Allow notifications',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Push alerts from Fundelyn (morning, afternoon, evening). Budget limit warnings too.',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: muted,
                                      height: 1.35,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _prefs.masterEnabled,
                      activeThumbColor: _SettingsColors.brandGreen,
                      onChanged: _onMasterToggle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_prefs.masterEnabled) ...[
            const SizedBox(height: 20),
            const _SectionLabel('Daily reminders'),
            const SizedBox(height: 10),
            SettingsGroupedCard(
              children: [
                for (var i = 0; i < ReminderSlot.values.length; i++)
                  _ReminderSlotRow(
                    slot: ReminderSlot.values[i],
                    prefs: _prefs,
                    showDivider: i < ReminderSlot.values.length - 1,
                    dividerColor: divider,
                    muted: muted,
                    onToggle: _onSlotToggle,
                    onPickTime: _pickTime,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Turn off times you do not want. Your choices sync to your account for push delivery.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: muted,
                      height: 1.35,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReminderSlotRow extends StatelessWidget {
  const _ReminderSlotRow({
    required this.slot,
    required this.prefs,
    required this.showDivider,
    required this.dividerColor,
    required this.muted,
    required this.onToggle,
    required this.onPickTime,
  });

  final ReminderSlot slot;
  final NotificationPreferences prefs;
  final bool showDivider;
  final Color dividerColor;
  final Color muted;
  final Future<void> Function(ReminderSlot slot, bool value) onToggle;
  final Future<void> Function(ReminderSlot slot) onPickTime;

  @override
  Widget build(BuildContext context) {
    final enabled = prefs.slotEnabled(slot);
    final timeLabel =
        NotificationSettingsService.formatMinutes(prefs.slotMinutes(slot));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  prefs.slotLabel(slot),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Switch(
                value: enabled,
                activeThumbColor: _SettingsColors.brandGreen,
                onChanged: prefs.masterEnabled
                    ? (v) => onToggle(slot, v)
                    : null,
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: enabled ? () => onPickTime(slot) : null,
                child: Text(
                  timeLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: enabled
                        ? _SettingsColors.brandGreen
                        : muted,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: dividerColor, indent: 16),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: ScaffoldBackground(
          child: SafeArea(
            child: CustomScrollView(
              primary: false,
              physics: const FintrackScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const _SettingsBackBar(),
                const FintrackPageHeader(
                  title: 'Settings',
                  subtitle: 'Profile and preferences.',
                  padding: EdgeInsets.fromLTRB(0, 4, 0, 16),
                ),
              const _UserProfileCard(),
              const SizedBox(height: 24),
              const _SectionLabel('Preferences'),
              const SizedBox(height: 10),
              SettingsGroupedCard(
                children: [
                  _SettingsNavTile(
                    icon: CupertinoIcons.paintbrush,
                    title: 'Appearance',
                    subtitle: _themeModeLabel(themeMode),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ThemeSettingsScreen(),
                      ),
                    ),
                  ),
                  _SettingsNavTile(
                    icon: CupertinoIcons.bell,
                    title: 'Notifications',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsPage(),
                      ),
                    ),
                  ),
                  _SettingsNavTile(
                    icon: CupertinoIcons.lock,
                    title: 'Screen lock',
                    subtitle: 'PIN when reopening the app',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AppLockSettingsScreen(),
                      ),
                    ),
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _SectionLabel('Support'),
              const SizedBox(height: 10),
              SettingsGroupedCard(
                children: [
                  _SettingsNavTile(
                    icon: CupertinoIcons.question_circle,
                    title: 'Help',
                    subtitle: 'Budgets, goals, and tips',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HelpScreen()),
                    ),
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: 28),
                _LogoutButton(
                  onTap: () => showLogoutBottomSheet(context),
                ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsBackBar extends StatelessWidget {
  const _SettingsBackBar();

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: AppIcon(CupertinoIcons.back, size: 26, color: muted),
          tooltip: 'Back',
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45);

    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: muted,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
      ),
    );
  }
}

/// Bordered settings card used on settings and sub-pages.
class SettingsGroupedCard extends StatelessWidget {
  const SettingsGroupedCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);
    final fill = isDark ? AppColors.darkCard : Colors.white;

    return Material(
      color: fill,
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

/// Shared layout for settings drill-down screens.
class SettingsSubpageScaffold extends StatelessWidget {
  const SettingsSubpageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: ScaffoldBackground(
          child: SafeArea(
          child: CustomScrollView(
            primary: false,
            physics: const FintrackScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const _SettingsBackBar(),
                    FintrackPageHeader(
                      title: title,
                      subtitle: subtitle,
                      padding: const EdgeInsets.fromLTRB(0, 4, 0, 20),
                    ),
                    child,
                  ]),
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _SettingsNavTile extends StatelessWidget {
  const _SettingsNavTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5);
    final divider = Theme.of(context).dividerColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.vertical(
            top: showDivider ? Radius.zero : const Radius.circular(16),
            bottom: showDivider ? Radius.zero : const Radius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                AppIcon(icon, size: 24),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: muted,
                                height: 1.25,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                AppIcon(CupertinoIcons.chevron_right, size: 20, color: muted),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: divider, indent: 16),
      ],
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5);
    final divider = Theme.of(context).dividerColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                AppIcon(icon, size: 24),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: muted,
                                height: 1.25,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                AppIcon(
                  selected
                      ? CupertinoIcons.check_mark_circled_solid
                      : CupertinoIcons.circle,
                  size: 24,
                  color: selected
                      ? _SettingsColors.brandGreen
                      : muted.withValues(alpha: 0.45),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: divider, indent: 16),
      ],
    );
  }
}

class _UserProfileCard extends StatelessWidget {
  const _UserProfileCard();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final username = user.displayName?.trim();
    final displayName =
        (username != null && username.isNotEmpty) ? username : 'Fundelyn user';
    final email = user.email;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_SettingsColors.brandDark, _SettingsColors.brandGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _SettingsColors.brandDark.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 2),
            ),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white24,
              backgroundImage: user.photoURL != null
                  ? NetworkImage(user.photoURL!)
                  : const AssetImage('assets/images/icons8-user-48 (1).png')
                      as ImageProvider,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  email ?? 'Signed in',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark
        ? const Color(0xFFE57373).withValues(alpha: 0.35)
        : const Color(0xFFFFCDD2);

    return Material(
      color: isDark
          ? const Color(0xFF2A1C1C)
          : const Color(0xFFFFEBEE),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                CupertinoIcons.square_arrow_right,
                size: 20,
                color: Colors.red.shade700,
              ),
              const SizedBox(width: 8),
              Text(
                'Log out',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showLogoutBottomSheet(BuildContext context) {
  final theme = Theme.of(context);
  final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Log out?',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You’ll need to sign in again to access your data.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const Welcomepage()),
                  (route) => false,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: _SettingsColors.brandGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Log out'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
    },
  );
}