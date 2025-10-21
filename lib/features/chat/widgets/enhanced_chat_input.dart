import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:giphy_get/giphy_get.dart';
import 'gif_picker_widget.dart';

/// 💬 Enhanced Chat Input - All messaging options in one place
class EnhancedChatInput extends StatefulWidget {
  final Function(String) onSendText;
  final Function(String) onSendImage;
  final Function(String) onSendFile;
  final Function(String) onSendVoice;
  final Function(GiphyGif) onSendGif;

  const EnhancedChatInput({
    Key? key,
    required this.onSendText,
    required this.onSendImage,
    required this.onSendFile,
    required this.onSendVoice,
    required this.onSendGif,
  }) : super(key: key);

  @override
  State<EnhancedChatInput> createState() => _EnhancedChatInputState();
}

class _EnhancedChatInputState extends State<EnhancedChatInput> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _showEmojiPicker = false;
  bool _showAttachments = false;
  bool _isRecording = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Attachments menu
        if (_showAttachments) _buildAttachmentsMenu(),
        
        // Emoji picker
        if (_showEmojiPicker) _buildEmojiPicker(),
        
        // Input row
        _buildInputRow(),
      ],
    );
  }

  Widget _buildInputRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A), // Smoky black
        border: Border(
          top: BorderSide(color: Color(0xFF00FF88), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Emoji button
          IconButton(
            icon: Icon(
              _showEmojiPicker ? Icons.keyboard : Icons.emoji_emotions_outlined,
              color: const Color(0xFF00FF88),
            ),
            onPressed: () {
              setState(() {
                _showEmojiPicker = !_showEmojiPicker;
                _showAttachments = false;
              });
            },
          ),

          // Text input
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0A),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: const Color(0xFF00FF88).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Message',
                  hintStyle: TextStyle(color: Colors.white38),
                  border: InputBorder.none,
                ),
                maxLines: 4,
                minLines: 1,
                onChanged: (text) {
                  setState(() {}); // Update send button state
                },
              ),
            ),
          ),

          const SizedBox(width: 4),

          // Attachment button or Send button
          if (_controller.text.trim().isEmpty) ...[
            IconButton(
              icon: const Icon(Icons.attach_file, color: Color(0xFF00FF88)),
              onPressed: () {
                setState(() {
                  _showAttachments = !_showAttachments;
                  _showEmojiPicker = false;
                });
              },
            ),
            IconButton(
              icon: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                color: const Color(0xFF00FF88),
              ),
              onPressed: _toggleVoiceRecording,
            ),
          ] else
            // Send button
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF00FF88),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.black),
                onPressed: _sendMessage,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsMenu() {
    return Container(
      height: 200,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(
          bottom: BorderSide(color: Color(0xFF00FF88), width: 0.5),
        ),
      ),
      child: GridView.count(
        crossAxisCount: 4,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _buildAttachmentOption(
            icon: Icons.camera_alt,
            label: 'Camera',
            color: Colors.pink,
            onTap: () => _pickImage(ImageSource.camera),
          ),
          _buildAttachmentOption(
            icon: Icons.photo_library,
            label: 'Gallery',
            color: Colors.purple,
            onTap: () => _pickImage(ImageSource.gallery),
          ),
          _buildAttachmentOption(
            icon: Icons.insert_drive_file,
            label: 'Document',
            color: Colors.blue,
            onTap: _pickFile,
          ),
          _buildAttachmentOption(
            icon: Icons.gif_box_rounded,
            label: 'GIF',
            color: const Color(0xFF00FF88),
            onTap: _pickGif,
          ),
          _buildAttachmentOption(
            icon: Icons.location_on,
            label: 'Location',
            color: Colors.green,
            onTap: () {
              // TODO: Implement location sharing
              _showToast('Location sharing coming soon!');
            },
          ),
          _buildAttachmentOption(
            icon: Icons.contacts,
            label: 'Contact',
            color: Colors.orange,
            onTap: () {
              // TODO: Implement contact sharing
              _showToast('Contact sharing coming soon!');
            },
          ),
          _buildAttachmentOption(
            icon: Icons.poll,
            label: 'Poll',
            color: Colors.cyan,
            onTap: () {
              // TODO: Implement polls
              _showToast('Polls coming soon!');
            },
          ),
          _buildAttachmentOption(
            icon: Icons.music_note,
            label: 'Audio',
            color: Colors.red,
            onTap: _pickAudio,
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        setState(() => _showAttachments = false);
        onTap();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiPicker() {
    return SizedBox(
      height: 300,
      child: EmojiPicker(
        onEmojiSelected: (category, emoji) {
          _controller.text += emoji.emoji;
          setState(() {});
        },
        config: const Config(
          emojiViewConfig: EmojiViewConfig(
            columns: 7,
            backgroundColor: Color(0xFF0A0A0A),
            emojiSizeMax: 32,
          ),
          skinToneConfig: SkinToneConfig(),
          categoryViewConfig: CategoryViewConfig(
            iconColor: Colors.grey,
            iconColorSelected: Color(0xFF00FF88),
            backgroundColor: Color(0xFF1A1A1A),
          ),
          bottomActionBarConfig: BottomActionBarConfig(
            backgroundColor: Color(0xFF1A1A1A),
          ),
        ),
      ),
    );
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSendText(text);
      _controller.clear();
      setState(() {});
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await _imagePicker.pickImage(source: source);
    if (image != null) {
      widget.onSendImage(image.path);
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.isNotEmpty) {
      widget.onSendFile(result.files.first.path!);
    }
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );
    if (result != null && result.files.isNotEmpty) {
      widget.onSendFile(result.files.first.path!);
    }
  }

  Future<void> _pickGif() async {
    try {
      final gif = await GiphyGet.getGif(
        context: context,
        apiKey: 'DOctJdRwATKdIMckvWjAkErKftp38oFJ', // 🔥 Giphy API 
        lang: GiphyLanguage.english,
        tabColor: const Color(0xFF00FF88),
      );

      if (gif != null) {
        widget.onSendGif(gif);
      }
    } catch (e) {
      _showToast('Add Giphy API key to use GIFs');
    }
  }

  void _toggleVoiceRecording() {
    setState(() {
      _isRecording = !_isRecording;
    });

    if (_isRecording) {
      // TODO: Start recording
      _showToast('Recording voice message...');
    } else {
      // TODO: Stop recording and send
      _showToast('Voice message sent!');
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF00FF88),
      ),
    );
  }
}
