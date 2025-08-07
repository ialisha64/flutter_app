import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lindi/lindi.dart';
import 'package:photo_editor/helper/shapes.dart';
import 'package:photo_editor/lindi/image_view_model.dart';
import 'package:photo_editor/widgets/gesture_detector_widget.dart';
import 'package:screenshot/screenshot.dart';
import 'package:widget_mask/widget_mask.dart';

class MaskScreen extends StatefulWidget {
  const MaskScreen({Key? key}) : super(key: key);

  @override
  State<MaskScreen> createState() => _MaskScreenState();
}

class _MaskScreenState extends State<MaskScreen> {
  late ImageViewModel imageViewModel;
  Uint8List? currentImage;
  ScreenshotController screenshotController = ScreenshotController();

  BlendMode blendMode = BlendMode.dstIn;
  IconData iconData = Shapes().list()[0];
  double opacity = 1;

  @override
  void initState() {
    imageViewModel = LindiInjector.get<ImageViewModel>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(color: Colors.white),
        backgroundColor: Colors.pink.shade700,
        title: const Text('Mask', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () async {
              Uint8List? bytes = await screenshotController.capture();
              imageViewModel.changeImage(bytes!);
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.done, color: Colors.white),
          )
        ],
      ),
      body: Center(
        child: LindiBuilder(
          viewModel: imageViewModel,
          builder: (BuildContext context) {
            if (imageViewModel.currentImage != null) {
              currentImage = imageViewModel.currentImage;
              return Screenshot(
                controller: screenshotController,
                child: WidgetMask(
                  childSaveLayer: true,
                  blendMode: blendMode,
                  mask: Center(
                    child: Stack(
                      children: [
                        Container(color: Colors.white.withOpacity(0.4)),
                        GestureDetectorWidget(
                          child: Icon(
                            iconData,
                            color: Colors.white.withOpacity(opacity),
                            size: 250,
                          ),
                        )
                      ],
                    ),
                  ),
                  child: Image.memory(imageViewModel.currentImage!),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
      bottomNavigationBar: Container(
        width: double.infinity,
        height: 150, // Increased to fix overflow
        color: Colors.pink.shade700,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    _blendModeButton('Dstin', () {
                      setState(() {
                        opacity = 1;
                        blendMode = BlendMode.dstIn;
                      });
                    }),
                    _blendModeButton('Overlay', () {
                      setState(() {
                        blendMode = BlendMode.overlay;
                      });
                    }),
                    _blendModeButton('Screen', () {
                      setState(() {
                        opacity = 0.7;
                        blendMode = BlendMode.screen;
                      });
                    }),
                    _blendModeButton('Saturation', () {
                      setState(() {
                        blendMode = BlendMode.saturation;
                      });
                    }),
                    _blendModeButton('Difference', () {
                      setState(() {
                        blendMode = BlendMode.difference;
                      });
                    }),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      for (int i = 0; i < Shapes().list().length; i++)
                        _bottomBarItem(Shapes().list()[i], onPress: () {
                          setState(() {
                            iconData = Shapes().list()[i];
                          });
                        }),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _blendModeButton(String title, VoidCallback onPress) {
    return TextButton(
      onPressed: onPress,
      child: Text(title, style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _bottomBarItem(IconData icon, {required VoidCallback onPress}) {
    return InkWell(
      onTap: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
