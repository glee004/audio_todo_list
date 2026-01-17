import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../services/transcription_service.dart';
import '../services/audio_recording_service.dart';
import 'widgets/todo_item_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showAddDialog(BuildContext context) {
    final textController = TextEditingController();
    final transcriptionService = TranscriptionService();
    final audioRecorder = AudioRecordingService();
    
    // State variables for the dialog
    String? recordedPath;
    bool isRecording = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('New Task'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: textController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Enter task...',
                  ),
                  onSubmitted: (_) {
                    if (textController.text.isNotEmpty) {
                      context.read<TodoProvider>().addTask(
                        textController.text,
                        audioPath: recordedPath,
                      );
                      Navigator.pop(context);
                    }
                  },
                ),
                const SizedBox(height: 10),
                // Transcription UI
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      transcriptionService.isListening ? 'Listening...' : 'Text from Speech',
                      style: TextStyle(
                        fontSize: 12,
                        color: transcriptionService.isListening ? Colors.red : Colors.grey,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        transcriptionService.isListening ? Icons.mic : Icons.mic_none,
                        color: transcriptionService.isListening ? Colors.red : null,
                      ),
                      onPressed: () async {
                        if (transcriptionService.isListening) {
                          await transcriptionService.stopListening();
                          setState(() {});
                        } else {
                          bool available = await transcriptionService.initialize();
                          if (available) {
                            setState(() {});
                            await transcriptionService.startListening(
                              onResult: (text) {
                                textController.text = text;
                                setState(() {});
                              },
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
                // Audio Recording UI
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      isRecording ? 'Recording...' : (recordedPath != null ? 'Audio Attached' : 'Attach Voice Memo'),
                      style: TextStyle(
                        fontSize: 12,
                        color: isRecording ? Colors.red : Colors.grey,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isRecording ? Icons.stop_circle : (recordedPath != null ? Icons.check_circle : Icons.fiber_manual_record),
                        color: isRecording ? Colors.red : (recordedPath != null ? Colors.green : Colors.blue),
                      ),
                      onPressed: () async {
                        if (isRecording) {
                           final path = await audioRecorder.stopRecording();
                           setState(() {
                             isRecording = false;
                             recordedPath = path;
                           });
                        } else {
                           await audioRecorder.startRecording();
                           setState(() {
                             isRecording = true;
                             recordedPath = null; // Reset previous recording
                           });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  if (textController.text.isNotEmpty) {
                    context.read<TodoProvider>().addTask(
                      textController.text,
                      audioPath: recordedPath,
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        centerTitle: true,
      ),
      body: Consumer<TodoProvider>(
        builder: (context, provider, child) {
          if (provider.items.isEmpty) {
            return const Center(
              child: Text(
                'No tasks yet. Add one!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              // Web / Desktop View (Wide)
              if (constraints.maxWidth > 600) {
                return Center(
                  child: SizedBox(
                    width: 600,
                    child: ListView.builder(
                      itemCount: provider.items.length,
                      itemBuilder: (context, index) {
                        return TodoItemTile(item: provider.items[index]);
                      },
                    ),
                  ),
                );
              }
              // Mobile View
              else {
                return ListView.builder(
                  itemCount: provider.items.length,
                  itemBuilder: (context, index) {
                    return TodoItemTile(item: provider.items[index]);
                  },
                );
              }
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
