import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/todo_item.dart';
import '../../providers/todo_provider.dart';
import '../../services/audio_recording_service.dart';

class TodoItemTile extends StatelessWidget {
  final TodoItem item;

  const TodoItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: item.isDone,
        onChanged: (_) {
          context.read<TodoProvider>().toggleTask(item.id);
        },
      ),
      title: Text(
        item.title,
        style: TextStyle(
          decoration: item.isDone ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
            if (item.hasAudio && item.audioPath != null)
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {
                 final player = AudioRecordingService();
                 player.playAudio(item.audioPath!);
              },
            ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              context.read<TodoProvider>().removeTask(item.id);
            },
          ),
        ],
      ),
    );
  }
}
