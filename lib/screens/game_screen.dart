import 'package:flutter/material.dart';
import '../services/game_logic.dart';
import '../widgets/card_widget.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;

  StreamSubscription<AccelerometerEvent>? _accelSub;
  bool _tiltReady = true;


  StreamSubscription<GyroscopeEvent>? _gyroSub;
  bool _cardsHidden = false;
  bool _gyroReady = true;
  late Deck _deck;
  List<PlayingCard> _playerHand = [];
  List<PlayingCard> _dealerHand = [];
  bool _roundFinished = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _startNewRound();

    _accelSub = accelerometerEvents.listen((event) {
      _handleTilt(event);
    });

    _gyroSub = gyroscopeEvents.listen((event) {
      _handleGyro(event);
    });
  }

  Future<void> _loadUserData() async {
    final userId = _authService.currentUser?.uid;
    if (userId != null) {
      final userData = await _authService.getUserData(userId);
      setState(() {
        _currentUser = userData;
      });
    }
  }

  void _handleTilt(AccelerometerEvent event) {
    if (_roundFinished) return;


    final double tiltX = event.x;

    const double tiltThreshold = 7.0;


    if (_tiltReady && tiltX < -tiltThreshold) {
      _tiltReady = false;
      _onStand();
    }

    else if (_tiltReady && tiltX > tiltThreshold) {
      _tiltReady = false;
      _onHit();
    }


    if (tiltX.abs() < 3.0) {
      _tiltReady = true;
    }
  }

  void _handleGyro(GyroscopeEvent event) {
    if (!_gyroReady) return;


    final double flipStrength = event.x.abs();


    const double flipThreshold = 9.0;

    if (flipStrength > flipThreshold) {
      _gyroReady = false;

      setState(() {
        _cardsHidden = !_cardsHidden;
      });


      Future.delayed(const Duration(milliseconds: 700), () {
        _gyroReady = true;
      });
    }
  }



  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  void _startNewRound() {
    _deck = Deck();
    _playerHand = [];
    _dealerHand = [];
    _roundFinished = false;

    _tiltReady = true;
    _cardsHidden = false;


    _playerHand.add(_deck.draw());
    _dealerHand.add(_deck.draw());
    _playerHand.add(_deck.draw());
    _dealerHand.add(_deck.draw());

    setState(() {});
  }

  void _onHit() {
    if (_roundFinished) return;

    setState(() {
      _playerHand.add(_deck.draw());
    });

    if (calculateScore(_playerHand) > 21) {
      _finishRound();
    }
  }

  void _onStand() {
    if (_roundFinished) return;

    setState(() {

      while (calculateScore(_dealerHand) < 17) {
        _dealerHand.add(_deck.draw());
      }
      _roundFinished = true;
    });

    _showResultDialog();
  }

  void _finishRound() {
    setState(() {

      _roundFinished = true;
    });
    _showResultDialog();
  }

  void _showResultDialog() {
    final result = evaluateResult(_playerHand, _dealerHand);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF00210f),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                "Round result",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                result,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _startNewRound();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[800],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "Play again",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white54),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "Close",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final playerScore = calculateScore(_playerHand);


    final bool dealerRevealed = _roundFinished;
    final int dealerScore = calculateScore(
      dealerRevealed ? _dealerHand : [_dealerHand.first],
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF006400), Color(0xFF013220)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 40),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: const [
                          Text(
                            "Blackjack",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            "Game",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.exit_to_app, color: Colors.white),
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(context, "/", (_) => false);
                      },
                    ),
                  ],
                ),


                const SizedBox(height: 8),
                const Divider(color: Colors.white54),

                const SizedBox(height: 12),


                _buildSectionTitle("Dealer"),
                const SizedBox(height: 8),
                _buildCardRow(isDealer: true),
                const SizedBox(height: 8),
                Text(
                  "Score: $dealerScore",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 28),


                _buildSectionTitle(_currentUser?.username ?? "Player"),
                const SizedBox(height: 8),
                _buildCardRow(isDealer: false),
                const SizedBox(height: 8),
                Text(
                  "Score: $playerScore",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),

                const Spacer(),


                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.arrow_back, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "Tilt Left = Stand",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Tilt Right = Hit",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white),
                        ],
                      ),
                      SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.screen_rotation, color: Colors.white),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              "Flip phone down/up = Hide/Show player cards (Gyroscope)",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _actionButton(
                      label: "Hit",
                      color: Colors.black,
                      onPressed: _roundFinished ? null : _onHit,
                    ),
                    _actionButton(
                      label: "Stand",
                      color: Colors.orange[800]!,
                      onPressed: _roundFinished ? null : _onStand,
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildCardRow({required bool isDealer}) {
    final hand = isDealer ? _dealerHand : _playerHand;

    if (hand.isEmpty) {
      return const SizedBox.shrink();
    }


    if (isDealer) {
      if (_roundFinished) {

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: hand.map((c) => CardWidget(card: c)).toList(),
          ),
        );
      } else {

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CardWidget(card: hand.first),
              for (int i = 1; i < hand.length; i++)
                CardWidget(
                  card: PlayingCard('?', '♠'),
                  hidden: true,
                ),
            ],
          ),
        );
      }
    }


    if (_cardsHidden) {

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: hand
              .map(
                (_) => CardWidget(
              card: PlayingCard('?', '♠'),
              hidden: true,
            ),
          )
              .toList(),
        ),
      );
    }


    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: hand.map((c) => CardWidget(card: c)).toList(),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(130, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}