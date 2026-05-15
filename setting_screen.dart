import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_skiing_mac_v2/setting_controller.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final controller = Get.put(SettingController(), permanent: true);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: .all(20),
          child: Obx(() {
            final color = controller.currentTint.value == 0
                ? null
                : HSVColor.fromAHSV(
                    1.0,
                    controller.currentTint.value,
                    1.0,
                    1.0,
                  ).toColor();
            return Center(
              child: Column(
                mainAxisAlignment: .center,
                children: [
                  Image.asset(
                    "assets/skiing_person.png",
                    width: 200,
                    color: color,
                    colorBlendMode: BlendMode.modulate,
                  ),
                  const SizedBox(height: 20),
                  Slider(
                    min: 0.0,
                    max: 360.0,
                    value: controller.currentTint.value,
                    onChanged: (value) {
                      controller.currentTint.value = value;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    width: 250,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(),
                      ),
                      child: Text("Done"),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
