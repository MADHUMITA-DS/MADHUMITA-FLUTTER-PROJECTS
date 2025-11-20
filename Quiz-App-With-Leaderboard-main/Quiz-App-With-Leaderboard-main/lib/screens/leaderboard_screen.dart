import 'package:flutter/material.dart';
import '../services/leaderboard_service.dart';
import '../data/quiz_data.dart';
import 'dashboard_screen.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Future<List<Map<String, dynamic>>> _scoresFuture;

  String quizSearchQuery = "";
  String scoreFilter = "All";

  // Stores username search text for each quiz
  Map<String, String> usernameFilters = {};

  @override
  void initState() {
    super.initState();
    _scoresFuture = LeaderboardService.getAll();
  }

  String _rankIcon(int rank) {
    switch (rank) {
      case 1:
        return "🥇";
      case 2:
        return "🥈";
      case 3:
        return "🥉";
      default:
        return "🏅";
    }
  }

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return Colors.amber.shade400;
      case 2:
        return Colors.grey.shade400;
      case 3:
        return Colors.brown.shade400;
      default:
        return Colors.deepPurple.shade100;
    }
  }

  Widget _buildAnimatedEntry({
    required int index,
    required Widget child,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOut,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _applyScoreFilter(List<Map<String, dynamic>> scores) {
    switch (scoreFilter) {
      case 'Below 5':
        return scores.where((s) => (s['score'] ?? 0) < 5).toList();
      case 'Below 10':
        return scores.where((s) => (s['score'] ?? 0) < 10).toList();
      case 'Below 15':
        return scores.where((s) => (s['score'] ?? 0) < 15).toList();
      case 'Below 18':
        return scores.where((s) => (s['score'] ?? 0) < 18).toList();
      case 'Above 10':
        return scores.where((s) => (s['score'] ?? 0) > 10).toList();
      case 'Above 15':
        return scores.where((s) => (s['score'] ?? 0) > 15).toList();
      case 'Above 18':
        return scores.where((s) => (s['score'] ?? 0) > 18).toList();
      default:
        return scores;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Leaderboard"),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: "Go to Dashboard",
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purpleAccent, Colors.deepPurple, Colors.pinkAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: _scoresFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final scores = snapshot.data!;

              // Group by quizId and remove duplicates by username
              final Map<String, List<Map<String, dynamic>>> groupedScores = {};
              for (var score in scores) {
                final quizId = score["quizId"];
                groupedScores.putIfAbsent(quizId, () => []);
                final existingIndex = groupedScores[quizId]!
                    .indexWhere((u) => u["username"] == score["username"]);

                if (existingIndex == -1) {
                  groupedScores[quizId]!.add(score);
                } else if (score["score"] >
                    groupedScores[quizId]![existingIndex]["score"]) {
                  groupedScores[quizId]![existingIndex] = score;
                }
              }

              // Sort each quiz list by score descending
              groupedScores.forEach((quizId, list) {
                list.sort((a, b) => (b['score'] ?? 0).compareTo(a['score'] ?? 0));
              });

              // 🔍 Filter quizzes by title
              final filteredQuizzes = quizzes
                  .where((quiz) =>
                      quiz["title"]
                          .toLowerCase()
                          .contains(quizSearchQuery.toLowerCase()))
                  .toList();

              return Column(
                children: [
                  // 🔍 Search bar for quiz
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search Quiz...",
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onChanged: (val) {
                        setState(() {
                          quizSearchQuery = val;
                        });
                      },
                    ),
                  ),

                  // 🎚️ Score Filter Dropdown
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: scoreFilter,
                          items: [
                            'All',
                            'Below 5',
                            'Below 10',
                            'Below 15',
                            'Below 18',
                            'Above 10',
                            'Above 15',
                            'Above 18'
                          ]
                              .map(
                                (f) => DropdownMenuItem(
                                  value: f,
                                  child: Text(f),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              scoreFilter = val ?? "All";
                            });
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // 📊 Leaderboard list
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: filteredQuizzes.map((quiz) {
                        final quizId = quiz["id"];
                        final quizTitle = quiz["title"];
                        final quizScores =
                            _applyScoreFilter(groupedScores[quizId] ?? []);

                        // Apply username filter
                        final usernameQuery = usernameFilters[quizId] ?? "";
                        final filteredScores = quizScores
                            .where((u) => u["username"]
                                .toString()
                                .toLowerCase()
                                .contains(usernameQuery.toLowerCase()))
                            .toList();

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 6,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Colors.purple, Colors.deepPurpleAccent],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: ExpansionTile(
                              leading: const Icon(Icons.quiz, color: Colors.white),
                              title: Text(
                                quizTitle,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              children: [
                                // 👤 Username search inside leaderboard
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: "Search Username...",
                                      prefixIcon: const Icon(Icons.search),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onChanged: (val) {
                                      setState(() {
                                        usernameFilters[quizId] = val;
                                      });
                                    },
                                  ),
                                ),

                                if (filteredScores.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text(
                                      "No scores found 👀",
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                  )
                                else
                                  ...filteredScores.asMap().entries.map((entry) {
                                    final rank = entry.key + 1;
                                    final data = entry.value;
                                    return _buildAnimatedEntry(
                                      index: entry.key,
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          radius: 20,
                                          backgroundColor: _rankColor(rank),
                                          child: Text(
                                            _rankIcon(rank),
                                            style: TextStyle(
                                              fontSize: 18,
                                              color: rank <= 3
                                                  ? Colors.white
                                                  : Colors.deepPurple,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          data["username"].toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        subtitle: Text(
                                          data["date"]
                                              .toString()
                                              .split("T")
                                              .first,
                                          style: const TextStyle(
                                              color: Colors.white70),
                                        ),
                                        trailing: Text(
                                          data["score"].toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.greenAccent,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
