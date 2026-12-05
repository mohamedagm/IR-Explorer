import 'package:flutter/material.dart';
import 'package:ir_explorer/core/ir/corpus_manager.dart';
import 'package:ir_explorer/core/ir/index_builder.dart';
import 'package:ir_explorer/core/ir/inverted_index.dart';
import 'package:ir_explorer/core/ir/soundex.dart';
import 'package:ir_explorer/core/services/stemmer.dart';
import 'package:ir_explorer/core/services/stopwords.dart';
import 'package:ir_explorer/core/services/tokenizer.dart';
import 'package:ir_explorer/features/main_shell/presentation/views/main_shell_view.dart';

import 'package:ir_explorer/features/education/presentation/widgets/lab_console.dart';
import 'package:ir_explorer/features/education/presentation/widgets/lab_controls.dart';
import 'package:ir_explorer/features/education/presentation/widgets/lab_info_panel.dart';
import 'package:ir_explorer/features/education/presentation/widgets/lab_stepper_header.dart';

class EducationalView extends StatefulWidget {
  const EducationalView({super.key});

  @override
  State<EducationalView> createState() => _EducationalViewState();
}

class _EducationalViewState extends State<EducationalView> {
  // State variables
  int _currentStep = -1; // -1 means welcome/idle state
  int _highestStepExecuted = -1;
  bool _isProcessing = false;
  bool _isAutoRunning = false;

  final ScrollController _scrollController = ScrollController();
  final Map<int, List<String>> _outputCache = {};
  final List<String> _currentOutputLines = [];

  // IR Data (Cached once built)
  InvertedIndex? _cachedIndex;
  SoundexIndex? _cachedSoundex;

  final List<Map<String, dynamic>> _pipelineSteps = [
    {
      'name': 'Raw Data',
      'icon': Icons.description_rounded,
      'desc': 'Original document corpus.',
    },
    {
      'name': 'Tokens',
      'icon': Icons.segment_rounded,
      'desc': 'Splitting text into searchable units.',
    },
    {
      'name': 'Cleanup',
      'icon': Icons.cleaning_services_rounded,
      'desc': 'Removing stopwords.',
    },
    {
      'name': 'Stemming',
      'icon': Icons.psychology_rounded,
      'desc': 'Reducing words to roots.',
    },
    {
      'name': 'Indexing',
      'icon': Icons.account_tree_rounded,
      'desc': 'Final structure mapping.',
    },
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // --- Logic Methods ---

  Future<void> _startLab() async {
    await _executeStep(0);
  }

  Future<void> _resetLab() async {
    setState(() {
      _currentStep = -1;
      _highestStepExecuted = -1;
      _isProcessing = false;
      _isAutoRunning = false;
      _outputCache.clear();
      _currentOutputLines.clear();
    });
  }

  Future<void> _nextStep() async {
    if (_currentStep < _pipelineSteps.length - 1) {
      await _executeStep(_currentStep + 1);
    }
  }

  Future<void> _previousStep() async {
    if (_currentStep > 0 && !_isProcessing) {
      setState(() {
        _currentStep--;
        _currentOutputLines.clear();
        _currentOutputLines.addAll(_outputCache[_currentStep] ?? []);
      });
    }
  }

  Future<void> _jumpToStep(int index) async {
    if (_isProcessing || index == _currentStep) return;

    if (index <= _highestStepExecuted && _outputCache.containsKey(index)) {
      // Use cache
      setState(() {
        _currentStep = index;
        _currentOutputLines.clear();
        _currentOutputLines.addAll(_outputCache[index] ?? []);
      });
    } else {
      // Execute only the target step direct
      await _executeStep(index);
    }
  }

  Future<void> _runAll() async {
    if (_isProcessing) return;
    _isAutoRunning = true;
    for (int i = _currentStep + 1; i < _pipelineSteps.length; i++) {
      if (!_isAutoRunning) break;
      await _executeStep(i);
    }
    _isAutoRunning = false;
  }

  Future<void> _executeStep(int stepIndex) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _currentStep = stepIndex;
      _currentOutputLines.clear();
    });

    final currentCorpus = CorpusManager.instance.corpus;

    // 1. Generate/Calculate the output lines
    List<String> lines = [];
    switch (stepIndex) {
      case 0: // Raw Data
        currentCorpus.forEach((id, text) => lines.add('Doc $id: $text'));
        break;
      case 1: // Tokenization
        currentCorpus.forEach(
          (id, text) => lines.add('Doc $id Tokens: ${tokenize(text)}'),
        );
        break;
      case 2: // Cleanup
        currentCorpus.forEach((id, text) {
          final tokens = tokenize(text);
          final filtered = removeStopWords(tokens);
          lines.add('Doc $id Filtered: $filtered');
        });
        break;
      case 3: // Stemming
        currentCorpus.forEach((id, text) {
          final tokens = tokenize(text);
          final filtered = removeStopWords(tokens);
          final stemmed = applyStemming(filtered);
          lines.add('Doc $id Stemmed: $stemmed');
        });
        break;
      case 4: // Indexing
        if (_cachedIndex == null) {
          _cachedIndex = buildIndex(currentCorpus);
          _cachedSoundex = SoundexIndex();
          _cachedSoundex!.buildFromInvertedIndex(_cachedIndex!);
        }
        lines.add('✔ Inverted Index entries: ${_cachedIndex!.postings.length}');
        lines.add(
          '✔ Positional Index entries: ${_cachedIndex!.positional.length}',
        );
        lines.add('✔ Soundex Codes: ${_cachedSoundex!.codeToTerms.length}');
        lines.add('');
        lines.add('Laboratory ready for full corpus exploration.');
        break;
    }

    // 2. Typing animation loop
    for (final line in lines) {
      if (!mounted) return;
      setState(() {
        _currentOutputLines.add(line);
      });

      // Auto-scroll
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      }
      await Future.delayed(const Duration(milliseconds: 80));
    }

    // 3. Cache and wrap up
    _outputCache[stepIndex] = lines;
    if (stepIndex > _highestStepExecuted) _highestStepExecuted = stepIndex;

    setState(() {
      _isProcessing = false;
    });

    if (_isAutoRunning && stepIndex < _pipelineSteps.length - 1) {
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  @override
  Widget build(BuildContext context) {
    String stepTitle = 'IR Explorer Lab';
    String stepDesc =
        'Welcome to the Information Retrieval Laboratory. Start the pipeline to see how documents are indexed.';

    if (_currentStep != -1) {
      stepTitle = _pipelineSteps[_currentStep]['name'];
      stepDesc = _pipelineSteps[_currentStep]['desc'];
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('IR Laboratory'),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isProcessing ? null : _resetLab,
            tooltip: 'Reset Lab',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          LabStepperHeader(
            steps: _pipelineSteps,
            currentStep: _currentStep,
            highestStepExecuted: _highestStepExecuted,
            isProcessing: _isProcessing,
            onStepTap: _jumpToStep,
          ),
          const SizedBox(height: 16),
          LabInfoPanel(
            title: stepTitle,
            description: stepDesc,
            isProcessing: _isProcessing,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LabConsole(
              lines: _currentOutputLines,
              scrollController: _scrollController,
            ),
          ),
          LabControls(
            isIdle: _currentStep == -1,
            isProcessing: _isProcessing,
            isLastStep: _currentStep == _pipelineSteps.length - 1,
            onStart: _startLab,
            onPrevious: _previousStep,
            onNext: _nextStep,
            onRunAll: _runAll,
            onExplore: () => MainShellView.of(context)?.setTab(1),
          ),
        ],
      ),
    );
  }
}
