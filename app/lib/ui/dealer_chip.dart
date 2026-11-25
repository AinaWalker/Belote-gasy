import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';

/// Jeton du donneur, comme le bouton « D » au poker.
class DealerChip extends StatelessWidget {
  const DealerChip({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: AppLocalizations.of(context).dealer,
        excludeSemantics: true,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border:
                Border.all(color: const Color(0xFFFFC107), width: size * 0.12),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black45, blurRadius: 2, offset: Offset(0, 1))
            ],
          ),
          child: Text('D',
              style: TextStyle(
                  color: Colors.black,
                  fontSize: size * 0.55,
                  height: 1,
                  fontWeight: FontWeight.w900)),
        ),
      );
}
