import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';

/// Form endpoint that receives reports as JSON. Google Play requires apps with
/// an AI chat to offer reporting without leaving the app.
///
/// Set with `--dart-define=REPORT_URL=https://...`; the report button is hidden
/// without it.
const reportUrl = String.fromEnvironment('REPORT_URL');

const _maxReplyLength = 5000;

/// Sends one reply to the developer. Throws [DioException] on failure.
Future<void> sendReplyReport(
  Dio dio, {
  required String url,
  required String reply,
  required String note,
  required String model,
}) =>
    dio.post<dynamic>(
      url,
      data: {
        'reply': reply.length > _maxReplyLength
            ? reply.substring(0, _maxReplyLength)
            : reply,
        'note': note,
        'model': model,
      },
      options: Options(
        contentType: Headers.jsonContentType,
        headers: {'accept': Headers.jsonContentType},
      ),
    );

/// Lets the user report [reply], and tells them whether it was sent.
Future<void> showReportDialog(BuildContext context, String reply) async {
  final sent = await showDialog<bool>(
    context: context,
    builder: (_) => ReportDialog(
      onSend: (note) => sendReplyReport(
        getIt<Dio>(),
        url: reportUrl,
        reply: reply,
        note: note,
        model: getIt<ChatApiService>().selectedModel,
      ),
    ),
  );
  if ((sent ?? false) && context.mounted) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(context.l10n.reportSent)));
  }
}

/// Closes with `true` once [onSend] succeeds; stays open with an error if not.
class ReportDialog extends StatefulWidget {
  const ReportDialog({required this.onSend, super.key});

  final Future<void> Function(String note) onSend;

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final _note = TextEditingController();
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      await widget.onSend(_note.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.reportReply),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.reportBody),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            enabled: !_sending,
            maxLength: 500,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              labelText: l10n.reportNote,
              errorText: _failed ? l10n.reportFailed : null,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _send,
          child: Text(l10n.send),
        ),
      ],
    );
  }
}
