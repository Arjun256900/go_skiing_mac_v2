import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_skiing_mac_v2/database_helper.dart';
import 'package:go_skiing_mac_v2/game_item.dart';
import 'package:go_skiing_mac_v2/rankings_screen.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:video_player/video_player.dart';

class GameController extends GetxController {
  VideoPlayerController? bgmController;
  VideoPlayerController? coinController;
  VideoPlayerController? jumpController;
  VideoPlayerController? gameOverController;

  @override
  void onInit() {
    super.onInit();
    final options = VideoPlayerOptions(mixWithOthers: true);
    bgmController = VideoPlayerController.asset(
      "assets/bgm.mp3",
      videoPlayerOptions: options,
    )..initialize().then((_) => bgmController?.setLooping(true));

    jumpController = VideoPlayerController.asset(
      "assets/jump.wav",
      videoPlayerOptions: options,
    )..initialize();
    coinController = VideoPlayerController.asset(
      "assets/coin.wav",
      videoPlayerOptions: options,
    )..initialize();
    gameOverController = VideoPlayerController.asset(
      "assets/game_over.wav",
      videoPlayerOptions: options,
    )..initialize();
  }

  var tick = 0.obs;

  StreamSubscription? accSub;
  Timer? countdownTimer;
  Timer? spawnTimer;
  Timer? physicsTimer;

  var items = <GameItem>[].obs;

  String playerName = "";
  double screenHeight = 0;
  double screenWidth = 0;
  double gameSpeed = 5.0;
  final double maxGameSpeed = 10.0;
  double treeOffset = 0;

  double playerX = 0;
  double playerY = 0;
  final double groundLevel = 120;

  var coins = 10.obs;
  var time = 0.obs;
  var isPaused = false.obs;
  var isGameOver = false.obs;
  var isInvincible = false.obs;

  double currentSlope = 5 * pi / 180;
  final double maxSlope = 5 * pi / 180;
  double currentTiltX = 0;

  final double jumpPower = 16;
  final double gravity = -0.8;
  double playerVelocityY = 0;

  int obstacles = 0;

  void initialize(String name, double width, double height) {
    screenHeight = height;
    screenWidth = width;
    playerName = name;

    playerX = width * 0.4;
    playerY = groundLevel;
  }

  void startGame() {
    items.clear();

    coins.value = 10;
    time.value = 0;
    isPaused.value = false;
    isGameOver.value = false;
    isInvincible.value = false;
    playerY = groundLevel;

    bgmController?.setVolume(1.0);
    bgmController?.play();

    startTimers();
  }

  void startTimers() {
    accSub?.cancel();
    accSub = accelerometerEventStream().listen((event) {
      currentTiltX = event.x;
    });

    countdownTimer?.cancel();
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isPaused.value && !isGameOver.value && currentSlope != 0) {
        time.value++;
        if (isInvincible.value) {
          playerInvincible();
        }
      }
    });

    spawnTimer?.cancel();
    spawnTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!isPaused.value && !isGameOver.value && currentSlope != 0) {
        spawnItem();
      }
    });

    physicsTimer?.cancel();
    physicsTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!isPaused.value && !isGameOver.value) {
        updatePhysics();
      }
    });
  }

  void jump() {
    if (playerY <= groundLevel) {
      playerVelocityY += jumpPower;
      playerY += playerVelocityY;
      jumpController?.seekTo(Duration.zero);
      jumpController?.play();
    }
  }

  void updatePhysics() {
    List<GameItem> collectedItems = [];

    playerVelocityY += gravity;
    playerY += playerVelocityY;
    if (playerY <= groundLevel) {
      playerY = groundLevel;
      playerVelocityY = 0;
    }

    if (currentTiltX > 1.5) {
      currentSlope = max(0.0, currentSlope - 0.05 * pi / 180);
    } else if (currentTiltX < -1.5) {
      currentSlope = min(maxSlope, currentSlope + 0.05 * pi / 180);
    }

    final tiltRatio = currentSlope / maxSlope;

    double maxVolume = 1.0;
    double minVolume = 0.2;
    double volume = minVolume + ((maxVolume - minVolume) * tiltRatio);
    bgmController?.setVolume(volume);

    if (currentSlope == 0.0) {
      gameSpeed = 0;
    } else {
      gameSpeed = 2.0 + ((maxGameSpeed - 2.0) * tiltRatio);
    }

    final double playerHeight = 80;
    final double playerWidth = 80;
    final double itemHeight = 40;
    final double itemWidth = 40;

    for (var item in items) {
      item.x -= gameSpeed;

      final collisionX =
          (playerX < item.x + itemWidth) && (playerX + playerWidth > item.x);
      final collisionY =
          (playerY < item.y + itemHeight) && (playerY + playerHeight > item.y);

      final hasCrossed =
          !collisionY &&
          !collisionX &&
          !item.hasCrossed &&
          (item.x + itemWidth < playerX);

      if (hasCrossed) {
        item.hasCrossed = true;
        obstacles++;
      }

      if (collisionY && collisionX) {
        if (item.itemType == ItemType.obstacle) {
          if (!isInvincible.value) {
            triggerGameOver();
          }
        } else {
          coins.value++;
          collectedItems.add(item);
          coinController?.play();
        }
      }
    }

    items.removeWhere((item) => collectedItems.contains(item) || item.x < -50);

    treeOffset -= gameSpeed * 0.5;
    if (treeOffset < -screenWidth) {
      treeOffset += screenWidth;
    }
    tick.value++;
  }

  void triggerGameOver() async {
    endGame();

    showSnackbar();

    final rankingMap = {
      "name": playerName,
      "coins": coins.value,
      "time": time.value,
      "obstacles": obstacles,
    };
    final db = DatabaseHelper.instance;
    final newId = await db.insertRankign(rankingMap);

    Get.defaultDialog(
      barrierDismissible: false,
      title: "Game Over",
      content: Column(
        crossAxisAlignment: .start,
        children: [
          Text("Player: $playerName"),
          Text("Coins: ${coins.value.toString()}"),
          Text("Duration: ${time.value.toString()}"),
        ],
      ),
      cancel: ElevatedButton(
        onPressed: () {
          Get.back();
          Get.to(RankingsScreen(newId: newId));
        },
        child: Text("Go To Rankings"),
      ),
      confirm: ElevatedButton(
        onPressed: () {
          Get.back();
          startGame();
        },
        child: Text("Restart"),
      ),
    );
  }

  void spawnItem() {
    final random = Random();
    final ItemType itemType = random.nextBool()
        ? ItemType.coin
        : ItemType.obstacle;

    items.add(
      GameItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        x: screenWidth + 50,
        y: groundLevel,
        itemType: itemType,
        hasCrossed: false,
      ),
    );
  }

  void playerInvincible() {
    if (coins.value > 0) {
      coins.value--;
      isInvincible.value = true;
    } else {
      isInvincible.value = false;
    }
  }

  void showSnackbar() {
    Get.snackbar(
      "Attention",
      "Mobile phone device vibrates",
      duration: const Duration(milliseconds: 700),
    );
  }

  void cancelTimers() {
    accSub?.cancel();
    spawnTimer?.cancel();
    countdownTimer?.cancel();
    physicsTimer?.cancel();
  }

  void endGame() {
    isGameOver.value = true;

    bgmController?.pause();
    cancelTimers();
  }

  void pause() {
    isPaused.value = true;

    bgmController?.pause();
    cancelTimers();
  }

  void resume() {
    isPaused.value = false;

    bgmController?.play();
    startTimers();
  }

  @override
  void onClose() {
    super.onClose();

    bgmController?.dispose();
    jumpController?.dispose();
    coinController?.dispose();
    gameOverController?.dispose();
  }
}
