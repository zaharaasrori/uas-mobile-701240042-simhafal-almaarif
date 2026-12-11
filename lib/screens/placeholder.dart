
import 'package:flutter/material.dart';

/// Tampilan sementara untuk fitur yang dikerjakan di hari berikutnya.
class Segera extends StatelessWidget {
  final String fitur;
  final String hari;

  const Segera({
    super.key,
    required this.fitur,
    required this.hari,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        '$fitur\nakan dikerjakan pada $hari.',
        textAlign: TextAlign.center,
      ),
    ),
  );
}
