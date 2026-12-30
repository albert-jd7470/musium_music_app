import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../providers/search_provider.dart';

class SearchBarWidget extends StatefulWidget {
  final TextEditingController controller;
  const SearchBarWidget({super.key, required this.controller});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  void _onSearchSubmit(String query) {
    if (query.isNotEmpty) {
      Provider.of<SearchProvider>(context, listen: false).searchSongs(query);
    } else {
      Provider.of<SearchProvider>(context, listen: false).clearSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);
    final isWide = ResponsiveHelper.isWide(context);

    Widget searchField = Container(
      decoration: BoxDecoration(
        color: const Color(0xFF222228),
        borderRadius: BorderRadius.circular(30.0),
        border: Border.all(color: Colors.white12),
      ),
      child: TextField(
        controller: widget.controller,
        onSubmitted: _onSearchSubmit,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search songs, artists, or albums...',
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 15,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF1ED760),
            size: 22,
          ),
          suffixIcon: widget.controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white54, size: 20),
                  onPressed: () {
                    widget.controller.clear();
                    _onSearchSubmit('');
                    setState(() {});
                  },
                )
              : const Icon(
                  Icons.mic_none,
                  color: Colors.white38,
                  size: 20,
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
        ),
        style: const TextStyle(color: Colors.white),
        onChanged: (_) {
          setState(() {});
        },
      ),
    );

    if (isWide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: searchField,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
      child: searchField,
    );
  }
}
