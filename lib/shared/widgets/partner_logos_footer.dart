import 'package:material_ui/material_ui.dart';

/// Displays the unaltered ISKCON and BBT logos side by side at identical size.
class PartnerLogosFooter extends StatelessWidget {
  const PartnerLogosFooter({
    super.key,
    this.logoSize = 56,
    this.spacing = 28,
  });

  final double logoSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/iskcon_logo.png',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.contain,
          ),
          SizedBox(width: spacing),
          Image.asset(
            'assets/bbt_logo.png',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

/// Top header placing ISKCON logo on the left, BBT logo on the right
/// (both identical size, unaltered), and an optional centered widget (e.g. language toggle).
class PartnerLogosHeader extends StatelessWidget {
  const PartnerLogosHeader({
    super.key,
    this.center,
    this.logoSize = 52,
  });

  final Widget? center;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/iskcon_logo.png',
          width: logoSize,
          height: logoSize,
          fit: BoxFit.contain,
        ),
        Expanded(
          child: Center(
            child: center ?? const SizedBox.shrink(),
          ),
        ),
        Image.asset(
          'assets/bbt_logo.png',
          width: logoSize,
          height: logoSize,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}
