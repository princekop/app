import 'package:flutter/material.dart';
import 'package:giphy_get/giphy_get.dart';

/// 🎬 GIF Picker Widget - Powered by Giphy
class GifPickerWidget extends StatelessWidget {
  final Function(GiphyGif) onGifSelected;
  
  const GifPickerWidget({
    Key? key,
    required this.onGifSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.gif_box_rounded, color: Color(0xFF00FF88)),
      onPressed: () => _showGifPicker(context),
      tooltip: 'Send GIF',
    );
  }

  Future<void> _showGifPicker(BuildContext context) async {
    try {
      // Get free API key from: https://developers.giphy.com/
      // For now using demo key (limited requests)
      final gif = await GiphyGet.getGif(
        context: context,
        apiKey: 'DOctJdRwATKdIMckvWjAkErKftp38oFJ', // 🔥 Giphy API
        lang: GiphyLanguage.english,
        randomID: 'zingo-app',
        searchText: 'Search GIFs',
        tabColor: const Color(0xFF00FF88), // Neon green
      );

      if (gif != null) {
        onGifSelected(gif);
      }
    } catch (e) {
      print('❌ GIF picker error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add Giphy API key in gif_picker_widget.dart'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

/// GIF Picker Button with Custom Style
class AnimatedGifButton extends StatefulWidget {
  final Function(GiphyGif) onGifSelected;

  const AnimatedGifButton({
    Key? key,
    required this.onGifSelected,
  }) : super(key: key);

  @override
  State<AnimatedGifButton> createState() => _AnimatedGifButtonState();
}

class _AnimatedGifButtonState extends State<AnimatedGifButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_controller.value * 0.1),
          child: IconButton(
            icon: const Icon(
              Icons.gif_box_rounded,
              color: Color(0xFF00FF88),
              size: 28,
            ),
            onPressed: () => _showGifPicker(context),
            tooltip: 'Send GIF',
          ),
        );
      },
    );
  }

  Future<void> _showGifPicker(BuildContext context) async {
    try {
      final gif = await GiphyGet.getGif(
        context: context,
        apiKey: 'DOctJdRwATKdIMckvWjAkErKftp38oFJ', // 🔥 Giphy API
        lang: GiphyLanguage.english,
        randomID: 'zingo',
        searchText: 'Find the perfect GIF',
        tabColor: const Color(0xFF00FF88),
      );

      if (gif != null) {
        widget.onGifSelected(gif);
      }
    } catch (e) {
      print('❌ GIF error: $e');
    }
  }
}
