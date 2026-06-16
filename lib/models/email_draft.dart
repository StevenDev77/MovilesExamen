class EmailDraft {
  final String recipient;
  final String subject;
  final String body;

  const EmailDraft({
    required this.recipient,
    required this.subject,
    required this.body,
  });

  EmailDraft copyWith({
    String? recipient,
    String? subject,
    String? body,
  }) {
    return EmailDraft(
      recipient: recipient ?? this.recipient,
      subject: subject ?? this.subject,
      body: body ?? this.body,
    );
  }
}
