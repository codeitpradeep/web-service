import 'dart:convert';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_web_project/main.dart';
import 'package:my_web_project/responsive_layout.dart';
import 'package:my_web_project/theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const LinearGradient _insightGradient = LinearGradient(
    colors: [Color(0xFF5146D8), Color(0xFF8C4CCB), Color(0xFFD64FA5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  String? _boyNachathram;
  String? _girlNachathram;
  Map<String, dynamic>? _matchResult;
  final Map<String, dynamic> _allMatchData = {};
  final ScrollController _pageScrollController = ScrollController();
  final GlobalKey _matchResultKey = GlobalKey();
  bool _isResultShown = false;
  bool _isMatchDataLoading = false;
  bool _showMatchDetails = false;

  final List<String> _nachathramOptions = [
    'அஸ்வினி', //yes
    'பரணி', //yes
    'கார்த்திகை 1ம் பாதம்',
    'கார்த்திகை 2ம் பாதம்',
    'கார்த்திகை 3ம் பாதம்',
    'கார்த்திகை 4ம் பாதம்', //yes
    'ரோகிணி', //yes
    'மிருகசீரிடம் 1ம் பாதம்',
    'மிருகசீரிடம் 2ம் பாதம்',
    'மிருகசீரிடம் 3ம் பாதம்',
    'மிருகசீரிடம் 4ம் பாதம்', //yes
    'திருவாதிரை', //yes
    'புனர்பூசம் 1ம் பாதம்',
    'புனர்பூசம் 2ம் பாதம்',
    'புனர்பூசம் 3ம் பாதம்',
    'புனர்பூசம் 4ம் பாதம்', // yes
    'பூசம்',
    'ஆயிலியம்',
    'மகம்',
    'பூரம்',
    'உத்தரம் 1ம் பாதம்',
    'உத்தரம் 2ம் பாதம்',
    'உத்தரம் 3ம் பாதம்',
    'உத்தரம் 4ம் பாதம்', //yes
    'அஸ்தம்',
    'சித்திரை 1ம் பாதம்',
    'சித்திரை 2ம் பாதம்',
    'சித்திரை 3ம் பாதம்',
    'சித்திரை 4ம் பாதம்', //yes
    'சுவாதி', //yes
    'விசாகம் 1ம் பாதம்',
    'விசாகம் 2ம் பாதம்',
    'விசாகம் 3ம் பாதம்',
    'விசாகம் 4ம் பாதம்', //no
    'அனுஷம்', //no
    'கேட்டை', //no
    'மூலம்', //no
    'பூராடம்', //no
    'உத்திராடம் 1ம் பாதம்',
    'உத்திராடம் 2ம் பாதம்',
    'உத்திராடம் 3ம் பாதம்',
    'உத்திராடம் 4ம் பாதம்',
    'திருவோணம்',
    'அவிட்டம் 1ம் பாதம்',
    'அவிட்டம் 2ம் பாதம்',
    'அவிட்டம் 3ம் பாதம்',
    'அவிட்டம் 4ம் பாதம்',
    'சதயம்',
    'பூரட்டாதி 1ம் பாதம்',
    'பூரட்டாதி 2ம் பாதம்',
    'பூரட்டாதி 3ம் பாதம்',
    'பூரட்டாதி 4ம் பாதம்',
    'உத்திரட்டாதி',
    'ரேவதி',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageScrollController.dispose();
    super.dispose();
  }

  Future<void> _findMatch() async {
    if (_boyNachathram == null ||
        _girlNachathram == null ||
        _isMatchDataLoading) {
      return;
    }

    if (_allMatchData.isEmpty) {
      setState(() {
        _isMatchDataLoading = true;
      });

      try {
        final compressedData = await rootBundle.load(
          'assets/match_data.json.gz',
        );
        final bytes = compressedData.buffer.asUint8List(
          compressedData.offsetInBytes,
          compressedData.lengthInBytes,
        );
        final decodedData = GZipDecoder().decodeBytes(bytes);
        final matchData =
            jsonDecode(utf8.decode(decodedData)) as Map<String, dynamic>;
        _allMatchData.addAll(matchData);
      } catch (error, stackTrace) {
        debugPrint('Failed to load match data: $error\n$stackTrace');
        if (!mounted) return;
        setState(() {
          _isMatchDataLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Match data could not be loaded. Please try again.'),
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _isMatchDataLoading = false;
      });
    }

    final key = '${_boyNachathram}_${_girlNachathram}';
    final poruthamDetailsKey = 'porutham_details_$key';
    final poruthamKey = 'porutham_$key';
    final matchscoreKey = 'matchscore_$key';

    Map<String, dynamic>? newMatchResult;
    if (_allMatchData.containsKey(poruthamDetailsKey) &&
        _allMatchData.containsKey(poruthamKey) &&
        _allMatchData.containsKey(matchscoreKey)) {
      newMatchResult = {
        poruthamDetailsKey: _allMatchData[poruthamDetailsKey],
        poruthamKey: _allMatchData[poruthamKey],
        matchscoreKey: _allMatchData[matchscoreKey],
      };
    }

    setState(() {
      _matchResult = newMatchResult;
      _isResultShown = true;
      _showMatchDetails = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final resultContext = _matchResultKey.currentContext;
      if (mounted && resultContext != null) {
        Scrollable.ensureVisible(
          resultContext,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOutCubic,
          alignment: 0.08,
        );
      }
    });
  }

  Widget _buildMatchResultSection() {
    final result = _matchResult;
    final key = '${_boyNachathram}_${_girlNachathram}';
    final score = result?['matchscore_$key']?.toString();
    final rawSummary = result?['porutham_$key'];
    final summary = rawSummary is Map
        ? Map<String, dynamic>.from(rawSummary)
        : <String, dynamic>{};
    final rawDetails = result?['porutham_details_$key'];
    final details = rawDetails is List ? rawDetails : <dynamic>[];
    final isMobile = ResponsiveLayout.isMobile(context);

    return Padding(
      key: _matchResultKey,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(gradient: _insightGradient),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DATA-BASED MATCH INSIGHTS',
                          style: AppTextStyles.cardTitle.copyWith(
                            color: Colors.white,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Porutham analysis',
                          style: AppTextStyles.sectionTitle.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'பெண்: ${_girlNachathram ?? '—'}  ·  பையன்: ${_boyNachathram ?? '—'}',
                          style: AppTextStyles.cardSubtitle.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      score ?? 'N/A',
                      style: AppTextStyles.cardTitle.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F1FF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5DDFB)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFF7056D8),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AnimatedTextKit(
                            isRepeatingAnimation: false,
                            displayFullTextOnTap: true,
                            animatedTexts: [
                              TypewriterAnimatedText(
                                result == null
                                    ? 'No stored Porutham result is available for this star combination.'
                                    : 'The stored Porutham data shows a score of ${score ?? 'N/A'} across ${details.length} factors. Here is the full breakdown.',
                                speed: const Duration(milliseconds: 18),
                                cursor: '|',
                                textStyle: AppTextStyles.bodyText.copyWith(
                                  color: AppColors.textColor,
                                ),
                              ),
                            ],
                            onFinished: () {
                              if (mounted) {
                                setState(() {
                                  _showMatchDetails = true;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _showMatchDetails && result != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Porutham details',
                                style: AppTextStyles.sectionTitle,
                              ),
                              const SizedBox(height: 8),
                              if (details.isEmpty)
                                const Text(
                                  'Detailed results are not available.',
                                )
                              else if (isMobile)
                                _buildMobilePoruthamTable(details)
                              else
                                _buildPoruthamTable(details),
                              const SizedBox(height: 20),
                              Text(
                                'Overall factors',
                                style: AppTextStyles.sectionTitle,
                              ),
                              const SizedBox(height: 8),
                              if (summary.isEmpty)
                                const Text('Summary details are not available.')
                              else if (isMobile)
                                _buildMobileSummaryTable(summary)
                              else
                                _buildSummaryTable(summary),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoruthamTable(List<dynamic> details) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        dataRowMinHeight: 96,
        dataRowMaxHeight: 160,
        columns: const [
          DataColumn(label: Text('பொருத்தம்')),
          DataColumn(label: Text('முடிவு')),
        ],
        rows: details.whereType<Map>().map((detail) {
          return DataRow(
            cells: [
              DataCell(_buildPoruthamDescription(detail)),
              DataCell(Text(_homeMapValue(detail, 'முடிவு'))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMobilePoruthamTable(List<dynamic> details) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Table(
        border: TableBorder.all(color: AppColors.secondary200),
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1)},
        children: [
          _homeTableRow(const ['பொருத்தம்', 'முடிவு'], isHeader: true),
          ...details.whereType<Map>().map(
            (detail) => TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: _buildPoruthamDescription(detail),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    _homeMapValue(detail, 'முடிவு'),
                    style: AppTextStyles.cardSubtitle.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoruthamDescription(Map detail) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _homeMapValue(detail, 'பொருத்தம்'),
          style: AppTextStyles.cardTitle.copyWith(color: AppColors.primary500),
        ),
        const SizedBox(height: 4),
        Text('பெண் / Girl: ${_homeMapValue(detail, 'பெண்')}'),
        Text('பையன் / Boy: ${_homeMapValue(detail, 'பையன்')}'),
        Text('வாழ்க்கை பகுதி: ${_homeMapValue(detail, 'வாழ்க்கை பகுதி')}'),
      ],
    );
  }

  Widget _buildSummaryTable(Map<String, dynamic> summary) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Factor')),
          DataColumn(label: Text('பெண் - Girl')),
          DataColumn(label: Text('பையன் - Boy')),
        ],
        rows: summary.entries.map((entry) {
          final values = entry.value is Map ? entry.value as Map : const {};
          return DataRow(
            cells: [
              DataCell(Text(entry.key)),
              DataCell(Text(_homeMapValue(values, 'பெண்'))),
              DataCell(Text(_homeMapValue(values, 'பையன்'))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMobileSummaryTable(Map<String, dynamic> summary) {
    return SizedBox(
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Table(
          border: TableBorder.all(color: AppColors.secondary200),
          columnWidths: const {
            0: FlexColumnWidth(1.4),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1),
          },
          children: [
            _homeTableRow(const [
              'Factor',
              'பெண் / Girl',
              'பையன் / Boy',
            ], isHeader: true),
            ...summary.entries.map((entry) {
              final values = entry.value is Map ? entry.value as Map : const {};
              return _homeTableRow([
                entry.key,
                _homeMapValue(values, 'பெண்'),
                _homeMapValue(values, 'பையன்'),
              ]);
            }),
          ],
        ),
      ),
    );
  }

  TableRow _homeTableRow(List<String> cells, {bool isHeader = false}) {
    final style = isHeader
        ? AppTextStyles.cardTitle.copyWith(fontSize: 12)
        : AppTextStyles.cardSubtitle.copyWith(fontSize: 13);
    return TableRow(
      decoration: isHeader
          ? const BoxDecoration(color: AppColors.secondary100)
          : null,
      children: cells
          .map(
            (value) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Text(value, style: style),
            ),
          )
          .toList(),
    );
  }

  String _homeMapValue(Map values, String key) {
    return values[key]?.toString() ?? '—';
  }

  void _resetMatch() {
    setState(() {
      _boyNachathram = null;
      _girlNachathram = null;
      _matchResult = null;
      _isResultShown = false;
      _showMatchDetails = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // The Scaffold is now provided by MainLayout, so we remove it from here.
    return SingleChildScrollView(
      controller: _pageScrollController,
      child: Column(
        children: [
          // Hero Section
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 480), // min-h-[480px]
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage(
                  "assets/avatar/Yellow Background Telugu Script.jpeg",
                ), // Replaced problematic URL
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.4),
                  BlendMode.darken,
                ), // Linear gradient overlay
              ),
              borderRadius: BorderRadius.circular(16), // rounded-2xl
            ),
            padding: const EdgeInsets.all(32), // p-8
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 40,
            ), // mx-4, my-10/20
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Find Your Perfect Match',
                  style: AppTextStyles.headline1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16), // gap-4
                Text(
                  'Join thousands of happy couples who found their life partners through our trusted platform.',
                  style: AppTextStyles.subhead,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32), // gap-8
                // Partner Matching Section
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 768), // max-w-2xl
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'Find Your Perfect Match',
                          style: AppTextStyles.subhead.copyWith(
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (_isResultShown) {
                              return SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _resetMatch,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.secondary500,
                                    foregroundColor: Colors.white,
                                    textStyle: AppTextStyles.buttonText,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    minimumSize: const Size(
                                      0,
                                      40,
                                    ), // h-10, width will be handled by parent
                                  ),
                                  child: const Text('Reset'),
                                ),
                              );
                            } else {
                              return Column(
                                children: [
                                  _buildNachathramDropdown(
                                    'பெண் - Girl Nachathram',
                                    _boyNachathram,
                                    (newValue) {
                                      setState(() {
                                        _boyNachathram = newValue;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  _buildNachathramDropdown(
                                    'பையன் - Boy Nachathram',
                                    _girlNachathram,
                                    (newValue) {
                                      setState(() {
                                        _girlNachathram = newValue;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: _insightGradient,
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x305146D8),
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap:
                                              _isMatchDataLoading ||
                                                  _boyNachathram == null ||
                                                  _girlNachathram == null
                                              ? null
                                              : _findMatch,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: SizedBox(
                                            height: 48,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons.auto_awesome,
                                                  color: Colors.white,
                                                  size: 19,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _isMatchDataLoading
                                                      ? 'Calculating...'
                                                      : 'Match Insights',
                                                  style: AppTextStyles
                                                      .buttonText
                                                      .copyWith(fontSize: 15),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ), // self-end h-10
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isResultShown) _buildMatchResultSection(),

          // Featured Profiles Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 40,
            ), // px-4 sm:px-6 lg:px-8 py-10
            constraints: const BoxConstraints(maxWidth: 1280), // max-w-7xl
            child: Column(
              children: [
                Text(
                  'Featured Profiles',
                  style: AppTextStyles.sectionTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32), // mb-8
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (ResponsiveLayout.isMobile(context)) {
                      return SizedBox(
                        height: 500, // Adjust height as needed
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: featuredProfiles.length,
                          itemBuilder: (context, index) {
                            final profile = featuredProfiles[index];
                            return SizedBox(
                              width: 300, // Adjust width as needed
                              child: Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ), // rounded-lg
                                          image: DecorationImage(
                                            image: AssetImage(
                                              profile.photos![0],
                                            ),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${profile.name}, ${profile.age}',
                                            style: AppTextStyles.cardTitle,
                                          ),
                                          Text(
                                            '${profile.occupation}, ${profile.city}',
                                            style: AppTextStyles.cardSubtitle,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    } else {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              ResponsiveLayout.isDesktop(
                                context,
                              ) // lg:grid-cols-4
                              ? 4
                              : ResponsiveLayout.isTablet(
                                  context,
                                ) // md:grid-cols-3
                              ? 3
                              : 2, // sm:grid-cols-2
                          crossAxisSpacing: 32, // gap-8
                          mainAxisSpacing: 32, // gap-8
                          childAspectRatio:
                              3 / 5, // Approximate aspect-[3/4] + text height
                        ),
                        itemCount: featuredProfiles.length,
                        itemBuilder: (context, index) {
                          final profile = featuredProfiles[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      8,
                                    ), // rounded-lg
                                    image: DecorationImage(
                                      image: AssetImage(profile.photos![0]),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16), // gap-4
                              Text(
                                '${profile.name}, ${profile.age}',
                                style: AppTextStyles.cardTitle,
                              ),
                              Text(
                                '${profile.occupation}, ${profile.city}',
                                style: AppTextStyles.cardSubtitle,
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          // How it Works Section
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 1280), // max-w-7xl
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 80,
            ), // px-4 sm:px-6 lg:px-8 py-20
            margin: const EdgeInsets.only(top: 40), // mt-10
            decoration: BoxDecoration(
              color: AppColors.primary50, // bg-primary-50
              borderRadius: BorderRadius.circular(24), // rounded-t-3xl
            ),
            child: Column(
              children: [
                Text(
                  'Find Your Life Partner in 3 Simple Steps',
                  style: AppTextStyles.sectionTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8), // mt-2
                Text(
                  'Our platform is designed to make your search for a life partner easy, safe, and enjoyable.',
                  style: AppTextStyles.sectionSubtitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48), // mb-12
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Flex(
                      direction: ResponsiveLayout.isDesktop(context)
                          ? Axis.horizontal
                          : Axis.vertical,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: ResponsiveLayout.isDesktop(context)
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        _buildStep(
                          Icons.person_search,
                          'Create Your Profile',
                          'Register for free & create your detailed profile to be discovered by potential matches.',
                        ),
                        const SizedBox(width: 48, height: 48), // gap-12
                        _buildStep(
                          Icons.favorite,
                          'Search & Connect',
                          'Browse thousands of verified profiles, express interest, and connect with members you like.',
                        ),
                        const SizedBox(width: 48, height: 48),
                        _buildStep(
                          Icons.chat,
                          'Start Your Journey',
                          'Initiate conversations, get to know each other, and take the first step towards a happy marriage.',
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          // Footer Section
          Container(
            width: double.infinity,
            color: AppColors.secondary100, // bg-secondary-100
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 32,
            ), // px-4 sm:px-6 lg:px-8 py-8
            child: Column(
              children: [
                const SizedBox(
                  height: 32,
                ), // To match spacing after previous section
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Flex(
                      direction: ResponsiveLayout.isDesktop(context)
                          ? Axis.horizontal
                          : Axis.vertical, // md:flex-row
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Footer Navigation Links
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 24, // gap-x-6
                          runSpacing: 8, // gap-y-2
                          children: [
                            _buildFooterLink(context, 'About Us'),
                            _buildFooterLink(context, 'Contact Us'),
                            _buildFooterLink(context, 'Privacy Policy'),
                            _buildFooterLink(context, 'Terms of Service'),
                          ],
                        ),
                        const SizedBox(
                          width: 24,
                          height: 16,
                        ), // gap between links and copyright on large screens, gap-y-2 on small
                        // Copyright Text
                        Text(
                          '© 2025 Tiruppur Kulalar Matrimony. All rights reserved.',
                          style: AppTextStyles.footerText,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNachathramDropdown(
    String label,
    String? currentValue,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12.0, bottom: 4.0), // pl-3 mb-1
          child: Text(
            label,
            style: AppTextStyles.footerText.copyWith(
              color: Colors.white,
            ), // text-white text-xs font-medium
          ),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.8), // bg-white/80
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8), // rounded-md
              borderSide: BorderSide.none, // border-transparent
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.primary500,
              ), // focus:border-primary-500
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
          value: currentValue,
          onChanged: onChanged,
          items: _nachathramOptions.map<DropdownMenuItem<String>>((
            String value,
          ) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyText.copyWith(
                  color: AppColors.textColor,
                ),
              ),
            );
          }).toList(),
          iconEnabledColor: AppColors.textColor,
          dropdownColor: Colors.white,
        ),
      ],
    );
  }

  Widget _buildFooterLink(BuildContext context, String text) {
    // Map footer text to routes
    String route = AppRoutes.home; // Default route
    if (text == 'About Us') route = AppRoutes.about;
    if (text == 'Contact Us') route = AppRoutes.contactUs;
    if (text == 'Privacy Policy') route = AppRoutes.privacyPolicy;
    if (text == 'Terms of Service') route = AppRoutes.termsConditions;

    return TextButton(
      onPressed: () {
        Navigator.pushNamed(context, route);
      },
      child: Text(
        text,
        style: AppTextStyles.footerText.copyWith(
          color: AppColors.secondary600,
        ), // text-secondary-600
      ),
    );
  }

  Widget _buildStep(IconData icon, String title, String description) {
    final child = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16), // p-4
          decoration: BoxDecoration(
            color: AppColors.primary500, // bg-primary-500
            borderRadius: BorderRadius.circular(999), // rounded-full
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 40,
          ), // text-white text-4xl
        ),
        const SizedBox(height: 16), // gap-4
        Text(
          title,
          style: AppTextStyles.stepTitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8), // (implied gap)
        Text(
          description,
          style: AppTextStyles.stepDescription,
          textAlign: TextAlign.center,
        ),
      ],
    );

    if (ResponsiveLayout.isDesktop(context)) {
      return Expanded(child: child);
    } else {
      return child;
    }
  }
}
