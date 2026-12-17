import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../models/bookmark_section.dart';

class SectionBrandIcon extends StatelessWidget {
  const SectionBrandIcon({
    super.key,
    required this.section,
    this.size = 24,
    this.dimmed = false,
  });

  final BookmarkSection section;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final assetPath = section == BookmarkSection.youtube
        ? 'assets/icons/youtube.svg'
        : 'assets/icons/chrome.svg';
    final label = section == BookmarkSection.youtube ? 'YouTube' : 'Chrome';

    final svg = SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      semanticsLabel: label,
    );

    if (!dimmed) return svg;
    return Opacity(opacity: 0.55, child: svg);
  }
}
