import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme.dart';
import '../../data/remote/copilot_api.dart';

class _Msg {
  _Msg(this.fromUser, this.text);
  final bool fromUser;
  final String text;
}

/// AI Co-Pilot (M12) — chat over farm data + snap-a-photo disease diagnostics.
class CopilotScreen extends ConsumerStatefulWidget {
  const CopilotScreen({super.key});

  @override
  ConsumerState<CopilotScreen> createState() => _CopilotScreenState();
}

class _CopilotScreenState extends ConsumerState<CopilotScreen> {
  final _controller = TextEditingController();
  final _messages = <_Msg>[];
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final message = text.trim();
    if (message.isEmpty || _busy) return;
    setState(() {
      _messages.add(_Msg(true, message));
      _busy = true;
      _controller.clear();
    });
    try {
      final reply = await ref.read(copilotApiProvider).chat(message);
      setState(() => _messages.add(_Msg(false, reply.reply)));
    } catch (_) {
      setState(() => _messages.add(_Msg(false, 'Sorry — I couldn’t answer that just now.')));
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _diagnose() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 80);
    if (file == null) return;
    setState(() {
      _messages.add(_Msg(true, '📷 Sent a photo for diagnosis'));
      _busy = true;
    });
    try {
      final bytes = await File(file.path).readAsBytes();
      final result = await ref.read(copilotApiProvider).diagnose(
            imageBase64: base64Encode(bytes),
            mediaType: 'image/jpeg',
          );
      final text = [
        result['diagnosis'],
        if ((result['treatment'] ?? '').toString().isNotEmpty) '\n${result['treatment']}',
      ].join();
      setState(() => _messages.add(_Msg(false, text)));
    } catch (_) {
      setState(() => _messages.add(_Msg(false, 'Couldn’t analyse that photo. Try again.')));
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GitakoColors.background,
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('Co-Pilot', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const _EmptyHint()
                : ListView.builder(
                    padding: const EdgeInsets.all(GitakoSpacing.lg),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => _Bubble(msg: _messages[i]),
                  ),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Thinking…', style: TextStyle(color: GitakoColors.textSecondary)),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, GitakoSpacing.md),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.camera_alt_outlined),
                    onPressed: _busy ? null : _diagnose,
                    tooltip: 'Diagnose a photo',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: 'Ask Gitako…',
                        filled: true,
                        fillColor: GitakoColors.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(GitakoRadius.md),
                          borderSide: const BorderSide(color: GitakoColors.border),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: GitakoColors.brand),
                    onPressed: _busy ? null : () => _send(_controller.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.msg});
  final _Msg msg;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: msg.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: GitakoSpacing.sm),
        padding: const EdgeInsets.all(GitakoSpacing.md),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: msg.fromUser ? GitakoColors.brandSoft : GitakoColors.surface,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          border: Border.all(color: GitakoColors.border),
        ),
        child: Text(msg.text, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();
  @override
  Widget build(BuildContext context) {
    const examples = [
      'How is my cash position?',
      'Which tasks are due this week?',
      'How is my flock performing?',
    ];
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_outlined, color: GitakoColors.textSecondary, size: 36),
            const SizedBox(height: GitakoSpacing.md),
            const Text('Ask about money, performance, tasks or stock —\nor tap the camera to diagnose a photo.',
                textAlign: TextAlign.center,
                style: TextStyle(color: GitakoColors.textSecondary)),
            const SizedBox(height: GitakoSpacing.md),
            for (final e in examples)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('“$e”', style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}
