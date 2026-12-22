enum ChatAuthor { user, bot }

class ChatNavigateAction {
  const ChatNavigateAction({
    required this.label,
    required this.destNodeId,
    this.destinationLabel,
  });

  final String label;
  final String destNodeId;
  final String? destinationLabel;
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.author,
    required this.text,
    required this.timestamp,
    this.navigateAction,
  });

  final String id;
  final ChatAuthor author;
  final String text;
  final DateTime timestamp;
  final ChatNavigateAction? navigateAction;
}
