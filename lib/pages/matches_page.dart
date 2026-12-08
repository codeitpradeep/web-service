import 'dart:convert';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_web_project/main.dart';
import 'package:my_web_project/responsive_layout.dart';
import 'package:my_web_project/theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _LoadedMatchData {
  const _LoadedMatchData({
    required this.scores,
    required this.summary,
    required this.details,
  });

  final Map<String, String> scores;
  final Map<String, Map<String, Map<String, dynamic>>> summary;
  final Map<String, List<Map<String, dynamic>>> details;
}

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  static const int _matchesPerPage = 12;
  static const LinearGradient _insightGradient = LinearGradient(
    colors: [Color(0xFF5146D8), Color(0xFF8C4CCB), Color(0xFFD64FA5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  Profile? _userProfile;
  List<Profile> _matches = [];
  Map<String, String> _matchScores = {};
  Map<String, Map<String, Map<String, dynamic>>> _poruthamSummary = {};
  Map<String, List<Map<String, dynamic>>> _poruthamDetails = {};
  int _visibleMatchCount = _matchesPerPage;
  late final ScrollController _scrollController;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(_loadMoreMatchesOnScroll);
    _fetchUserProfileAndMatches();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreMatchesOnScroll)
      ..dispose();
    super.dispose();
  }

  void _loadMoreMatchesOnScroll() {
    if (!_scrollController.hasClients ||
        _visibleMatchCount >= _matches.length ||
        _scrollController.position.extentAfter >= 500) {
      return;
    }

    setState(() {
      final nextCount = _visibleMatchCount + _matchesPerPage;
      _visibleMatchCount = nextCount < _matches.length
          ? nextCount
          : _matches.length;
    });
  }

  Future<void> _fetchUserProfileAndMatches() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _visibleMatchCount = _matchesPerPage;
    });

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw 'User is not logged in.';
      }

      // Fetch user profile
      final profileResponse = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      final data = profileResponse;
      DateTime? dob;
      if (data['date_of_birth'] != null) {
        dob = DateTime.parse(data['date_of_birth']);
      }

      int? age;
      if (dob != null) {
        final now = DateTime.now();
        age = now.year - dob.year;
        if (now.month < dob.month ||
            (now.month == dob.month && now.day < dob.day)) {
          age--;
        }
      }

      _userProfile = Profile(
        id: data['id'],
        name: data['full_name'] ?? 'N/A',
        age: age,
        city: data['city'],
        education: data['highest_education'],
        occupation: data['occupation'],
        rasi: data['rasi'],
        nachathram: data['nachathram'],
        dosham: data['dosham'],
        caste: data['caste'],
        photos: [
          data['profile_picture'] ??
              'https://dummyimage.com/150x150/B01B5B/B01B5B.png',
        ],
        dateOfBirth: dob,
        profilePicture:
            data['profile_picture'] ??
            'https://dummyimage.com/150x150/B01B5B/B01B5B.png',
        mobileNumber: data['mobile_number'],
        email: data['email'],
        gender: data['gender'],
        accountType: data['account_type'],
        motherTongue: data['mother_tongue'],
        aboutMe: data['about_me'],
        highestEducation: data['highest_education'],
        maritalStatus: data['marital_status'],
        country: data['country'],
        state: data['state'],
        companyName: data['company_name'],
        annualIncome: data['annual_income'],
        fathersOccupation: data['fathers_occupation'],
        mothersOccupation: data['mothers_occupation'],
        numberOfSiblings: data['number_of_siblings'],
        familyValues: data['family_values'],
        horoscopeUrl: data['horoscope_url'],
        approvalStatus: data['approval_status'],
      );

      if (_userProfile?.gender == null) {
        setState(() {
          _matches = [];
          _isLoading = false;
        });
        return;
      }

      final matchDataFuture = _loadMatchData();

      // Fetch matches
      final targetGender = _userProfile!.gender == 'bride' ? 'groom' : 'bride';
      final matchesResponse = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('gender', targetGender)
          .neq('id', userId);

      final List<Profile> loadedMatches = matchesResponse.map<Profile>((data) {
        DateTime? dob;
        if (data['date_of_birth'] != null) {
          dob = DateTime.parse(data['date_of_birth']);
        }

        int? age;
        if (dob != null) {
          final now = DateTime.now();
          age = now.year - dob.year;
          if (now.month < dob.month ||
              (now.month == dob.month && now.day < dob.day)) {
            age--;
          }
        }
        return Profile(
          id: data['id'],
          userid: data['userid'],
          name: data['full_name'] ?? 'N/A',
          age: age,
          city: data['city'],
          education: data['highest_education'],
          occupation: data['occupation'],
          rasi: data['rasi'],
          nachathram: data['nachathram'],
          dosham: data['dosham'],
          caste: data['caste'],
          photos: [
            data['profile_picture'] ??
                'https://dummyimage.com/150x150/B01B5B/B01B5B.png',
          ],
          dateOfBirth: dob,
          profilePicture:
              data['profile_picture'] ??
              'https://dummyimage.com/150x150/B01B5B/B01B5B.png',
          mobileNumber: data['mobile_number'],
          email: data['email'],
          gender: data['gender'],
          accountType: data['account_type'],
          motherTongue: data['mother_tongue'],
          aboutMe: data['about_me'],
          highestEducation: data['highest_education'],
          maritalStatus: data['marital_status'],
          country: data['country'],
          horoscopeUrl: data['horoscope_url'],
          state: data['state'],
          companyName: data['company_name'],
          annualIncome: data['annual_income'],
          fathersOccupation: data['fathers_occupation'],
          mothersOccupation: data['mothers_occupation'],
          numberOfSiblings: data['number_of_siblings'],
          familyValues: data['family_values'],
          approvalStatus: data['approval_status'],
        );
      }).toList();

      final matchData = await matchDataFuture;
      loadedMatches.sort((first, second) {
        final firstScore = _getMatchScoreValue(
          first.nachathram,
          matchData.scores,
        );
        final secondScore = _getMatchScoreValue(
          second.nachathram,
          matchData.scores,
        );
        if (firstScore == null) return secondScore == null ? 0 : 1;
        if (secondScore == null) return -1;
        return secondScore.compareTo(firstScore);
      });

      setState(() {
        _matchScores = matchData.scores;
        _poruthamSummary = matchData.summary;
        _poruthamDetails = matchData.details;
        _matches = loadedMatches;
        _visibleMatchCount = loadedMatches.length < _matchesPerPage
            ? loadedMatches.length
            : _matchesPerPage;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching data: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<_LoadedMatchData> _loadMatchData() async {
    final manifestContent = await rootBundle.loadString('AssetManifest.json');
    final Map<String, dynamic> manifestMap = json.decode(manifestContent);
    final jsonAssetPaths = manifestMap.keys
        .where((key) => key.startsWith('assets/output_'))
        .toList();
    final loadedData = await Future.wait(
      jsonAssetPaths.map((path) async {
        final scores = <String, String>{};
        final summary = <String, Map<String, Map<String, dynamic>>>{};
        final details = <String, List<Map<String, dynamic>>>{};
        try {
          final data = await rootBundle.loadString(path);
          final List<dynamic> rows = json.decode(data);
          for (final row in rows) {
            if (row is Map<String, dynamic>) {
              for (final entry in row.entries) {
                if (entry.key.startsWith('matchscore_') &&
                    entry.value is String) {
                  scores[entry.key] = entry.value as String;
                } else if (entry.key.startsWith('porutham_details_') &&
                    entry.value is List) {
                  details[entry.key] = (entry.value as List)
                      .whereType<Map<String, dynamic>>()
                      .toList();
                } else if (entry.key.startsWith('porutham_') &&
                    entry.value is Map) {
                  final factors = <String, Map<String, dynamic>>{};
                  for (final factor in (entry.value as Map).entries) {
                    if (factor.value is Map<String, dynamic>) {
                      factors[factor.key.toString()] =
                          factor.value as Map<String, dynamic>;
                    }
                  }
                  summary[entry.key] = factors;
                }
              }
            }
          }
        } catch (e) {
          print('Error loading or parsing match score data from $path: $e');
        }
        return _LoadedMatchData(
          scores: scores,
          summary: summary,
          details: details,
        );
      }),
    );
    final scores = <String, String>{};
    final summary = <String, Map<String, Map<String, dynamic>>>{};
    final details = <String, List<Map<String, dynamic>>>{};
    for (final loadedAssetData in loadedData) {
      for (final entry in loadedAssetData.scores.entries) {
        scores.putIfAbsent(entry.key, () => entry.value);
      }
      summary.addAll(loadedAssetData.summary);
      details.addAll(loadedAssetData.details);
    }

    return _LoadedMatchData(scores: scores, summary: summary, details: details);
  }

  int? _getMatchScoreValue(
    String? matchNachathram,
    Map<String, String> matchScores,
  ) {
    final score = _getMatchScore(matchNachathram, matchScores);
    if (score == null) return null;
    return int.tryParse(score.split('/').first.trim());
  }

  String? _getMatchScore(
    String? matchNachathram,
    Map<String, String> matchScores,
  ) {
    final matchKey = _getMatchKey(matchNachathram);
    if (matchKey == null) return null;
    return matchScores['matchscore_$matchKey'] ?? 'N/A';
  }

  String? _getMatchKey(String? matchNachathram) {
    final currentUserNachathram = _userProfile?.nachathram;
    if (currentUserNachathram == null || matchNachathram == null) {
      return null;
    }

    final currentUserGender = _userProfile?.gender;
    String boyNachathram;
    String girlNachathram;

    if (currentUserGender == 'bride') {
      girlNachathram = currentUserNachathram;
      boyNachathram = matchNachathram;
    } else if (currentUserGender == 'groom') {
      boyNachathram = currentUserNachathram;
      girlNachathram = matchNachathram;
    } else {
      return null;
    }

    return '${girlNachathram}_$boyNachathram';
  }

  void _showPoruthamDialog(Profile profile) {
    final matchKey = _getMatchKey(profile.nachathram);
    if (matchKey == null) return;

    final summary =
        _poruthamSummary['porutham_$matchKey'] ??
        const <String, Map<String, dynamic>>{};
    final details = _poruthamDetails['porutham_details_$matchKey'] ?? [];
    final score = _matchScores['matchscore_$matchKey'] ?? 'N/A';
    final isMobile = ResponsiveLayout.isMobile(context);
    final screenSize = MediaQuery.sizeOf(context);
    var showResults = false;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => Dialog(
          insetPadding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 40,
            vertical: 24,
          ),
          child: SizedBox(
            width: isMobile ? screenSize.width - 24 : 880,
            height: screenSize.height * (isMobile ? 0.75 : 0.8),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  decoration: const BoxDecoration(
                    gradient: _insightGradient,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'AI-STYLE INSIGHTS',
                            style: AppTextStyles.cardTitle.copyWith(
                              color: Colors.white,
                              fontSize: 12,
                              letterSpacing: 1,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              score,
                              style: AppTextStyles.cardTitle.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Porutham Insights',
                        style: AppTextStyles.sectionTitle.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_userProfile?.name ?? 'Your profile'} · ${profile.name}',
                        style: AppTextStyles.cardSubtitle.copyWith(
                          color: Colors.white70,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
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
                                      'The stored Porutham data shows a score of $score across ${details.length} factors. Here is the full breakdown.',
                                      speed: const Duration(milliseconds: 18),
                                      cursor: '|',
                                      textStyle: AppTextStyles.bodyText
                                          .copyWith(color: AppColors.textColor),
                                    ),
                                  ],
                                  onFinished: () {
                                    if (dialogContext.mounted) {
                                      setDialogState(() {
                                        showResults = true;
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
                          child: showResults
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
                                      _buildMobileDetailsTable(details)
                                    else
                                      _buildDetailsTable(details),
                                    const SizedBox(height: 20),
                                    Text(
                                      'Overall factors',
                                      style: AppTextStyles.sectionTitle,
                                    ),
                                    const SizedBox(height: 8),
                                    if (summary.isEmpty)
                                      const Text(
                                        'Summary details are not available.',
                                      )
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
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Close'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryTable(Map<String, Map<String, dynamic>> summary) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Factor')),
          DataColumn(label: Text('பெண் - Girl')),
          DataColumn(label: Text('பையன் - Boy')),
        ],
        rows: summary.entries
            .map(
              (entry) => DataRow(
                cells: [
                  DataCell(Text(entry.key)),
                  DataCell(Text(_mapValue(entry.value, 'பெண்'))),
                  DataCell(Text(_mapValue(entry.value, 'பையன்'))),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildDetailsTable(List<Map<String, dynamic>> details) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        dataRowMinHeight: 96,
        dataRowMaxHeight: 160,
        columns: const [
          DataColumn(label: Text('பொருத்தம்')),
          DataColumn(label: Text('முடிவு')),
        ],
        rows: details
            .map(
              (detail) => DataRow(
                cells: [
                  DataCell(_buildPoruthamCell(detail)),
                  DataCell(Text(_mapValue(detail, 'முடிவு'))),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildMobileSummaryTable(Map<String, Map<String, dynamic>> summary) {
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
            _mobileTableRow(const [
              'Factor',
              'பெண் / Girl',
              'பையன் / Boy',
            ], isHeader: true),
            ...summary.entries.map(
              (entry) => _mobileTableRow([
                entry.key,
                _mapValue(entry.value, 'பெண்'),
                _mapValue(entry.value, 'பையன்'),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileDetailsTable(List<Map<String, dynamic>> details) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Table(
        border: TableBorder.all(color: AppColors.secondary200),
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1)},
        children: [
          _mobileTableRow(const ['பொருத்தம்', 'முடிவு'], isHeader: true),
          ...details.map(
            (detail) => TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: _buildPoruthamCell(detail),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    _mapValue(detail, 'முடிவு'),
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

  Widget _buildPoruthamCell(Map<String, dynamic> detail) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _mapValue(detail, 'பொருத்தம்'),
          style: AppTextStyles.cardTitle.copyWith(color: AppColors.primary500),
        ),
        const SizedBox(height: 4),
        Text('பெண் / Girl: ${_mapValue(detail, 'பெண்')}'),
        Text('பையன் / Boy: ${_mapValue(detail, 'பையன்')}'),
        Text('வாழ்க்கை பகுதி: ${_mapValue(detail, 'வாழ்க்கை பகுதி')}'),
      ],
    );
  }

  TableRow _mobileTableRow(List<String> cells, {bool isHeader = false}) {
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

  String _mapValue(Map<String, dynamic> values, String key) {
    return values[key]?.toString() ?? '—';
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }

    if (_matches.isEmpty) {
      return Center(
        child: Text(
          'No matches found at the moment. Please check back later.',
          style: AppTextStyles.bodyText,
        ),
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16.0),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 0.6 : 0.7,
      ),
      itemCount:
          _visibleMatchCount + (_visibleMatchCount < _matches.length ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _visibleMatchCount) {
          return const Center(child: CircularProgressIndicator());
        }
        final match = _matches[index];
        return _buildMatchCard(match);
      },
    );
  }

  Widget _buildMatchCard(Profile profile) {
    final matchScore = _getMatchScore(profile.nachathram, _matchScores);
    final matchKey = _getMatchKey(profile.nachathram);
    final hasPoruthamData =
        matchKey != null &&
        (_poruthamSummary.containsKey('porutham_$matchKey') ||
            _poruthamDetails.containsKey('porutham_details_$matchKey'));
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Image.asset(
              profile.gender == 'bride'
                  ? 'assets/avatar/girl_image_1.png'
                  : 'assets/avatar/boy_image_1.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.person, size: 80, color: Colors.grey),
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (matchScore != null && matchScore != 'N/A')
                            Text(
                              'திருமணப் பொருத்தம்-Match: $matchScore',
                              style: AppTextStyles.cardTitle.copyWith(
                                fontSize: 18,
                                color: AppColors.primary500,
                              ),
                            ),
                          Text(
                            '${profile.name} ${profile.education ?? ''}',
                            style: AppTextStyles.cardTitle.copyWith(
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),

                          Text(
                            '${profile.age ?? 'N/A'} yrs, ${profile.occupation ?? 'N/A'}',
                            style: AppTextStyles.cardSubtitle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${profile.annualIncome ?? 'N/A'}',
                            style: AppTextStyles.cardSubtitle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${profile.city ?? 'N/A'}',
                            style: AppTextStyles.cardSubtitle.copyWith(
                              fontSize: 12,
                            ),
                          ), //dosham
                          Text(
                            '${profile.rasi ?? 'N/A'}, ${profile.nachathram ?? 'N/A'}',
                            style: AppTextStyles.cardSubtitle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${profile.dosham ?? 'N/A'} Dosham',
                            style: AppTextStyles.cardSubtitle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Tooltip(
                          message:
                              'Animated insights from stored Porutham data',
                          child: Opacity(
                            opacity: hasPoruthamData ? 1 : 0.55,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: _insightGradient,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x305146D8),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: hasPoruthamData
                                      ? () => _showPoruthamDialog(profile)
                                      : null,
                                  borderRadius: BorderRadius.circular(8),
                                  child: SizedBox(
                                    height: 40,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.auto_awesome,
                                          color: Colors.white,
                                          size: 17,
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            'AI Porutham',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.buttonText
                                                .copyWith(fontSize: 13),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_userProfile?.approvalStatus ==
                                  'pending_approval') {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Pending Approval'),
                                    content: const Text(
                                      'Please Contact : 1111111111 Your profile is currently pending approval. You cannot view other profiles until it is approved.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                                return;
                              }
                              Navigator.of(
                                context,
                                rootNavigator: true,
                              ).pushNamed(
                                AppRoutes.profileView,
                                arguments: profile,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary500,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 40),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                vertical: 0,
                                horizontal: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'View Profile',
                              style: AppTextStyles.buttonText.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
