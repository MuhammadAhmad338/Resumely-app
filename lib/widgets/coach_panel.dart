import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../state/cv_controller.dart';

class CoachPanel extends StatefulWidget {
  const CoachPanel({super.key, required this.controller});
  final CvController controller;

  @override
  State<CoachPanel> createState() => _CoachPanelState();
}

class _CoachPanelState extends State<CoachPanel> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _chat = ChatService();
  final List<({bool user, String text})> _messages = [];
  bool _loading = false;

  static const suggestions = [
    'Review my CV and list the top three improvements.',
    'Rewrite my summary to be clearer and more specific.',
    'Turn my experience into stronger achievement statements.',
  ];

  Future<void> _send([String? suggestion]) async {
    final prompt = (suggestion ?? _input.text).trim();
    if (prompt.isEmpty || _loading) return;
    setState(() {
      _messages.add((user: true, text: prompt));
      _loading = true;
      _input.clear();
    });
    try {
      final response = await _chat.ask(prompt, widget.controller.data);
      if (mounted) setState(() => _messages.add((user: false, text: response)));
    } catch (error) {
      if (mounted) {
        setState(
          () => _messages.add((
            user: false,
            text:
                'I could not reach the coach. Check API_BASE_URL and that /api/chat is running.\n\n$error',
          )),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            _scroll.animateTo(
              _scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: _messages.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 48,
                    color: Color(0xFF5B5BD6),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'AI CV Coach',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ask for feedback based on the CV you are editing. Your Gemini key stays on the Next.js server.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ...suggestions.map(
                    (text) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: OutlinedButton(
                        onPressed: () => _send(text),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(text),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(18),
                itemCount: _messages.length + (_loading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }
                  final message = _messages[index];
                  return Align(
                    alignment: message.user
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 560),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: message.user
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: message.user
                            ? null
                            : Border.all(color: Colors.grey.shade200),
                      ),
                      child: SelectableText(message.text),
                    ),
                  );
                },
              ),
      ),
      SafeArea(
        top: false,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Ask about your CV…',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _loading ? null : _send,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
