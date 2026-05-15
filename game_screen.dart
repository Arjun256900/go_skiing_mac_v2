import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';
import 'package:go_skiing_mac_v2/game_controller.dart';
import 'package:go_skiing_mac_v2/home_screen.dart';
import 'package:go_skiing_mac_v2/setting_controller.dart';

class GameScreen extends StatefulWidget {
  final String name;
  const GameScreen({super.key, required this.name});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final controller = Get.put(GameController());
  final settingController = Get.put(SettingController(), permanent: true);

  bool _isInitialized = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    final tintColor = settingController.currentTint.value == 0
        ? null
        : HSVColor.fromAHSV(
            1.0,
            settingController.currentTint.value,
            1.0,
            1.0,
          ).toColor();

    if (!_isInitialized) {
      controller.initialize(widget.name, width, height);
      controller.startGame();
      setState(() {
        _isInitialized = true;
      });
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () {
          controller.jump();
        },
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity! > 0) {
            controller.gameSpeed = controller.maxGameSpeed;
            Future.delayed(const Duration(milliseconds: 800), () {
              controller.gameSpeed = 5.0;
            });
          }
        },
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! > 0) {
            controller.pause();
            Get.defaultDialog(
              barrierDismissible: false,
              title: "The game is in progress. Are you sure to quit?",
              content: SizedBox.shrink(),
              cancel: ElevatedButton(
                onPressed: () {
                  Get.back();
                  controller.resume();
                },
                child: Text("No"),
              ),
              confirm: ElevatedButton(
                onPressed: () {
                  Get.offAll(HomeScreen());
                },
                child: Text("Yes"),
              ),
            );
          }
        },
        onLongPressStart: (details) {
          controller.isInvincible.value = true;
        },
        onLongPressEnd: (details) {
          controller.isInvincible.value = false;
        },

        child: Obx(() {
          controller.tick.value;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset("assets/bg.jpg", fit: BoxFit.cover),

              // trees
              Positioned(
                bottom: controller.groundLevel,
                left: controller.treeOffset - width * 0.15,
                child: Image.asset("assets/trees.png", width: width * 1.15),
              ),
              Positioned(
                bottom: controller.groundLevel,
                left: controller.treeOffset + width - width * 0.15,
                child: Image.asset("assets/trees.png", width: width * 1.15),
              ),

              // slope
              Positioned(
                bottom: -20,
                left: -20,
                child: Transform.rotate(
                  angle: controller.currentSlope,
                  child: Container(
                    color: Colors.white,
                    height: 150,
                    width: width * 1.5,
                  ),
                ),
              ),

              if (controller.isInvincible.value)
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    "Invincibility mode",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),

              // items
              ...controller.items.map((item) {
                return Positioned(
                  left: item.x,
                  bottom: item.y,
                  child: Image.asset(
                    item.getImage(item.itemType),
                    width: 40,
                    height: 40,
                  ),
                );
              }),

              // player
              Positioned(
                bottom: controller.playerY,
                left: controller.playerX,
                child: Image.asset(
                  "assets/skiing_person.png",
                  height: 80,
                  width: 80,
                  color: controller.isInvincible.value
                      ? Colors.black
                      : tintColor,
                  colorBlendMode: BlendMode.modulate,
                ),
              ),
              // UI
              Positioned(
                left: 20,
                top: 60,
                child: IconButton(
                  onPressed: () {
                    controller.isPaused.value
                        ? controller.resume()
                        : controller.pause();
                  },
                  icon: Icon(
                    controller.isPaused.value ? Icons.play_arrow : Icons.pause,
                    size: 35,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                top: 60,
                right: 20,
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      "Player name: ${widget.name}",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Coins: ${controller.coins.value.toString()}",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Time: ${controller.time.value.toString()}s",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
