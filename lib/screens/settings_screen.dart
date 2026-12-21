import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../services/app_update.dart';
import '../services/auth_service.dart';
import '../services/avatar_service.dart';
import '../services/checkin_service.dart';
import '../services/site_status_service.dart';
import '../services/task_service.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../widgets/profile_photo.dart';
import '../widgets/ui_kit.dart';
import '../widgets/user_avatar.dart';
import 'server_check_screen.dart';

/// Full screen for Settings & Account preferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Settings & Account'),
      ),
      body: const SettingsTab(showHeader: false),
    );
  }
}

/// Settings tab view that can be embedded either in [SettingsScreen] or in a shell tab.
class SettingsTab extends StatelessWidget {
  final bool showHeader;
  const SettingsTab({super.key, this.showHeader = false});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final profile = auth.profile;
    final themeController = context.watch<ThemeController>();

    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final projectName = profile.primaryProjectName ?? '';
    const order = [AppThemeMode.light, AppThemeMode.regular, AppThemeMode.dark];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      children: [
        if (showHeader) ...[
          const SizedBox(height: 4),
          Text(
            'Settings',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage your account, appearance, and site connectivity.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
          ),
          const SizedBox(height: 18),
        ],

        // ── 1. Profile Overview Card ──────────────────────────────────────────
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(
                    userId: profile.id,
                    name: profile.fullName,
                    size: 56,
                    square: true,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.fullName,
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${profile.username}',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Pill(
                              profile.primaryRole.toUpperCase(),
                              color: AppTheme.accent,
                              icon: Icons.badge_rounded,
                            ),
                            if (projectName.isNotEmpty)
                              Pill(
                                projectName,
                                color: AppTheme.aiColor,
                                icon: Icons.solar_power_rounded,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => showEditProfileDialog(context),
                    icon: const Icon(Icons.edit_rounded, size: 16),
                    label: const Text('Edit profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accent,
                      side: BorderSide(color: AppTheme.accent.withOpacity(0.4)),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => changeProfilePhoto(
                      context,
                      profile.id,
                      profile.fullName,
                    ),
                    icon: const Icon(Icons.photo_camera_rounded, size: 16),
                    label: const Text('Change photo'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accent,
                      side: BorderSide(color: AppTheme.accent.withOpacity(0.4)),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      AvatarService.clear();
                      SiteStatusService.clearCache();
                      context.read<CheckInService>().reset();
                      context.read<TaskStore>().reset();
                      auth.logout();
                    },
                    icon: Icon(Icons.logout_rounded,
                        color: AppTheme.accentRed, size: 16),
                    label: Text(
                      'Log out',
                      style: TextStyle(color: AppTheme.accentRed),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentRed,
                      side:
                          BorderSide(color: AppTheme.accentRed.withOpacity(0.4)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // ── 2. Account Information ──────────────────────────────────────────
        _SectionHeader(
          title: 'Account Information',
          subtitle: 'Profile details from the backend directory',
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _InfoRow(label: 'Account ID', value: '#${profile.id}'),
              const Divider(height: 16),
              _InfoRow(label: 'Username', value: profile.username),
              if (profile.firstName.isNotEmpty || profile.lastName.isNotEmpty) ...[
                const Divider(height: 16),
                _InfoRow(
                  label: 'Full Name',
                  value: profile.fullName,
                ),
              ],
              const Divider(height: 16),
              _InfoRow(
                label: 'Email',
                value: profile.email.isNotEmpty ? profile.email : 'Not set',
              ),
              const Divider(height: 16),
              _InfoRow(
                label: 'Phone',
                value: profile.phone.isNotEmpty ? profile.phone : 'Not set',
              ),
              const Divider(height: 16),
              _InfoRow(label: 'Highest Role', value: profile.primaryRole),
              if (projectName.isNotEmpty) ...[
                const Divider(height: 16),
                _InfoRow(label: 'Assigned Site', value: projectName),
              ],
              const Divider(height: 16),
              _InfoRow(
                label: 'Account Status',
                value: 'Active',
                valueColor: AppTheme.accentGreen,
                valueBadge: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // ── 3. Theme & Appearance ───────────────────────────────────────────
        _SectionHeader(
          title: 'Appearance',
          subtitle: 'Choose how the app looks on this phone',
          icon: Icons.palette_outlined,
        ),
        const SizedBox(height: 10),
        for (final m in order) ...[
          _ThemeTile(
            palette: AppPalette.of(m),
            selected: themeController.mode == m,
            onTap: () => themeController.setMode(m),
          ),
          const SizedBox(height: 10),
        ],

        const SizedBox(height: 24),

        // ── 4. Connectivity & Diagnostics ───────────────────────────────────
        _SectionHeader(
          title: 'Connectivity & Diagnostic',
          subtitle: 'Verify live routes and communication with server',
          icon: Icons.network_check_rounded,
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.dns_rounded, size: 20, color: AppTheme.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Backend Server',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          ApiConfig.base,
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ServerCheckScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                  label: const Text('RUN CONNECTION CHECK'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accent,
                    side: BorderSide(color: AppTheme.accent.withOpacity(0.4)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => AppUpdate.prompt(
                    messenger: ScaffoldMessenger.of(context),
                    manual: true,
                  ),
                  icon: const Icon(Icons.system_update_rounded, size: 16),
                  label: const Text('CHECK FOR APP UPDATE'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accent,
                    side: BorderSide(color: AppTheme.accent.withOpacity(0.4)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // ── 5. Danger Zone / Delete Account ─────────────────────────────────
        _SectionHeader(
          title: 'Danger Zone',
          subtitle: 'Irreversible account settings',
          icon: Icons.warning_amber_rounded,
          isDanger: true,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.accentRed.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.accentRed.withOpacity(0.35),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.accentRed.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_remove_alt_1_rounded,
                      color: AppTheme.accentRed,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delete Account',
                          style: TextStyle(
                            color: AppTheme.accentRed,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Deactivate login & revoke access',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Deactivating your account sets your profile to inactive and blocks all future sign-ins. '
                'Historical DPRs, site-task progress, and evidence records remain preserved for audit compliance. '
                'This action calls POST /api/accounts/me/deactivate/ with confirmation DELETE and clears all local session credentials.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => showDeleteAccountDialog(context),
                  icon: const Icon(Icons.delete_forever_rounded, size: 18),
                  label: const Text(
                    'DELETE ACCOUNT',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDanger;
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? AppTheme.accentRed : AppTheme.textPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: isDanger ? AppTheme.accentRed : AppTheme.accent),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBadge;
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (valueBadge)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (valueColor ?? AppTheme.accentGreen).withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: valueColor ?? AppTheme.accentGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor ?? AppTheme.accentGreen,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
        else
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? AppTheme.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeTile({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      borderColor: selected ? AppTheme.accent : null,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.color(Slot.surface),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppTheme.accent : palette.color(Slot.border),
                width: 2,
              ),
            ),
            child: Center(
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: palette.color(Slot.primary),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  palette.label,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  palette.blurb,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (selected)
            Icon(Icons.check_circle_rounded, color: AppTheme.accent, size: 22)
          else
            Icon(Icons.radio_button_unchecked_rounded,
                color: AppTheme.border, size: 22),
        ],
      ),
    );
  }
}

/// Standalone dialog for account deactivation / deletion.
///
/// Prompts the user to type "DELETE" to confirm. On confirmation,
/// invokes `auth.deleteAccount(confirmation: 'DELETE')`, resets services,
/// pops all routes back to root, and surfaces a snackbar.
Future<void> showDeleteAccountDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _DeleteAccountDialog(),
  );
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  late final TextEditingController _confirmationController;
  bool _isDeleting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _confirmationController = TextEditingController();
  }

  @override
  void dispose() {
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _confirmationController.text.trim();
    final canDelete = text.toUpperCase() == 'DELETE';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppTheme.surfaceCard,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accentRed.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.warning_rounded,
                color: AppTheme.accentRed, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Delete Account',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your account will be deactivated and you will no longer be able to sign in on this device or the web platform.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentRed.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.accentRed.withOpacity(0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppTheme.accentRed, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Type DELETE to confirm account deactivation.',
                      style: TextStyle(
                        color: AppTheme.accentRed,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentRed.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: AppTheme.accentRed,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _confirmationController,
              enabled: !_isDeleting,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
              decoration: InputDecoration(
                labelText: 'Confirmation',
                hintText: 'DELETE',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.accentRed, width: 2),
                ),
              ),
              onChanged: (_) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                } else {
                  setState(() {});
                }
              },
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
          child: Text(
            'CANCEL',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: (!canDelete || _isDeleting)
              ? null
              : () async {
                  setState(() {
                    _isDeleting = true;
                    _errorMessage = null;
                  });

                  final auth = context.read<AuthService>();
                  final err = await auth.deleteAccount(
                    confirmation: _confirmationController.text.trim(),
                  );

                  if (!mounted) return;

                  if (err != null) {
                    setState(() {
                      _isDeleting = false;
                      _errorMessage = err;
                    });
                    return;
                  }

                  // Successfully deleted!
                  Navigator.of(context).pop();

                  // Reset all cached states
                  AvatarService.clear();
                  SiteStatusService.clearCache();
                  try {
                    context.read<CheckInService>().reset();
                  } catch (_) {}
                  try {
                    context.read<TaskStore>().reset();
                  } catch (_) {}

                  if (!context.mounted) return;

                  // Pop any pushed screens to return to root
                  Navigator.of(context).popUntil((r) => r.isFirst);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Your account has been deleted. You can no longer sign in.',
                      ),
                      backgroundColor: AppTheme.accent,
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentRed,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: _isDeleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'DELETE ACCOUNT',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, letterSpacing: 0.8),
                ),
        ),
      ],
    );
  }
}

/// Standalone dialog for updating self-service profile details (PATCH /api/accounts/me/).
Future<void> showEditProfileDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _EditProfileDialog(),
  );
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog();

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _firstController;
  late final TextEditingController _lastController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthService>().profile;
    _firstController = TextEditingController(text: profile?.firstName ?? '');
    _lastController = TextEditingController(text: profile?.lastName ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
  }

  @override
  void dispose() {
    _firstController.dispose();
    _lastController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppTheme.surfaceCard,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.edit_rounded, color: AppTheme.accent, size: 22),
          ),
          const SizedBox(width: 12),
          Text(
            'Edit Profile',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update your contact information. Username and role are assigned by project management.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentRed.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: AppTheme.accentRed,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _firstController,
              enabled: !_isSaving,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'First Name',
                prefixIcon: const Icon(Icons.badge_outlined, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lastController,
              enabled: !_isSaving,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Last Name',
                prefixIcon: const Icon(Icons.badge_outlined, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              enabled: !_isSaving,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                prefixIcon: const Icon(Icons.email_outlined, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              enabled: !_isSaving,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                hintText: '+919876543210',
                prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: Text(
            'CANCEL',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _isSaving
              ? null
              : () async {
                  setState(() {
                    _isSaving = true;
                    _errorMessage = null;
                  });

                  final auth = context.read<AuthService>();
                  final err = await auth.updateProfile(
                    firstName: _firstController.text,
                    lastName: _lastController.text,
                    email: _emailController.text,
                    phone: _phoneController.text,
                  );

                  if (!mounted) return;

                  if (err != null) {
                    setState(() {
                      _isSaving = false;
                      _errorMessage = err;
                    });
                    return;
                  }

                  Navigator.of(context).pop();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Profile updated successfully.'),
                      backgroundColor: AppTheme.accentGreen,
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.onPrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'SAVE CHANGES',
                  style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6),
                ),
        ),
      ],
    );
  }
}
