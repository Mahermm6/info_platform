import 'package:flutter/material.dart';
import 'api_client.dart';

class ArticlesPage extends StatefulWidget {
  final ApiClient api;
  const ArticlesPage({super.key, required this.api});

  @override
  State<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends State<ArticlesPage> {
  Future<List<dynamic>> _load() async {
    final res = await widget.api.get('/api/articles'); // public list expected
    if (res['data'] is List) return res['data'];
    if (res is Map && res['articles'] is List) return res['articles'];
    return (res as dynamic) as List<dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Articles')),
      body: FutureBuilder(
        future: _load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final items = snap.data as List<dynamic>? ?? [];
          if (items.isEmpty) return const Center(child: Text('No articles'));
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (c, i) {
              final a = items[i] as Map<String, dynamic>;
              return ListTile(
                title: Text(a['title']?.toString() ?? 'Untitled'),
                subtitle: Text(a['summary']?.toString() ?? ''),
              );
            },
          );
        },
      ),
    );
  }
}
