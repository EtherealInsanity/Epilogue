import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/epilogue_theme.dart';

class TelemetryScreen extends StatelessWidget {
  final StorageService storageService;

  const TelemetryScreen({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    final state = storageService.loadOrvState();
    final books = storageService.loadBooks();
    final totalSeconds = storageService.getTotalLibraryReadingSeconds() + state.manualPastSeconds;
    final totalWords = storageService.getTotalLibraryWordsRead() + state.manualPastWords;
    final wpm = storageService.getAverageReadingWpm();
    final currentStreak = storageService.getCurrentStreakDays();
    final longestStreak = storageService.getLongestStreakDays();
    final completedBooks = books.where((b) =>
        b.totalChapters > 0 &&
        b.lastReadChapterIndex >= b.totalChapters - 1 &&
        b.lastReadProgressPercent > 95.0).length + state.manualPastVolumes;

    final hours = (totalSeconds / 3600).toStringAsFixed(1);
    final wordsFormatted = totalWords >= 1000000
        ? '${(totalWords / 1000000).toStringAsFixed(1)}M'
        : (totalWords >= 1000 ? '${(totalWords / 1000).toStringAsFixed(1)}K' : '$totalWords');

    // Last 7 days activity
    final now = DateTime.now();
    final dailyRecords = storageService.loadDailyRecords();
    final List<_DayBar> last7Days = List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final rec = dailyRecords[key];
      final mins = rec != null ? (rec.totalSeconds / 60).round() : 0;
      const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return _DayBar(label: weekdays[d.weekday - 1], minutes: mins);
    });
    final maxMins = last7Days.fold<int>(1, (m, e) => e.minutes > m ? e.minutes : m);

    final sortedBooks = List.of(books)
      ..sort((a, b) => b.totalSecondsSpentReading.compareTo(a.totalSecondsSpentReading));

    return Scaffold(
      backgroundColor: EpilogueTheme.background,
      appBar: AppBar(
        backgroundColor: EpilogueTheme.surface,
        elevation: 0,
        title: Text(
          'Reading History',
          style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          // Summary Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.75,
            children: [
              _statCard('Total Time', '${hours}h', Icons.schedule, EpilogueTheme.accent),
              _statCard('Words Read', wordsFormatted, Icons.menu_book, EpilogueTheme.starGold),
              _statCard('Avg Speed', '$wpm WPM', Icons.speed, Colors.tealAccent),
              _statCard('Streak', '$currentStreak d (Best $longestStreak)', Icons.local_fire_department, Colors.orangeAccent),
            ],
          ),
          const SizedBox(height: 16),

          // 7-Day Reading Graph
          Card(
            color: EpilogueTheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Last 7 Days (minutes)', style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('$completedBooks Completed', style: TextStyle(color: EpilogueTheme.starGold, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 120,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: last7Days.map((day) {
                        final ratio = (day.minutes / maxMins).clamp(0.05, 1.0);
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${day.minutes}m', style: TextStyle(color: EpilogueTheme.textMuted, fontSize: 10)),
                            const SizedBox(height: 4),
                            Container(
                              width: 22,
                              height: 75 * ratio,
                              decoration: BoxDecoration(
                                color: day.minutes > 0 ? EpilogueTheme.accent : EpilogueTheme.border,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(day.label, style: TextStyle(color: EpilogueTheme.textSecondary, fontSize: 11)),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Per-Book Reading Time & Progress
          Text('Per-Book Reading Time', style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          if (sortedBooks.isEmpty)
            Card(
              color: EpilogueTheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('No books in your library yet.', style: TextStyle(color: EpilogueTheme.textMuted)),
              ),
            )
          else
            ...sortedBooks.map((book) {
              final mins = (book.totalSecondsSpentReading / 60).round();
              final hrs = (book.totalSecondsSpentReading / 3600).toStringAsFixed(1);
              final timeLabel = mins >= 60 ? '${hrs}h' : '${mins}m';
              final pct = book.lastReadProgressPercent.clamp(0.0, 100.0);
              return Card(
                color: EpilogueTheme.surface,
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              book.title,
                              style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('$timeLabel • ${pct.toStringAsFixed(0)}%', style: TextStyle(color: EpilogueTheme.starGold, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct / 100.0,
                          minHeight: 5,
                          backgroundColor: EpilogueTheme.border,
                          valueColor: AlwaysStoppedAnimation<Color>(EpilogueTheme.accent),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: EpilogueTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 6),
                Text(title, style: TextStyle(color: EpilogueTheme.textMuted, fontSize: 11)),
              ],
            ),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class _DayBar {
  final String label;
  final int minutes;
  const _DayBar({required this.label, required this.minutes});
}
