import 'package:flutter/material.dart';
import '../models/book_highlight.dart';
import '../models/bookmark.dart';
import '../services/storage_service.dart';
import '../theme/epilogue_theme.dart';

class ArchivesScreen extends StatefulWidget {
  final StorageService storageService;

  const ArchivesScreen({super.key, required this.storageService});

  @override
  State<ArchivesScreen> createState() => _ArchivesScreenState();
}

class _ArchivesScreenState extends State<ArchivesScreen> {
  int _filterIndex = 0; // 0: All, 1: Highlights, 2: Bookmarks

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EpilogueTheme.background,
      appBar: AppBar(
        backgroundColor: EpilogueTheme.surface,
        elevation: 0,
        title: const Text(
          'Archives & Notes',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: widget.storageService.booksListenable,
        builder: (context, _, __) {
          final books = widget.storageService.loadBooks();
          final List<BookHighlight> highlights = [];
          final List<Bookmark> bookmarks = [];

          for (final b in books) {
            highlights.addAll(widget.storageService.loadHighlights(b.id));
            bookmarks.addAll(widget.storageService.loadBookmarks(b.id));
          }

          final showHighlights = _filterIndex == 0 || _filterIndex == 1;
          final showBookmarks = _filterIndex == 0 || _filterIndex == 2;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    _buildFilterChip('All (${highlights.length + bookmarks.length})', 0),
                    const SizedBox(width: 8),
                    _buildFilterChip('Highlights (${highlights.length})', 1),
                    const SizedBox(width: 8),
                    _buildFilterChip('Bookmarks (${bookmarks.length})', 2),
                  ],
                ),
              ),
              Expanded(
                child: (highlights.isEmpty && bookmarks.isEmpty)
                    ? const Center(
                        child: Text(
                          'No Archives or Highlights Yet',
                          style: TextStyle(color: EpilogueTheme.textMuted),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (showHighlights)
                            ...highlights.map(
                              (h) => Card(
                                color: EpilogueTheme.surface,
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: const Icon(Icons.format_quote, color: EpilogueTheme.starGold),
                                  title: Text(
                                    h.highlightedText,
                                    style: const TextStyle(color: Colors.white, fontSize: 13),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: h.note != null && h.note!.isNotEmpty
                                      ? Text(
                                          h.note!,
                                          style: const TextStyle(color: EpilogueTheme.textMuted, fontSize: 12),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          if (showBookmarks)
                            ...bookmarks.map(
                              (bm) => Card(
                                color: EpilogueTheme.surface,
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: const Icon(Icons.bookmark, color: EpilogueTheme.scenarioBlue),
                                  title: Text(
                                    bm.chapterTitle.isNotEmpty ? bm.chapterTitle : 'Bookmark',
                                    style: const TextStyle(color: Colors.white, fontSize: 13),
                                  ),
                                  subtitle: Text(
                                    bm.previewText,
                                    style: const TextStyle(color: EpilogueTheme.textMuted, fontSize: 12),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _filterIndex == index;
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontSize: 12)),
      selected: isSelected,
      selectedColor: EpilogueTheme.starGold,
      backgroundColor: EpilogueTheme.surface,
      onSelected: (_) => setState(() => _filterIndex = index),
    );
  }
}
