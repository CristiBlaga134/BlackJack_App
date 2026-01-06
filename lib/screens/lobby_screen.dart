import 'package:flutter/material.dart';

class LobbyScreen extends StatelessWidget {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[900],
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Lobby"),
      ),
      body: const Center(
        child: Text(
          "Searching for players...",
          style: TextStyle(color: Colors.white, fontSize: 22),
        ),
      ),
    );
  }
}
