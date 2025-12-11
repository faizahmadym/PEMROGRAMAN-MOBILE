import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../consts.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final GenerativeModel _model;
  
  // TUGAS 3: Hapus 'final' agar sesi chat bisa di-reset (overwrite)
  late ChatSession _chatSession;

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // TUGAS 1: Persona Bot Spesifik (Bot Koki)
    // Saya ubah model ke 'gemini-1.5-flash' karena 2.5 belum umum/stabil.
    _model = GenerativeModel(
      model: 'gemini-2.5-flash', 
      apiKey: "AIzaSyBw3Y8BlhJiu4IDPJ-2hXeCSJw5gXCMYTQ",
      // Menambahkan System Instruction agar AI berperan sebagai Koki
      systemInstruction: Content.system(
        "Kamu adalah seorang Koki Profesional. Kamu hanya boleh menjawab pertanyaan seputar resep masakan, bumbu, dan teknik memasak. "
        "Jika pengguna bertanya tentang hal lain (seperti matematika, politik, coding), tolak dengan sopan dan katakan bahwa kamu hanya ahli memasak."
      ),
    );
    _chatSession = _model.startChat();
  }

  // TUGAS 3: Fungsi Reset Chat
  void _clearChat() {
    setState(() {
      // Mulai sesi chat baru, riwayat lama hilang dari memori sesi ini
      _chatSession = _model.startChat();
    });
    // Opsional: Tampilkan snackbar konfirmasi
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Riwayat chat telah dihapus.')),
    );
  }

  Future<void> _sendMessage() async {
    final message = _textController.text;
    if (message.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      _textController.clear();
      final response = await _chatSession.sendMessage(Content.text(message));

      if (response.text == null) {
        _showError('No response from API.');
        return;
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Ubah judul sesuai Persona
        title: const Text('Chef Assistant AI'),
        backgroundColor: Colors.deepOrange, // Warna tema koki
        foregroundColor: Colors.white,
        actions: [
          // TUGAS 3: Tombol Clear Chat
          IconButton(
            onPressed: _clearChat,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus Chat',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _chatSession.history.length,
              itemBuilder: (context, index) {
                final content = _chatSession.history.toList()[index];
                final text = content.parts
                    .whereType<TextPart>()
                    .map<String>((e) => e.text)
                    .join('');

                final isUser = content.role == 'user';

                // TUGAS 2: UI Enhancement (Avatar)
                // Menggunakan Row untuk menyusun Avatar dan Bubble Chat
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  child: Row(
                    mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar BOT (Jika bukan user, tampilkan di kiri)
                      if (!isUser) ...[
                        const CircleAvatar(
                          backgroundColor: Colors.deepOrange,
                          child: Icon(Icons.restaurant_menu, color: Colors.white), // Icon Koki
                        ),
                        const SizedBox(width: 8),
                      ],

                      // Bubble Chat
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser ? Colors.orange[100] : Colors.grey[200],
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                              bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                            ),
                          ),
                          child: MarkdownBody(data: text),
                        ),
                      ),

                      // Avatar USER (Jika user, tampilkan di kanan)
                      if (isUser) ...[
                        const SizedBox(width: 8),
                        const CircleAvatar(
                          backgroundColor: Colors.blueAccent,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(color: Colors.deepOrange),
            ),

          Container(
            padding: const EdgeInsets.all(8.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: 'Tanya resep masakan...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded),
                  color: Colors.deepOrange,
                  iconSize: 30,
                  onPressed: _isLoading ? null : _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}