import 'package:fintrack_app/Forgetpassword.dart';
import 'package:fintrack_app/Navigation.dart';
import 'package:fintrack_app/Onboarding/SignUp.dart';
import 'package:fintrack_app/Onboarding/auth_ui.dart';
import 'package:fintrack_app/auth.dart';
import 'package:fintrack_app/debug_log.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Signin extends StatefulWidget {
  const Signin({super.key});

  @override
  State<Signin> createState() => _SigninState();
}

class _SigninState extends State<Signin> {
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String email = '';
  String password = '';

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _startLoading() => setState(() => _isLoading = true);

  void _stopLoading() => setState(() => _isLoading = false);

  Future<void> userLogin() async {
    if (!mounted) return;
    _startLoading();

    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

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
        'Email login failed',
        error: '${e.code}: ${e.message}',
        stackTrace: st,
      );

      String errorMessage = 'An error occurred, please try again.';
      if (e.code == 'user-not-found') {
        errorMessage = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Wrong password provided.';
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
      appLog('Google sign-in UI error', error: e, stackTrace: st);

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
                    title: 'Welcome Back',
                    subtitle: 'Sign in to continue to Fundelyn.',
                  ),
                  const SizedBox(height: 32),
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
                    textInputAction: TextInputAction.done,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Please enter your password'
                        : null,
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
                  const SizedBox(height: 12),
                  AuthTextLink(
                    text: 'Forgot Password?',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Forgetpassword(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  AuthPrimaryButton(
                    label: 'Log In',
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              email = emailController.text.trim();
                              password = passwordController.text.trim();
                              userLogin();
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
                          onPressed: _isLoading
                              ? null
                              : () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Apple sign-in is coming soon.',
                                      ),
                                    ),
                                  );
                                },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  AuthFooterPrompt(
                    leading: "Don't have an account? ",
                    actionLabel: 'Sign up',
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignUpPage(),
                        ),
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