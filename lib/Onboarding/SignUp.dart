import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/Navigation.dart';
import 'package:fintrack_app/Onboarding/SignIn.dart';
import 'package:fintrack_app/Onboarding/auth_ui.dart';
import 'package:fintrack_app/auth.dart';
import 'package:fintrack_app/debug_log.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  void _startLoading() => setState(() => _isLoading = true);

  void _stopLoading() => setState(() => _isLoading = false);

  Future<void> registration() async {
    if (!mounted) return;
    _startLoading();

    try {
      final UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final User? user = userCredential.user;

      await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
        'email': user.email,
        'name': nameController.text.trim(),
        'uid': user.uid,
      });

      await userCredential.user
          ?.updateProfile(displayName: nameController.text.trim());
      await userCredential.user?.reload();

      if (!mounted) return;
      _stopLoading();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Navigation()),
      );
    } on FirebaseAuthException catch (e, st) {
      if (!mounted) return;
      _stopLoading();
      appLog(
        'Email sign-up failed',
        error: '${e.code}: ${e.message}',
        stackTrace: st,
      );

      String errorMessage = 'An error occurred, please try again.';
      if (e.code == 'weak-password') {
        errorMessage = 'Password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Account already exists.';
      } else {
        errorMessage = 'Error: ${e.message}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(errorMessage, style: const TextStyle(fontSize: 16)),
        ),
      );
    }
  }

  Future<void> googleSignIn() async {
    if (!mounted) return;
    _startLoading();

    try {
      await AuthMethods().signInwithGoogle(context);

      if (!mounted) return;
      _stopLoading();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Navigation()),
      );
    } catch (e, st) {
      if (!mounted) return;
      _stopLoading();
      appLog('Google sign-up UI error', error: e, stackTrace: st);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: const Text(
            'Google sign-in failed. Please try again.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
  }

  void _onAppleSignIn() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Apple sign-in is coming soon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AuthScreenShell(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthBackButton(),
                  const SizedBox(height: 20),
                  const AuthPageHeader(
                    title: 'Create Account',
                    subtitle:
                        'Create your account for daily finance updates.',
                  ),
                  const SizedBox(height: 32),
                  AuthTextField(
                    controller: nameController,
                    label: 'Name',
                    hint: 'Enter your name',
                    prefixIcon: CupertinoIcons.person,
                    textInputAction: TextInputAction.next,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Please enter your name'
                        : null,
                  ),
                  const SizedBox(height: 22),
                  AuthTextField(
                    controller: emailController,
                    label: 'Email',
                    hint: 'Enter your email',
                    prefixIcon: CupertinoIcons.mail,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Please enter your email'
                        : null,
                  ),
                  const SizedBox(height: 22),
                  AuthTextField(
                    controller: passwordController,
                    label: 'Password',
                    hint: 'Enter your password',
                    prefixIcon: CupertinoIcons.lock,
                    obscureText: !_isPasswordVisible,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                    suffix: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? CupertinoIcons.eye
                            : CupertinoIcons.eye_slash,
                        color: AuthColors.subtitle,
                      ),
                      onPressed: () => setState(
                        () => _isPasswordVisible = !_isPasswordVisible,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  AuthTextField(
                    controller: confirmPasswordController,
                    label: 'Confirm Password',
                    hint: 'Re-enter your password',
                    prefixIcon: CupertinoIcons.lock,
                    obscureText: !_isConfirmPasswordVisible,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                    suffix: IconButton(
                      icon: Icon(
                        _isConfirmPasswordVisible
                            ? CupertinoIcons.eye
                            : CupertinoIcons.eye_slash,
                        color: AuthColors.subtitle,
                      ),
                      onPressed: () => setState(
                        () => _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  AuthPrimaryButton(
                    label: 'Create Account',
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              registration();
                            }
                          },
                  ),
                  const SizedBox(height: 28),
                  const AuthOrDivider(),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: AuthGoogleButton(
                          compact: true,
                          onPressed: _isLoading ? null : googleSignIn,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AuthAppleButton(
                          onPressed: _isLoading ? null : _onAppleSignIn,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  AuthFooterPrompt(
                    leading: 'Already have an account? ',
                    actionLabel: 'Log in',
                    onAction: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => Signin()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_isLoading) const AuthLoadingOverlay(),
      ],
    );
  }
}