import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  void playSound(int note) {
    final player = AudioPlayer();
    player.play(AssetSource('note$note.mp3')); // Chạy file note1.mp3 -> note7.mp3
  }

  Expanded buildKey({required int note, required Color color}) {
    return Expanded(
      child: TextButton(
        onPressed: () => playSound(note),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        child: Container(
          width: double.infinity,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF123A4A),
          title: const Center(child: Text('COLOR KEYS')),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildKey(note: 1, color: const Color(0xFFE76F51)),
              buildKey(note: 2, color: const Color(0xFFF4A261)),
              buildKey(note: 3, color: const Color(0xFFE9C46A)),
              buildKey(note: 4, color: const Color(0xFF2A9D8F)),
              buildKey(note: 5, color: const Color(0xFF348AA7)),
              buildKey(note: 6, color: const Color(0xFF5577A5)),
              buildKey(note: 7, color: const Color(0xFF8167A9)),
            ],
          ),
        ),
      ),
    );
  }
}
