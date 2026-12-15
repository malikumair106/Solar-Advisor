import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/supabase_database.dart';
import '../providers/user_provider.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import 'products_screen.dart' show currentSolarPalette;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  // Home screen ka selected colour scheme automatically
  late final SolarPalette p = currentSolarPalette();

  late final AnimationController _enter;
  late final AnimationController _pulse;
  late final AnimationController _spin;

  static const Color dangerRed = Color(0xFFE5383B);

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _enter.dispose();
    _pulse.dispose();
    _spin.dispose();
    super.dispose();
  }

  // ---------- Helpers ----------
  void showSnack(BuildContext context, String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? Colors.red : (p.dark ? p.surface : p.deep),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  RoundedRectangleBorder get dialogShape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(26));

  TextStyle get dialogTitleStyle => TextStyle(
        color: p.text,
        fontWeight: FontWeight.w800,
        fontSize: 18,
      );

  // ---------- Logic (unchanged) ----------
  Future<void> confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: p.surface,
          surfaceTintColor: Colors.transparent,
          shape: dialogShape,
          title: Text('Logout', style: dialogTitleStyle),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: p.sub, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: p.sub, fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await SupabaseDatabase().signOut();

      if (!context.mounted) return;

      context.read<UserProvider>().setUserName('');
      context.read<UserProvider>().setUserEmail('');

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
        (route) => false,
      );
    } on AuthException catch (error) {
      if (!context.mounted) return;

      showSnack(context, error.message, error: true);
    } catch (error) {
      if (!context.mounted) return;

      showSnack(context, 'Logout failed: $error', error: true);
    }
  }

  Future<void> editAccountName(
    BuildContext context,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: p.surface,
          surfaceTintColor: Colors.transparent,
          shape: dialogShape,
          title: Text('Edit Name', style: dialogTitleStyle),
          content: TextField(
            controller: controller,
            cursorColor: p.primary,
            style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: 'Full Name',
              labelStyle: TextStyle(color: p.sub),
              floatingLabelStyle: TextStyle(color: p.primary),
              filled: true,
              fillColor: p.bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.primary, width: 1.6),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: p.sub, fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.dark ? Colors.black : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  Navigator.pop(dialogContext, name);
                }
              },
              child: const Text(
                'Save',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newName == null || !context.mounted) return;

    try {
      await SupabaseDatabase().updateUserName(newName);

      if (!context.mounted) return;

      context.read<UserProvider>().setUserName(newName);

      showSnack(context, 'Name updated successfully!');
    } catch (error) {
      if (!context.mounted) return;

      showSnack(context, 'Update failed: $error');
    }
  }

  // ---------- UI helpers ----------
  Widget reveal(int index, Widget child) {
    final start = (index * 0.09).clamp(0.0, 0.6);
    final end = (start + 0.4).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _enter,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: p.surface,
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: p.border),
      boxShadow: [
        BoxShadow(
          color: (p.dark ? Colors.black : p.deep).withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  Widget iconBubble(IconData icon, Color color, {double size = 22}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }

  Widget roundedIconButton(IconData icon, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Icon(icon, color: p.text, size: 22),
      ),
    );
  }

  Widget buildSectionTitle(String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 36,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [p.accent, p.primary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 11, color: p.sub)),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- Profile hero ----------
  Widget buildProfileHero(String fullName, String email) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: p.hero,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: p.hero.first.withValues(alpha: 0.45),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -50,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.9, end: 1.18).animate(
                  CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                ),
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.accent.withValues(alpha: 0.20),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -60,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Positioned(
              right: 18,
              top: 18,
              child: RotationTransition(
                turns: _spin,
                child: Icon(Icons.wb_sunny_rounded, color: p.accent, size: 44),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) {
                      return Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient:
                              LinearGradient(colors: [p.accent, Colors.white]),
                          boxShadow: [
                            BoxShadow(
                              color: p.accent
                                  .withValues(alpha: 0.30 + _pulse.value * 0.25),
                              blurRadius: 12 + _pulse.value * 12,
                            ),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: CircleAvatar(
                      radius: 46,
                      backgroundColor: p.surface,
                      child: Icon(Icons.person, size: 54, color: p.primary),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mail_outline_rounded,
                            color: p.accent, size: 14),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            email.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Menu ----------
  Widget menuTile({
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            iconBubble(icon, color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: p.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(fontSize: 11, color: p.sub)),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: p.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chevron_right_rounded,
                  color: p.primary, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget menuDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1, color: p.border),
    );
  }

  Widget buildLogoutButton() {
    return Pressable(
      onTap: () => confirmLogout(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: dangerRed.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Logout',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();

    final profile = SupabaseDatabase().getUserProfile();
    final email = provider.userEmail.isNotEmpty
        ? provider.userEmail
        : profile?['email'] ?? 'No email available';

    final fullName = provider.userName.isNotEmpty
        ? provider.userName
        : (profile?['name']?.toString().isNotEmpty == true
              ? profile!['name'].toString()
              : (email.contains('@') ? email.split('@')[0] : 'Solar User'));

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            roundedIconButton(
                Icons.arrow_back_rounded, () => Navigator.pop(context)),
            const SizedBox(width: 12),
            Text(
              'My Profile',
              style: TextStyle(
                color: p.text,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              reveal(0, buildProfileHero(fullName, email)),
              const SizedBox(height: 26),
              reveal(
                1,
                buildSectionTitle('Account', 'Manage your profile and app'),
              ),
              const SizedBox(height: 14),
              reveal(
                2,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: cardDecoration(),
                  child: Column(
                    children: [
                      menuTile(
                        icon: Icons.person_outline,
                        color: p.services[0].first,
                        title: 'Personal Information',
                        subtitle: 'View your account details',
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              backgroundColor: p.surface,
                              surfaceTintColor: Colors.transparent,
                              shape: dialogShape,
                              title: Text('Personal Information',
                                  style: dialogTitleStyle),
                              content: Text(
                                'Name: $fullName\n\nEmail: $email',
                                style: TextStyle(
                                  color: p.text,
                                  height: 1.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: Text(
                                    'Close',
                                    style: TextStyle(
                                      color: p.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      menuDivider(),
                      menuTile(
                        icon: Icons.settings,
                        color: p.services[1].first,
                        title: 'Account Settings',
                        subtitle: 'Edit your name',
                        onTap: () => editAccountName(context, fullName),
                      ),
                      menuDivider(),
                      menuTile(
                        icon: Icons.help_outline,
                        color: p.services[2].first,
                        title: 'Help and Support',
                        subtitle: 'Get help with the app',
                        onTap: () {
                          showSnack(context, 'Help and Support coming soon!');
                        },
                      ),
                      menuDivider(),
                      menuTile(
                        icon: Icons.info_outline,
                        color: p.services[3].first,
                        title: 'About Solar Advisor',
                        subtitle: 'Version and app info',
                        onTap: () {
                          showAboutDialog(
                            context: context,
                            applicationName: 'Solar Advisor',
                            applicationVersion: '1.0.0',
                            applicationLegalese:
                                'Solar energy estimation application.',
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),
              reveal(3, buildLogoutButton()),
            ],
          ),
        ),
      ),
    );
  }
}