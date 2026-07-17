import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';

/// Shown right after signup (and on every app launch until the
/// address is verified). Lets the user resend the verification email
/// and periodically re-checks Firebase in the background so the app
/// moves on to the home dashboard automatically once verified —
/// no manual refresh needed.
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  Timer? _pollTimer;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    // Poll every 5 seconds for the user having verified their email
    // in another tab/app, instead of requiring a manual button tap.
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      context.read<AuthProvider>().checkEmailVerified();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _resend() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.resendVerificationEmail();
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification email sent.')),
      );
      setState(() => _resendCooldown = 30);
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_resendCooldown <= 1) {
          timer.cancel();
          setState(() => _resendCooldown = 0);
        } else {
          setState(() => _resendCooldown -= 1);
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Could not resend email')),
      );
    }
  }

  Future<void> _checkNow() async {
    final auth = context.read<AuthProvider>();
    final verified = await auth.checkEmailVerified();
    if (!mounted) return;
    if (!verified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not verified yet. Please check your inbox.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final email = auth.firebaseUser?.email ?? auth.userModel?.email ?? 'your email';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.accentYellow.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_unread_outlined,
                  color: AppColors.accentYellow,
                  size: 44,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Verify your email',
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                "We've sent a verification link to\n$email",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondaryLight,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "This screen will move on automatically once you've verified.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: auth.isBusy ? null : _checkNow,
                child: auth.isBusy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text("I've Verified My Email"),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _resendCooldown > 0 ? null : _resend,
                child: Text(
                  _resendCooldown > 0
                      ? 'Resend available in ${_resendCooldown}s'
                      : 'Resend Verification Email',
                ),
              ),
              TextButton(
                onPressed: () => context.read<AuthProvider>().signOut(),
                child: Text(
                  'Use a different account',
                  style: GoogleFonts.poppins(color: AppColors.textSecondaryLight),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
