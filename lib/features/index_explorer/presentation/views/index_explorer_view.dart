import 'package:flutter/material.dart';
import 'package:ir_explorer/core/ir/corpus_manager.dart';
import 'package:ir_explorer/core/ir/index_builder.dart';
import 'package:ir_explorer/core/ir/inverted_index.dart';
import 'package:ir_explorer/core/ir/soundex.dart';
import 'package:ir_explorer/features/index_explorer/presentation/widgets/index_tile.dart';
import 'package:ir_explorer/features/index_explorer/presentation/views/corpus_manager_view.dart';

class IndexExplorerView extends StatefulWidget {
  const IndexExplorerView({super.key});

  @override
  State<IndexExplorerView> createState() => _IndexExplorerViewState();
}

class _IndexExplorerViewState extends State<IndexExplorerView>
    with SingleTickerProviderStateMixin {
  late InvertedIndex index;
  late SoundexIndex soundexIndex;
  late TabController _tabController;
  final searchController = TextEditingController();

  late List<MapEntry<String, Set<int>>> _allInverted;
  late List<MapEntry<String, Map<int, List<int>>>> _allPositional;
  late List<MapEntry<String, List<String>>> _allSoundex;

  List<MapEntry<String, Set<int>>> _filteredInverted = [];
  List<MapEntry<String, Map<int, List<int>>>> _filteredPositional = [];
  List<MapEntry<String, List<String>>> _filteredSoundex = [];

  @override
  void initState() {
    super.initState();
    _rebuildIndices();
    CorpusManager.instance.corpusNotifier.addListener(_onCorpusChanged);
    _tabController = TabController(length: 3, vsync: this);
  }

  void _onCorpusChanged() {
    if (mounted) {
      setState(() {
        _rebuildIndices();
        _applyFilter(searchController.text);
      });
    }
  }

  void _rebuildIndices() {
    index = buildIndex(CorpusManager.instance.corpus);
    soundexIndex = SoundexIndex();
    soundexIndex.buildFromInvertedIndex(index);

    _allInverted = index.postings.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    _allPositional = index.positional.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    _allSoundex = soundexIndex.codeToTerms.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    _applyFilter(searchController.text);
  }

  void _applyFilter(String filter) {
    if (filter.isEmpty) {
      _filteredInverted = _allInverted;
      _filteredPositional = _allPositional;
      _filteredSoundex = _allSoundex;
    } else {
      final f = filter.toLowerCase();
      _filteredInverted = _allInverted.where((e) => e.key.contains(f)).toList();
      _filteredPositional = _allPositional
          .where((e) => e.key.contains(f))
          .toList();
      _filteredSoundex = _allSoundex
          .where(
            (e) =>
                e.key.toLowerCase().contains(f) ||
                e.value.any((v) => v.toLowerCase().contains(f)),
          )
          .toList();
    }
  }

  @override
  void dispose() {
    CorpusManager.instance.corpusNotifier.removeListener(_onCorpusChanged);
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Index Structures'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_shared_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CorpusManagerView(),
                ),
              );
            },
            tooltip: 'Manage Corpus',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.colorScheme.primary,
          tabs: const [
            Tab(text: 'Inverted'),
            Tab(text: 'Positional'),
            Tab(text: 'Soundex'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              onChanged: (val) {
                setState(() => _applyFilter(val));
              },
              decoration: InputDecoration(
                hintText: 'Search term...',
                prefixIcon: const Icon(Icons.filter_list_rounded),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 20),
                        onPressed: () {
                          searchController.clear();
                          setState(() => _applyFilter(''));
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildListView(
                  _filteredInverted,
                  (entry) => IndexTile(
                    title: entry.key,
                    subtitle: 'Docs: ${entry.value.join(", ")}',
                    badge: '${entry.value.length} posts',
                  ),
                ),
                _buildListView(
                  _filteredPositional,
                  (entry) => IndexTile(
                    title: entry.key,
                    subtitle: entry.value.entries
                        .map((e) => 'D${e.key}:[${e.value.join(",")}]')
                        .join('  '),
                    badge: '${entry.value.length} docs',
                  ),
                ),
                _buildListView(
                  _filteredSoundex,
                  (entry) => IndexTile(
                    title: entry.key,
                    subtitle: entry.value.join(', '),
                    badge: '${entry.value.length} variants',
                    accentColor: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView<T>(List<T> items, Widget Function(T) builder) {
    if (items.isEmpty) {
      return Center(
        child: Opacity(
          opacity: 0.5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2_outlined, size: 48),
              const SizedBox(height: 16),
              const Text('No index entries found'),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      itemBuilder: (context, idx) => builder(items[idx]),
    );
  }
}
