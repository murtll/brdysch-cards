import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/brdysch_theme.dart';

class BrdyschLogo extends StatelessWidget {
  const BrdyschLogo({super.key, this.height = 18});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/brdysch_logo.svg',
      height: height,
      colorFilter: ColorFilter.mode(context.bc.ink, BlendMode.srcIn),
    );
  }
}
