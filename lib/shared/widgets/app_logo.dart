import 'package:material_ui/material_ui.dart';

/// Displays the unaltered circular `assets/logo.png` used on Splash, Login, and About.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 132,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Image.asset(
          'assets/logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

