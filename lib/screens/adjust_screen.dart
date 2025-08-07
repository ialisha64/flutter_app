import 'dart:typed_data';

import 'package:colorfilter_generator/addons.dart';
import 'package:colorfilter_generator/colorfilter_generator.dart';
import 'package:flutter/material.dart';
import 'package:lindi/lindi.dart';
import 'package:photo_editor/lindi/image_view_model.dart';
import 'package:screenshot/screenshot.dart';

class AdjustScreen extends StatefulWidget {
  const AdjustScreen({Key? key}) : super(key: key);

  @override
  State<AdjustScreen> createState() => _AdjustScreenState();
}

class _AdjustScreenState extends State<AdjustScreen> {
  double brightness = 0;
  double contrast = 0;
  double saturation = 0;
  double hue = 0;
  double sepia = 0;

  bool showBrightness = true;
  bool showContrast = false;
  bool showSaturation = false;
  bool showHue = false;
  bool showSepia = false;

  late ColorFilterGenerator adj;
  late ImageViewModel imageViewModel;
  ScreenshotController screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    imageViewModel = LindiInjector.get<ImageViewModel>();
    adjust();
  }

  void adjust({double? b, double? c, double? s, double? h, double? se}) {
    adj = ColorFilterGenerator(name: 'Adjust', filters: [
      ColorFilterAddons.brightness(b ?? brightness),
      ColorFilterAddons.contrast(c ?? contrast),
      ColorFilterAddons.saturation(s ?? saturation),
      ColorFilterAddons.hue(h ?? hue),
      ColorFilterAddons.sepia(se ?? sepia),
    ]);
  }

  void showSlider({bool? b, bool? c, bool? s, bool? h, bool? se}) {
    setState(() {
      showBrightness = b ?? false;
      showContrast = c ?? false;
      showSaturation = s ?? false;
      showHue = h ?? false;
      showSepia = se ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink.shade700,
        leading: const CloseButton(color: Colors.white),
        title: const Text('Adjust', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () async {
              Uint8List? bytes = await screenshotController.capture();
              if (bytes != null) {
                imageViewModel.changeImage(bytes);
              }
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.done, color: Colors.white),
          ),
        ],
      ),
      body: Stack(
        children: [
          Center(
            child: LindiBuilder(
              viewModel: imageViewModel,
              builder: (BuildContext context) {
                if (imageViewModel.currentImage != null) {
                  return Screenshot(
                    controller: screenshotController,
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(adj.matrix),
                      child: Image.memory(imageViewModel.currentImage!),
                    ),
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showBrightness)
                        slider(
                          value: brightness,
                          onChanged: (value) {
                            setState(() {
                              brightness = value;
                              adjust(b: brightness);
                            });
                          },
                        ),
                      if (showContrast)
                        slider(
                          value: contrast,
                          onChanged: (value) {
                            setState(() {
                              contrast = value;
                              adjust(c: contrast);
                            });
                          },
                        ),
                      if (showSaturation)
                        slider(
                          value: saturation,
                          onChanged: (value) {
                            setState(() {
                              saturation = value;
                              adjust(s: saturation);
                            });
                          },
                        ),
                      if (showHue)
                        slider(
                          value: hue,
                          onChanged: (value) {
                            setState(() {
                              hue = value;
                              adjust(h: hue);
                            });
                          },
                        ),
                      if (showSepia)
                        slider(
                          value: sepia,
                          onChanged: (value) {
                            setState(() {
                              sepia = value;
                              adjust(se: sepia);
                            });
                          },
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.pink.shade700,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    onPressed: () {
                      setState(() {
                        brightness = 0;
                        contrast = 0;
                        saturation = 0;
                        hue = 0;
                        sepia = 0;
                        showSlider(b: true);
                        adjust();
                      });
                    },
                    child: const Text(
                      'RESET',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        width: double.infinity,
        height: 100,
        color: Colors.pink.shade700,
        child: SafeArea(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _bottomBarItem(
                  Icons.brightness_4_rounded,
                  'Brightness',
                  color: showBrightness ? Colors.blue : null,
                  onPress: () => showSlider(b: true),
                ),
                _bottomBarItem(
                  Icons.contrast,
                  'Contrast',
                  color: showContrast ? Colors.blue : null,
                  onPress: () => showSlider(c: true),
                ),
                _bottomBarItem(
                  Icons.water_drop,
                  'Saturation',
                  color: showSaturation ? Colors.blue : null,
                  onPress: () => showSlider(s: true),
                ),
                _bottomBarItem(
                  Icons.filter_tilt_shift,
                  'Hue',
                  color: showHue ? Colors.blue : null,
                  onPress: () => showSlider(h: true),
                ),
                _bottomBarItem(
                  Icons.motion_photos_on,
                  'Sepia',
                  color: showSepia ? Colors.blue : null,
                  onPress: () => showSlider(se: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBarItem(
      IconData icon,
      String title, {
        Color? color,
        required VoidCallback onPress,
      }) {
    return InkWell(
      onTap: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color ?? Colors.white),
            const SizedBox(height: 3),
            Text(
              title,
              style: TextStyle(color: color ?? Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget slider({
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Slider(
      label: value.toStringAsFixed(2),
      value: value,
      max: 1,
      min: -0.9,
      onChanged: onChanged,
    );
  }
}
