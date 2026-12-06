import 'package:flutter/material.dart';
import '../models/book_highlight.dart';
import '../models/bookmark.dart';
import '../services/storage_service.dart';
import '../theme/epilogue_theme.dart';

class ArchivesScreen extends StatefulWidget {
  final StorageService storageService;
  final String searchQuery;
  final VoidCallback? onClearSearch;

  const ArchivesScreen({
    super.key,
    required this.storageService,
    this.searchQuery = '',
    this.onClearSearch,
  });

  @override
  State<ArchivesScreen> createState() => _ArchivesScreenState();
}

class _ArchivesScreenState extends State<ArchivesScreen> {
  int _filterIndex = 0; // 0: All, 1: Highlights, 2: Bookmarks

  @override
  Widget build(BuildContext context) {
    final books = widget.storageService.loadBooks();
    final q = widget.searchQuery.trim().toLowerCase();

    final List<BookHighlight> highlights = widget.storageService.loadAllHighlights().where((h) {
      if (q.isEmpty) return true;
      return h.selectedText.toLowerCase().contains(q) || h.note.toLowerCase().contains(q);
    }).toList();

    final List<Bookmark> bookmarks = [];
    for (final b in books) {
      bookmarks.addAll(widget.storageService.loadBookmarks(b.id).where((bm) {
        if (q.isEmpty) return true;
        return bm.chapterTitle.toLowerCase().contains(q) || bm.snippet.toLowerCase().contains(q);
      }));
    }

    final showHighlights = _filterIndex == 0 || _filterIndex == 1;
    final showBookmarks = _filterIndex == 0 || _filterIndex == 2;

    return Scaffold(
      backgroundColor: EpilogueTheme.background,
      appBar: AppBar(
        backgroundColor: EpilogueTheme.surface,
        elevation: 0,
        title: Text(
          q.isEmpty ? 'Archives & Notes' : 'Archives: "${widget.searchQuery}"',
          style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (q.isNotEmpty && widget.onClearSearch != null)
            IconButton(
              icon: Icon(Icons.close, color: EpilogueTheme.textSecondary),
              onPressed: widget.onClearSearch,
              tooltip: 'Clear Search',
            ),
        ],
      ),
      body: Column(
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
                ? Center(
                    child: Text(
                      q.isEmpty ? 'No Archives or Highlights Yet' : 'No matching archives found',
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
                              leading: Icon(Icons.format_quote, color: EpilogueTheme.starGold),
                              title: Text(
                                h.selectedText,
                                style: TextStyle(color: EpilogueTheme.textPrimary, fontSize: 13),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: h.note.isNotEmpty
                                  ? Text(
                                      h.note,
                                      style: TextStyle(color: EpilogueTheme.textMuted, fontSize: 12),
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
                              leading: Icon(Icons.bookmark, color: EpilogueTheme.accent),
                              title: Text(
                                bm.chapterTitle.isNotEmpty ? bm.chapterTitle : 'Bookmark',
                                style: TextStyle(color: EpilogueTheme.textPrimary, fontSize: 13),
                              ),
                              subtitle: Text(
                                bm.snippet,
                                style: TextStyle(color: EpilogueTheme.textMuted, fontSize: 12),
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
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _filterIndex == index;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.black : EpilogueTheme.textSecondary,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: EpilogueTheme.starGold,
      backgroundColor: EpilogueTheme.surface,
      onSelected: (_) => setState(() => _filterIndex = index),
    );
  }
}
