import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

/// Контурные иконки 24×24 в стиле Lucide.
enum Ico {
  planet('<circle cx="12" cy="12" r="7"/><path d="M5.6 9.2C3 11 1.6 13 2.2 14.2c1 1.9 5.9 1.4 11-1.1s8.7-6.1 7.7-8c-.6-1.2-2.9-1.4-5.7-.7"/>'),
  bell('<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/>'),
  back('<path d="m12 19-7-7 7-7"/><path d="M19 12H5"/>'),
  grid('<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>'),
  users('<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>'),
  user('<circle cx="12" cy="7" r="4"/><path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/>'),
  server('<rect x="3" y="3" width="18" height="7" rx="2"/><rect x="3" y="14" width="18" height="7" rx="2"/><path d="M7 6.5h.01M7 17.5h.01M11 6.5h6M11 17.5h6"/>'),
  alert('<path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3"/><path d="M12 9v4"/><path d="M12 17h.01"/>'),
  wallet('<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M21 9h-5a3 3 0 0 0 0 6h5"/><path d="M16.500 12h.01"/>'),
  chevronRight('<path d="m9 18 6-6-6-6"/>'),
  chevronDown('<path d="m6 9 6 6 6-6"/>'),
  arrowRight('<path d="M5 12h14"/><path d="m12 5 7 7-7 7"/>'),
  download('<path d="M12 15V3"/><path d="m7 10 5 5 5-5"/><path d="M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"/>'),
  headphones('<path d="M3 14h3a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a9 9 0 0 1 18 0v7a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3"/>'),
  search('<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>'),
  sliders('<path d="M3 6h5M12 6h9M3 12h11M18 12h3M3 18h3M10 18h11M8 4v4M14 10v4M6 16v4"/>'),
  ticket('<path d="M2 9a3 3 0 0 1 0 6v3a1 1 0 0 0 1 1h18a1 1 0 0 0 1-1v-3a3 3 0 0 1 0-6V6a1 1 0 0 0-1-1H3a1 1 0 0 0-1 1Z"/><path d="M13 7v2M13 11v2M13 15v2"/>'),
  shield('<path d="M20 13c0 5-3.500 7.500-7.660 8.950a1 1 0 0 1-.67-.01C7.500 20.500 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.500-1.200 6.240-2.720a1.170 1.170 0 0 1 1.520 0C14.510 3.810 17 5 19 5a1 1 0 0 1 1 1z"/><path d="m9 12 2 2 4-4"/>'),
  check('<path d="M20 6 9 17l-5-5"/>'),
  code('<path d="m18 16 4-4-4-4"/><path d="m6 8-4 4 4 4"/><path d="m14.500 4-5 16"/>'),
  database('<ellipse cx="12" cy="5" rx="8" ry="3"/><path d="M4 5v14c0 1.660 3.580 3 8 3s8-1.340 8-3V5"/><path d="M4 12c0 1.660 3.580 3 8 3s8-1.340 8-3"/>'),
  clock('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>'),
  activity('<path d="M22 12h-4l-3 8L9 4l-3 8H2"/>');

  const Ico(this.body);
  final String body;
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 20, this.color = C.muted});

  final Ico icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="#000" stroke-width="1.8" stroke-linecap="round" '
        'stroke-linejoin="round">${icon.body}</svg>',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
}
