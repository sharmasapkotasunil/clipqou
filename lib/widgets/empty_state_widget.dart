import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final bool linkNotFound;

  const EmptyStateWidget({
    super.key,
    required this.linkNotFound,
  });

  @override
  Widget build(BuildContext context) {
    String message;

    if (linkNotFound) {
      message = "Cannot find, please try any other link";
    } else {
      message = "Enter code or link";
    }

    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: linkNotFound
              ? Colors.redAccent.withOpacity(0.8)
              : Colors.white.withOpacity(0.6),
          fontSize: 18,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}