import 'package:flutter/material.dart';

import '../utils/expiration_utils.dart';

class PantryStatusBadge extends StatelessWidget {
  const PantryStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final ExpirationStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status.icon,
            size: compact ? 13 : 15,
            color: status.foregroundColor,
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: status.foregroundColor,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 11.5 : 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
