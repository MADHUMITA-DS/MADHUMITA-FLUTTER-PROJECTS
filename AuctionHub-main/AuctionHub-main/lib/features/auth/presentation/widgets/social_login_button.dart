import 'package:flutter/material.dart';

class SocialLoginButton extends StatelessWidget {
  final String provider;
  final VoidCallback onPressed;

  const SocialLoginButton({
    super.key,
    required this.provider,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getProviderConfig(provider);

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(config.icon, size: 24, color: config.color),
          const SizedBox(width: 12),
          Text(
            'Continue with ${config.name}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  SocialProviderConfig _getProviderConfig(String provider) {
    switch (provider) {
      case 'google':
        return SocialProviderConfig(
          name: 'Google',
          icon: Icons.g_mobiledata,
          color: const Color(0xFFDB4437),
        );
      case 'facebook':
        return SocialProviderConfig(
          name: 'Facebook',
          icon: Icons.facebook,
          color: const Color(0xFF1877F2),
        );
      case 'apple':
        return SocialProviderConfig(
          name: 'Apple',
          icon: Icons.apple,
          color: Colors.black,
        );
      default:
        return SocialProviderConfig(
          name: 'Social',
          icon: Icons.login,
          color: Colors.grey,
        );
    }
  }
}

class SocialProviderConfig {
  final String name;
  final IconData icon;
  final Color color;

  SocialProviderConfig({
    required this.name,
    required this.icon,
    required this.color,
  });
}
