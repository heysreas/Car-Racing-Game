import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(CarGame());
}

class CarGame extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Full-Screen Highway Racing',
      home: GamePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GamePage extends StatefulWidget {
  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  double playerX = 0;
  double enemyY = -1;
  double enemyX = 1;
  int score = 0;
  bool gameStarted = false;
  bool gameOver = false;
  Timer? gameTimer;

  void startGame() {
    gameStarted = true;
    gameOver = false;
    score = 0;
    enemyY = -1;
    enemyX = getRandomX();
    gameTimer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      setState(() {
        enemyY += 0.03;

        if (enemyY > 1.2) {
          enemyY = -1;
          enemyX = getRandomX();
          score++;
        }

        if ((enemyY > 0.7 && enemyY < 0.9) && (enemyX - playerX).abs() < 0.3) {
          timer.cancel();
          gameOver = true;
        }
      });
    });
  }

  void moveLeft() {
    setState(() {
      if (playerX > -1) playerX -= 1;
    });
  }

  void moveRight() {
    setState(() {
      if (playerX < 1) playerX += 1;
    });
  }

  double getRandomX() {
    List<double> positions = [-1, 0, 1];
    return positions[Random().nextInt(3)];
  }

  void resetGame() {
    setState(() {
      playerX = 0;
      enemyY = -1;
      gameStarted = false;
      gameOver = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🔳 Fullscreen road background
          Positioned.fill(
            child: Image.asset(
              'assets/road.png',
              fit: BoxFit.cover,
            ),
          ),

          // 🛣️ Lane dividers
          ...List.generate(20, (index) {
            return Positioned(
              top: index * 40.0 + (enemyY * 400) % 40,
              left: MediaQuery.of(context).size.width / 2 - 5,
              child: Container(
                width: 10,
                height: 20,
                color: Colors.white,
              ),
            );
          }),

          // 🚗 Enemy car
          AnimatedContainer(
            alignment: Alignment(enemyX, enemyY),
            duration: Duration(milliseconds: 0),
            child: EnemyCar(),
          ),

          // 🏎️ Player car
          AnimatedContainer(
            alignment: Alignment(playerX, 0.9),
            duration: Duration(milliseconds: 0),
            child: PlayerCar(),
          ),

          // ▶️ Start button
          if (!gameStarted)
            Center(
              child: TextButton(
                onPressed: startGame,
                child: Text(
                  "START GAME",
                  style: TextStyle(fontSize: 30, color: Colors.white),
                ),
              ),
            ),

          // 🛑 Game over
          if (gameOver)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "GAME OVER",
                    style: TextStyle(
                      fontSize: 32,
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: resetGame,
                    child: Text(
                      "PLAY AGAIN",
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 🎮 Score and control buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(bottom: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Score: $score",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton(
                        onPressed: moveLeft,
                        child: Icon(Icons.arrow_left),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: moveRight,
                        child: Icon(Icons.arrow_right),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlayerCar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/redcar.png',
      width: 60,
      height: 100,
      fit: BoxFit.contain,
    );
  }
}

class EnemyCar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/greencar.png',
      width: 60,
      height: 100,
      fit: BoxFit.contain,
    );
  }
}
