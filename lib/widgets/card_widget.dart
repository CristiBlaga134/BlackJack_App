import 'package:flutter/material.dart';
import '../services/game_logic.dart';

class CardWidget extends StatelessWidget {
  final PlayingCard card;
  final bool hidden; // pentru cartea dealer-ului ascunsă

  const CardWidget({super.key, required this.card, this.hidden = false});

  @override
  Widget build(BuildContext context) {
    if (hidden) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: 50,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.red[900],
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    final isRed = card.suit == '♥' || card.suit == '♦';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 50,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black),
      ),
      child: Center(
        child: Text(
          card.toString(),
          style: TextStyle(
            fontSize: 20,
            color: isRed ? Colors.red : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
