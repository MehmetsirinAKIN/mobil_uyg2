import 'package:flutter/material.dart';

class SearchResultsInfo extends StatelessWidget {
  final String searchTerm;
  final int resultCount;
  final int totalCount;
  final VoidCallback onShowAll;

  const SearchResultsInfo({
    super.key,
    required this.searchTerm,
    required this.resultCount,
    required this.totalCount,
    required this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    if (searchTerm.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
          const SizedBox(width: 4),
          Text(
            '$resultCount kelime bulundu',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
          const Spacer(),
          if (resultCount != totalCount)
            TextButton(
              onPressed: onShowAll,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
              ),
              child: Text(
                'Tümünü Göster',
                style: TextStyle(
                  color: Colors.blue.shade600,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}