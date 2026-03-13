import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// WeatherSearchBar — city input with search button.
// ─────────────────────────────────────────────────────────────────────────────

class WeatherSearchBar extends StatefulWidget {
  const WeatherSearchBar({
    super.key,
    required this.onSearch,
    this.initialCity = '',
  });

  final void Function(String city) onSearch;
  final String initialCity;

  @override
  State<WeatherSearchBar> createState() => _WeatherSearchBarState();
}

class _WeatherSearchBarState extends State<WeatherSearchBar> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCity);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final city = _controller.text.trim();
    if (city.isEmpty) return;
    _focusNode.unfocus();
    widget.onSearch(city);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.search, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              onSubmitted: (_) => _submit(),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search city...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          // Clear button — shown when field has text
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) => _controller.text.isNotEmpty
                ? IconButton(
                    icon:
                        Icon(Icons.close, color: Colors.white.withValues(alpha: 0.7)),
                    onPressed: () {
                      _controller.clear();
                      setState(() {});
                    },
                  )
                : const SizedBox.shrink(),
          ),
          // Search button
          GestureDetector(
            onTap: _submit,
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Text(
                'Go',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
