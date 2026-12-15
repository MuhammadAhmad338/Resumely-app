import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/chat_service.dart';
import '../services/telemetry.dart';
import '../state/cv_controller.dart';

class CoachPanel extends StatefulWidget {
  const CoachPanel({super.key, required this.controller});
  final CvController controller;

  @override
  State<CoachPanel> createState() => _CoachPanelState();
}

class _CoachPanelState extends State<CoachPanel> {
  late final TextEditingController _input;
  final _scroll = ScrollController();
  final _bottomAnchor = GlobalKey();
  final _chat = ChatService();
  bool _loading = false;
  bool _waiting = false;

  List<({bool user, String text})> get _messages =>
      widget.controller.coachMessages;

  static const suggestions = [
    'Review my CV and list the top three improvements.',
    'Rewrite my summary to be clearer and more specific.',
    'Turn my experience into stronger achievement statements.',
  ];

  @override
  void initState() {
    super.initState();
    _input = TextEditingController(text: widget.controller.coachDraft)
      ..addListener(_saveDraft);
  }

  void _saveDraft() => widget.controller.coachDraft = _input.text;

  Future<void> _send([String? suggestion]) async {
    final prompt = (suggestion ?? _input.text).trim();
    if (prompt.isEmpty || _loading) return;
    setState(() {
      _messages.add((user: true, text: prompt));
      _loading = true;
      _waiting = true;
      _input.clear();
    });
    _scrollToBottom(animated: true);
    Telemetry.log('coach_question', {
      'suggested': suggestion == null ? 'no' : 'yes',
    });
    var assistantIndex = -1;
    try {
      await for (final chunk in _chat.askStream(
        prompt,
        widget.controller.data,
      )) {
        if (!mounted) return;
        setState(() {
          _waiting = false;
          if (assistantIndex == -1) {
            _messages.add((user: false, text: chunk));
            assistantIndex = _messages.length - 1;
          } else {
            final current = _messages[assistantIndex];
            _messages[assistantIndex] = (
              user: false,
              text: current.text + chunk,
            );
          }
        });
        _scrollToBottom();
      }
    } catch (error) {
      Telemetry.log('coach_error', {'type': error.runtimeType.toString()});
      if (mounted) {
        setState(() {
          _waiting = false;
          final message = _errorMessage(error);
          if (assistantIndex == -1) {
            _messages.add((user: false, text: message));
          } else {
            final current = _messages[assistantIndex];
            _messages[assistantIndex] = (
              user: false,
              text: '${current.text}\n\n_${message}_',
            );
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _waiting = false;
        });
        _scrollToBottom(animated: true);
      }
    }
  }

  void _scrollToBottom({bool animated = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anchorContext = _bottomAnchor.currentContext;
      if (anchorContext == null || !anchorContext.mounted) return;
      Scrollable.ensureVisible(
        anchorContext,
        alignment: 1,
        duration: animated ? const Duration(milliseconds: 220) : Duration.zero,
        curve: Curves.easeOut,
      );
    });
  }

  String _errorMessage(Object error) {
    if (error is GeminiBusyException) {
      return 'The Coach is getting a lot of requests right now. I tried the '
          'backup model too, but it is also busy. Please try again in a moment.';
    }
    if (error is CoachConfigurationException) return error.message;
    return 'I could not reach the Coach. Please check your internet connection '
        'and try again.\n\n$error';
  }

  @override
  void dispose() {
    widget.controller.coachDraft = _input.text;
    _input.removeListener(_saveDraft);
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
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF5B4BE7), Color(0xFF806EF1)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x295B4BE7),
                          blurRadius: 22,
                          offset: Offset(0, 9),
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          LucideIcons.sparkles,
                          size: 36,
                          color: Colors.white,
                        ),
                        SizedBox(height: 13),
                        Text(
                          'Meet your CV coach',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Get focused feedback and stronger wording based on the CV you are building.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFEAE7FF),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'TRY ASKING',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF777487),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...suggestions.map(
                    (text) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: OutlinedButton.icon(
                        onPressed: () => _send(text),
                        icon: const Icon(LucideIcons.arrowUp, size: 17),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(text),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                itemCount: _messages.length + (_waiting ? 1 : 0) + 1,
                itemBuilder: (context, index) {
                  final anchorIndex = _messages.length + (_waiting ? 1 : 0);
                  if (index == anchorIndex) {
                    return SizedBox(key: _bottomAnchor, height: 1);
                  }
                  if (_waiting && index == _messages.length) {
                    return const _CoachTypingIndicator();
                  }
                  final message = _messages[index];
                  return Align(
                    alignment: message.user
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!message.user) ...[
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              LucideIcons.sparkles,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 520),
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: message.user
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(
                                  message.user ? 18 : 5,
                                ),
                                bottomRight: Radius.circular(
                                  message.user ? 5 : 18,
                                ),
                              ),
                              border: message.user
                                  ? null
                                  : Border.all(color: const Color(0xFFE7E5EE)),
                            ),
                            child: message.user
                                ? SelectableText(
                                    message.text,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      height: 1.45,
                                    ),
                                  )
                                : MarkdownBody(
                                    data: _cleanMarkdown(message.text),
                                    selectable: true,
                                    softLineBreak: true,
                                    styleSheet: MarkdownStyleSheet.fromTheme(
                                      Theme.of(context),
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
      SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE9E8F0))),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13),
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: 'Ask about your CV…',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE4E2EC)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              IconButton.filled(
                onPressed: _loading ? null : _send,
                style: IconButton.styleFrom(
                  fixedSize: const Size(40, 40),
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(LucideIcons.send, size: 18),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  static String _cleanMarkdown(String value) => value
      .replaceAll('&#x20;', ' ')
      .replaceAll('&#32;', ' ')
      .replaceAll(r'\*', '*');
}

class _CoachTypingIndicator extends StatefulWidget {
  const _CoachTypingIndicator();

  @override
  State<_CoachTypingIndicator> createState() => _CoachTypingIndicatorState();
}

class _CoachTypingIndicatorState extends State<_CoachTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              LucideIcons.sparkles,
              size: 15,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(5),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: const Color(0xFFE7E5EE)),
            ),
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (index) {
                  final phase = (_animation.value * 2 * math.pi) - (index * .8);
                  final lift = math.max(0.0, math.sin(phase));
                  return Transform.translate(
                    offset: Offset(0, -3 * lift),
                    child: Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.primary.withValues(
                          alpha: .35 + (.65 * lift),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
