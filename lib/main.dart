
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

const String kCatalogUrl =
    'https://raw.githubusercontent.com/Karamshee/freedom-anime-catalog/main/catalog.json';

void main() => runApp(const FreedomAnimeApp());

class FreedomAnimeApp extends StatelessWidget {
  const FreedomAnimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Freedom Anime',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1015),
        cardColor: const Color(0xFF171A22),
      ),
      home: const CatalogHomePage(),
    );
  }
}

class CatalogHomePage extends StatefulWidget {
  const CatalogHomePage({super.key});

  @override
  State<CatalogHomePage> createState() => _CatalogHomePageState();
}

class _CatalogHomePageState extends State<CatalogHomePage> {
  Map<String, dynamic>? tutorial;
    final List> animeList = [];
  String query = '';
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchCatalog();
  }

  Future<void> fetchCatalog() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await http.get(Uri.parse(kCatalogUrl));
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final rawList = data['anime'];
      final List<dynamic> items =
          rawList is List<dynamic> ? rawList : <dynamic>[];
            final rawAnime = items
          .whereType()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final rawTutorial = data['tutorial'];
      setState(() {
        tutorial = rawTutorial is Map
            ? Map<String, dynamic>.from(rawTutorial)
            : null;
        animeList
          ..clear()
          ..addAll(rawAnime);
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Catalog load nahi hua: $e';
        loading = false;
      });
    }
  }

  Future<void> openExternal(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link open nahi ho saka')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = animeList.where((item) {
      final title = (item['title'] ?? '').toString().toLowerCase();
      return title.contains(query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Freedom Anime'),
        actions: [
          IconButton(onPressed: fetchCatalog, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: fetchCatalog,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (tutorial != null)
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.play_circle_fill,
                    color: Colors.redAccent,
                    size: 36,
                  ),
                  title: Text(tutorial!['title']?.toString() ?? 'How to Use'),
                  subtitle: const Text('Tap to open YouTube guide'),
                  onTap: () => openExternal(tutorial!['url']?.toString()),
                ),
              ),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => setState(() => query = val),
            ),
            const SizedBox(height: 12),
            if (loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (error != null)
              Center(child: Text(error!))
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.62,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Image.network(
                            item['poster']?.toString() ?? '',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.movie, size: 40),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title']?.toString() ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(34),
                                ),
                                onPressed: () =>
                                    openExternal(item['code_url']?.toString()),
                                child: const Text(
                                  'Get Access Code',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              const SizedBox(height: 4),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(34),
                                ),
                                onPressed: () =>
                                    openExternal(item['bot_url']?.toString()),
                                child: const Text(
                                  'Watch Here',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
