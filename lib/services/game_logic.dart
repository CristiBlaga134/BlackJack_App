import 'dart:math';

class PlayingCard {
  final String rank; // 2,3,...,10,J,Q,K,A
  final String suit; // ♠ ♥ ♦ ♣

  PlayingCard(this.rank, this.suit);

  int get value {
    if (rank == 'A') return 11;
    if (rank == 'K' || rank == 'Q' || rank == 'J') return 10;
    return int.tryParse(rank) ?? 0;
  }

  @override
  String toString() => '$rank$suit';
}

class Deck {
  final List<PlayingCard> _cards = [];
  final _random = Random();

  Deck() {
    final ranks = ['2','3','4','5','6','7','8','9','10','J','Q','K','A'];
    final suits = ['♠','♥','♦','♣'];

    for (final r in ranks) {
      for (final s in suits) {
        _cards.add(PlayingCard(r, s));
      }
    }
    shuffle();
  }

  void shuffle() {
    _cards.shuffle(_random);
  }

  PlayingCard draw() {
    if (_cards.isEmpty) {
      // recreate deck if empty
      Deck newDeck = Deck();
      _cards.addAll(newDeck._cards);
    }
    return _cards.removeLast();
  }
}

int calculateScore(List<PlayingCard> hand) {
  int total = 0;
  int aces = 0;

  for (final card in hand) {
    total += card.value;
    if (card.rank == 'A') aces++;
  }

  // A poate fi 1 sau 11
  while (total > 21 && aces > 0) {
    total -= 10; // transforma un As din 11 in 1
    aces--;
  }

  return total;
}

String evaluateResult(List<PlayingCard> player, List<PlayingCard> dealer) {
  final playerScore = calculateScore(player);
  final dealerScore = calculateScore(dealer);

  if (playerScore > 21) return 'Bust! Dealer wins.';
  if (dealerScore > 21) return 'Dealer busts. You win!';
  if (playerScore > dealerScore) return 'You win!';
  if (playerScore < dealerScore) return 'Dealer wins.';
  return 'Push (tie).';
}
