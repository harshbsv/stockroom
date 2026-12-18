// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'design.dart';

class LoadingState extends StatelessWidget {
  const LoadingState({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(semanticsLabel: 'Loading'));
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, description;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 56, horizontal: Design.xl),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Design.border),
      borderRadius: Design.radius,
    ),
    child: Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Design.mint,
          child: Icon(icon, color: Design.teal, size: 28),
        ),
        const SizedBox(height: Design.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: Design.sm),
        Text(description, textAlign: TextAlign.center),
      ],
    ),
  );
}

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? retry;
  const ErrorState(this.message, {super.key, this.retry});
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      children: [
        Row(
          children: [
            const Icon(Icons.error_outline, color: Design.error),
            const SizedBox(width: Design.sm),
            Expanded(
              child: Text(message, style: const TextStyle(color: Design.error)),
            ),
          ],
        ),
        if (retry != null)
          TextButton(onPressed: retry, child: const Text('Retry')),
      ],
    ),
  );
}
