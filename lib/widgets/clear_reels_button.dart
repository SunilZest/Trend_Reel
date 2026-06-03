import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

/// Debug widget: shows a confirmation dialog and clears reels when confirmed.
class ClearReelsButton extends StatelessWidget {
  const ClearReelsButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
      child: const Text('Clear Reels (debug)'),
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirm'),
            content: const Text('Permanently delete all reels? This cannot be undone.'),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
            ],
          ),
        );
        if (confirmed != true) return;

        final svc = FirestoreService();
        try {
          await svc.clearReels();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All reels cleared')));
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to clear reels: $e')));
          }
        }
      },
    );
  }
}
