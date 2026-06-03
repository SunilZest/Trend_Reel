import 'package:flutter/material.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  Widget _statItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 44, backgroundImage: NetworkImage('https://picsum.photos/200')),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FlutterDeveloper', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 6),
                    Text('@dev', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54)),
                    const SizedBox(height: 8),
                    Text('Flutter enthusiast • loves building UIs • coffee addict', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black87)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem(context, 'Posts', '24'),
              _statItem(context, 'Followers', '1.2k'),
              _statItem(context, 'Following', '180'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Edit profile'),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {},
                child: const Icon(Icons.settings),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),
          Text('Recent posts', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          // Dummy posts
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: List.generate(9, (i) {
              return Container(
                color: Colors.grey[300],
                child: Center(child: Icon(Icons.play_arrow, color: Colors.grey[700])),
              );
            }),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
