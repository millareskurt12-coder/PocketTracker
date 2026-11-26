import 'package:material_ui/material_ui.dart';

class PocketTrackerLogo extends StatelessWidget {
  const PocketTrackerLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/pocket_tracker_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'PocketTracker wallet logo',
    );
  }
}
