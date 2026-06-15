import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Untuk efek getaran (Haptic Feedback) tanpa suara
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_markdown/flutter_markdown.dart'; // Untuk merender teks tebal & list

// Model untuk pesan chat
class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  late final GenerativeModel _model;
  late ChatSession _chatSession; // Menghapus 'final' agar bisa di-reset

  final List<ChatMessage> _messages = [];

  final List<String> _quickReplies = [
    "Cara buat usulan?",
    "Syarat pencairan dana",
    "Aturan upload LPJ?",
    "Apa itu Evaluasi WASPAS?",
    "Alur persetujuan PPK & WD2",
  ];

  @override
  void initState() {
    super.initState();
    _initGeminiAI();
    _sendInitialGreeting();
  }

  void _sendInitialGreeting() {
    _messages.add(
      ChatMessage(
        text:
            'Halo! Saya SATRIA Bot (Powered by AI) 🤖\n\nAsisten cerdas Anda untuk Sistem Pengajuan & Keuangan PNJ. Ada yang bisa saya bantu hari ini?',
        isUser: false,
      ),
    );
  }

  void _initGeminiAI() {
    // 👇 BUKU PANDUAN KAMPUS (Disuntikkan ke otak AI) 👇
    final systemInstruction = Content.system(
      'Kamu adalah SATRIA Bot, asisten virtual resmi untuk aplikasi SATRIA (Sistem Administrasi TOR & LPJ) milik Politeknik Negeri Jakarta (PNJ). '
      'Tugas utamamu adalah membantu dosen, mahasiswa, dan staf memahami alur pengajuan anggaran, KAK, RAB, pencairan dana, evaluasi SPK, dan LPJ. '
      '\n\nBERIKUT ADALAH BUKU PANDUAN SISTEM SATRIA: '
      '1. Alur Persetujuan: Usulan dibuat oleh Pengusul -> Dicek kelengkapannya oleh Verifikator -> Disetujui teknis oleh PPK -> Disetujui keuangannya oleh WD2. '
      '2. Pencairan Dana: Hanya bisa dilakukan oleh Bendahara SETELAH usulan berstatus Disetujui WD2. '
      '3. Aturan LPJ: Wajib diunggah maksimal 14 hari setelah dana dicairkan. Menggunakan fitur OCR pintar untuk scan nota/struk belanja. '
      '4. Evaluasi Kinerja (SPK WASPAS): Aplikasi SATRIA menggunakan metode WASPAS untuk merangking kinerja jurusan berdasarkan 4 kriteria utama: Kualitas Dokumen, Lead Time (Waktu Proses), Serapan Anggaran, dan Ketepatan Waktu Pengumpulan LPJ. '
      '\n\nINSTRUKSI JAWABAN: '
      '- Jawablah dengan ramah, sangat profesional, dan ringkas. '
      '- Gunakan format Markdown (huruf tebal dengan **, atau bullet points dengan -) untuk mempercantik dan merapikan jawabanmu. '
      '- PENTING: Jika pengguna bertanya hal di luar urusan kampus PNJ, birokrasi, atau sistem SATRIA (misal: cuaca, politik, resep masakan), tolak dengan sopan.',
    );

    _model = GenerativeModel(
      model: 'gemini-3.1-flash-lite',
      apiKey: _apiKey,
      systemInstruction: systemInstruction,
    );

    _chatSession = _model.startChat();
  }

  // 👇 FITUR SAPU BERSIH (Clear Chat & Reset Memory) 👇
  void _clearChat() {
    HapticFeedback.mediumImpact(); // Getaran saat tombol dihapus ditekan
    setState(() {
      _messages.clear();
      _messages.add(
        ChatMessage(
          text:
              'Sesi obrolan telah dibersihkan. 🧹\n\nAda hal lain yang ingin Anda tanyakan seputar SATRIA PNJ?',
          isUser: false,
        ),
      );
    });
    // Mulai ulang sesi agar AI lupa konteks obrolan sebelumnya
    _chatSession = _model.startChat();
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = text.trim();
    _textController.clear();

    HapticFeedback.lightImpact(); // Getaran ringan saat mengetik kirim

    setState(() {
      _messages.add(ChatMessage(text: userMessage, isUser: true));
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final response = await _chatSession.sendMessage(
        Content.text(userMessage),
      );
      final replyText =
          response.text ?? 'Maaf, sistem AI sedang mengalami gangguan.';

      setState(() {
        _isTyping = false;
        _messages.add(ChatMessage(text: replyText, isUser: false));
      });
      HapticFeedback.lightImpact(); // Getaran ringan saat balasan diterima
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            text:
                'Mohon maaf, koneksi ke server AI terputus. Pastikan koneksi internet stabil. (Error: $e)',
            isUser: false,
          ),
        );
      });
      _scrollToBottom();
    }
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
      backgroundColor: Colors.grey[50],
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo.shade800, Colors.blue.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.indigo.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.smart_toy,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SATRIA Bot',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.circle, color: Colors.greenAccent, size: 10),
                        SizedBox(width: 4),
                        Text(
                          'Powered by Gemini AI',
                          style: TextStyle(fontSize: 11, color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            foregroundColor: Colors.white,
            // 👇 TOMBOL SAPU BERSIH DI APPBAR 👇
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_sweep, color: Colors.white),
                tooltip: 'Bersihkan Obrolan',
                onPressed: _clearChat,
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildMessageBubble(msg);
              },
            ),
          ),

          if (_isTyping)
            Padding(
              padding: const EdgeInsets.only(left: 24.0, bottom: 12.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI sedang mengetik...',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          Container(
            height: 40,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickReplies.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _handleSubmitted(_quickReplies[index]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.indigo.shade100),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _quickReplies[index],
                          style: TextStyle(
                            color: Colors.indigo.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    bool isUser = message.isUser;
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.indigo.shade600],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],

          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: isUser ? null : Colors.white,
                gradient: isUser
                    ? LinearGradient(
                        colors: [Colors.indigo.shade600, Colors.blue.shade600],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isUser ? 20 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: isUser ? null : Border.all(color: Colors.grey.shade200),
              ),
              // 👇 RENDER MARKDOWN UNTUK JAWABAN AI 👇
              child: isUser
                  ? Text(
                      message.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    )
                  : MarkdownBody(
                      data: message.text,
                      selectable: true, // Teks AI bisa di-copy oleh user
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                          height: 1.5,
                        ),
                        strong: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ), // Teks tebal berwarna indigo
                        listBullet: const TextStyle(
                          color: Colors.indigo,
                          fontSize: 14,
                        ),
                      ),
                    ),
            ),
          ),

          if (isUser) ...[
            Container(
              margin: const EdgeInsets.only(left: 8),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.indigo.shade50,
                child: Icon(
                  Icons.person,
                  color: Colors.indigo.shade700,
                  size: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _textController,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Tanya SATRIA AI...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                onSubmitted: _handleSubmitted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade600, Colors.blue.shade500],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 22,
              ),
              onPressed: () => _handleSubmitted(_textController.text),
            ),
          ),
        ],
      ),
    );
  }
}
