import 'package:flutter/material.dart';

/// Logo + "Welcome / Log in" block on the blue top of the login screen.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  static const _assets = 'assets/figma/login';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 50,
            height: 50,
            child: Image.asset(
              '$_assets/nub_logo.png',
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.79),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Welcome',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.white,
            height: 1.21,
          ),
        ),
        const SizedBox(height: 11),
        const Text(
          'Log in',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1.21,
          ),
        ),
        const SizedBox(height: 37),
      ],
    );
  }
}
