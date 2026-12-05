import 'package:flutter/material.dart';
import 'package:ir_explorer/core/ir/index_builder.dart';

import 'package:ir_explorer/core/ir/retrieval/phrase_retrieval.dart';
import 'package:ir_explorer/core/ir/soundex.dart';
import 'package:ir_explorer/core/ir/inverted_index.dart';
import 'package:ir_explorer/core/ir/corpus_manager.dart';
import 'package:ir_explorer/core/services/stemmer.dart';
import 'package:ir_explorer/core/services/stopwords.dart';
import 'package:ir_explorer/core/services/tokenizer.dart';
import 'package:ir_explorer/features/search/presentation/widgets/drop_down_button.dart';
import 'package:ir_explorer/features/search/presentation/widgets/query_result.dart';
import 'package:ir_explorer/features/search/presentation/widgets/query_steps.dart';
import 'package:ir_explorer/core/widgets/section_header.dart';
import 'package:ir_explorer/features/search/presentation/widgets/search_input_section.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late InvertedIndex index;
  late SoundexIndex soundexIndex;

  final queryController = TextEditingController();
  final excludeController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  SearchMode mode = SearchMode.booleanAnd;
  Set<int> results = {};
  Set<String> highlightTerms = {};

  final List<String> querySteps = [];
  bool isProcessing = false;
  bool isStepsExpanded = true;
  bool isInitial = true;

  @override
  void initState() {
    super.initState();
    _rebuildIndices();
    CorpusManager.instance.corpusNotifier.addListener(_rebuildIndices);
  }

  void _rebuildIndices() {
    index = buildIndex(CorpusManager.instance.corpus);
    soundexIndex = SoundexIndex();
    soundexIndex.buildFromInvertedIndex(index);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    CorpusManager.instance.corpusNotifier.removeListener(_rebuildIndices);
    queryController.dispose();
    excludeController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> executeSearch() async {
    final query = queryController.text.trim();
    final exclude = excludeController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() => isInitial = false);
    
    // Execute the story and compute the final results simultaneously
    final (res, hTerms) = await runQueryStory(query, exclude);

    setState(() {
      results = res;
      highlightTerms = hTerms;
      isProcessing = false;
      isStepsExpanded = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutQuart,
      );
    });
  }

  Future<(Set<int>, Set<String>)> runQueryStory(String query, String exclude) async {
    querySteps.clear();
    setState(() {
      isProcessing = true;
      isStepsExpanded = true;
      results.clear();
    });

    Future<void> addStep(String text) async {
      setState(() => querySteps.add(text));
      await Future.delayed(const Duration(milliseconds: 300));
    }

    await addStep('1. Input: "$query"');

    final tokens = tokenize(query);
    await addStep('2. Tokenization: Splitting text into terms.\n   → $tokens');

    final afterStopWords = removeStopWords(tokens);
    final removed = tokens.length - afterStopWords.length;
    if (removed > 0) {
      await addStep(
        '3. Stop-words: Removed $removed non-informative word(s).\n   → $afterStopWords',
      );
    } else {
      await addStep(
        '3. Stop-words: No non-informative words detected.\n   → $afterStopWords',
      );
    }

    final afterStemming = applyStemming(afterStopWords);
    await addStep(
      '4. Stemming: Reducing terms to linguistic roots.\n   → $afterStemming',
    );

    Set<int> res = {};
    Set<String> hTerms = {};

    switch (mode) {
      case SearchMode.booleanAnd:
        hTerms = afterStemming.toSet();
        final buffer = StringBuffer('5. Execution (AND): Intersecting document sets for each term.');
        Set<int>? andRes;
        for (final term in afterStemming) {
          final docs = index.getDocs(term);
          buffer.write('\n   • Term "$term" found in docs: $docs');
          andRes = andRes == null ? {...docs} : andRes.intersection(docs);
        }
        res = andRes ?? {};
        buffer.write('\n   • Intersection Result: $res');
        await addStep(buffer.toString());
        break;

      case SearchMode.booleanOr:
        hTerms = afterStemming.toSet();
        final buffer = StringBuffer('5. Execution (OR): Union of document sets for each term.');
        for (final term in afterStemming) {
          final docs = index.getDocs(term);
          buffer.write('\n   • Term "$term" found in docs: $docs');
          res.addAll(docs);
        }
        buffer.write('\n   • Union Result: $res');
        await addStep(buffer.toString());
        break;

      case SearchMode.booleanNot:
        hTerms = afterStemming.toSet();
        if (exclude.isEmpty) {
          await addStep('5. Execution (NOT): No exclude term provided. Aborting.');
          break;
        }
        final buffer = StringBuffer('5. Execution (NOT): Filtering excluded terms.');
        final includeDocs = <int>{};
        for (final term in afterStemming) {
          final docs = index.getDocs(term);
          includeDocs.addAll(docs);
        }
        buffer.write('\n   • Base documents (Union): $includeDocs');
        
        final excludeStemmed = applyStemming(removeStopWords(tokenize(exclude)));
        final excludeDocs = <int>{};
        for (final term in excludeStemmed) {
          final docs = index.getDocs(term);
          excludeDocs.addAll(docs);
        }
        buffer.write('\n   • Excluded terms $excludeStemmed found in docs: $excludeDocs');
        
        res = includeDocs.difference(excludeDocs);
        buffer.write('\n   • Final Result (Base - Excluded): $res');
        await addStep(buffer.toString());
        break;

      case SearchMode.phrase:
        hTerms = afterStemming.toSet();
        final buffer = StringBuffer('5. Execution (Phrase): Checking positional exact matches.');
        for (final term in afterStemming) {
          final docs = index.getDocs(term);
          buffer.write('\n   • Term "$term" found in docs: $docs');
        }
        res = phraseQuery(index, query);
        buffer.write('\n   • Documents with exact consecutive matching: $res');
        await addStep(buffer.toString());
        break;

      case SearchMode.soundex:
        final buffer = StringBuffer('5. Execution (Soundex): Finding phonetically similar terms.');
        if (tokens.isNotEmpty) {
          final queryTerm = tokens.first;
          final code = soundex(queryTerm);
          buffer.write('\n   • Converted "$queryTerm" to Soundex code: [$code]');
          
          final similarTerms = soundexIndex.searchSimilarTerms(query);
          hTerms = similarTerms.toSet();
          buffer.write('\n   • Searching index for terms matching code [$code]...');
          
          if (similarTerms.isEmpty) {
            buffer.write('\n   • No phonetically similar terms found.');
          } else {
            buffer.write('\n   • Found similar terms: $similarTerms');
            for (final term in similarTerms) {
               final docs = index.getDocs(term);
               buffer.write('\n   • "$term" found in docs: $docs');
               res.addAll(docs);
            }
          }
        }
        await addStep(buffer.toString());
        break;
    }

    await addStep('6. Done: Rendering ${res.length} matched result(s).');
    return (res, hTerms);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            toolbarHeight: 70,
            scrolledUnderElevation: 0,
            backgroundColor: theme.scaffoldBackgroundColor.withValues(
              alpha: 0.9,
            ),
            title: Text(
              'Search Explorer',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.history_rounded),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
            shape: Border(
              bottom: BorderSide(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SearchInputSection(
                    queryController: queryController,
                    excludeController: excludeController,
                    queryHint: _queryHint(),
                    showExcludeField: mode == SearchMode.booleanNot,
                    onSearch: executeSearch,
                    onExampleTap: _applyExample,
                    onChanged: () => setState(() {}),
                    currentMode: mode,
                    onModeChanged: (newMode) {
                      setState(() {
                        mode = newMode;
                        results.clear();
                        querySteps.clear();
                        isInitial = true;
                      });
                    },
                  ),

                  const SizedBox(height: 40),

                  // Search Button
                  SliverScaleButton(
                    onPressed: isProcessing || queryController.text.isEmpty
                        ? null
                        : executeSearch,
                    child: isProcessing
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : const Text(
                            'EXPLORE DATABASE',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                  ),

                  if (querySteps.isNotEmpty) ...[
                    SectionHeader(
                      title: 'QUERY STORY',
                      trailing: TextButton(
                        onPressed: () {
                          setState(() => isStepsExpanded = !isStepsExpanded);
                        },
                        child: Text(isStepsExpanded ? 'HIDE' : 'SHOW'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isStepsExpanded) QuerySteps(querySteps: querySteps),
                  ],

                  if (results.isNotEmpty && !isStepsExpanded) ...[
                    const SizedBox(height: 16),
                    SectionHeader(
                      title: 'SEARCH RESULTS',
                      trailing: Text(
                        '${results.length} found',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          QueryResult(
            results: results, 
            isInitial: isInitial,
            highlightTerms: highlightTerms.toList(),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  void _applyExample(String text) {
    setState(() {
      queryController.text = text;
      isInitial = true;
      executeSearch();
    });
  }



  String _queryHint() {
    final keys = index.postings.keys.toList();
    final example = keys.isNotEmpty ? keys[0] : 'term';
    
    switch (mode) {
      case SearchMode.booleanAnd:
        return 'e.g. $example ${keys.length > 1 ? keys[1] : 'data'}';
      case SearchMode.booleanOr:
        return 'e.g. $example ${keys.length > 1 ? keys[1] : 'data'}';
      case SearchMode.booleanNot:
        return 'e.g. $example';
      case SearchMode.phrase:
        return 'e.g. $example ${keys.length > 1 ? keys[1] : 'data'}';
      case SearchMode.soundex:
        return 'e.g. $example';
    }
  }
}

class SliverScaleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const SliverScaleButton({super.key, this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: onPressed == null ? 0 : 8,
          shadowColor: theme.colorScheme.primary.withValues(alpha: 0.4),
        ),
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}
