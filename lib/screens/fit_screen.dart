import 'dart:io';
import 'dart:typed_data';

import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lindi/lindi.dart';
import 'package:photo_editor/helper/app_color_picker.dart';
import 'package:photo_editor/helper/app_image_picker.dart';
import 'package:photo_editor/helper/pixel_color_image.dart';
import 'package:photo_editor/helper/textures.dart';
import 'package:photo_editor/lindi/image_view_model.dart';
import 'package:screenshot/screenshot.dart';
import '../model/texture.dart' as t;

class FitScreen extends StatefulWidget {
  const FitScreen({Key? key}) : super(key: key);

  @override
  State<FitScreen> createState() => _FitScreenState();
}

class _FitScreenState extends State<FitScreen> {
  late ImageViewModel imageViewModel;
  ScreenshotController screenshotController = ScreenshotController();

  late t.Texture currentTexture;
  late List<t.Texture> textures;

  Uint8List? currentImage;
  Uint8List? backgroundImage;
  Color backgroundColor = Colors.white;

  int x = 1;
  int y = 1;

  double blur = 0;

  bool showRatio = true;
  bool showBlur = false;
  bool showColor = false;
  bool showRTexture = false;

  bool showColorBackground = true;
  bool showImageBackground = false;
  bool showTextureBackground = false;

  @override
  void initState() {
    textures = Textures().list();
    currentTexture = textures[0];
    imageViewModel = LindiInjector.get<ImageViewModel>();
    super.initState();
  }

  showActiveWidget({r, b, c, t}) {
    showRatio = r != null;
    showBlur = b != null;
    showColor = c != null;
    showRTexture = t != null;
    setState(() {});
  }

  showBackgroundWidget({c, i, t}) {
    showColorBackground = c != null;
    showImageBackground = i != null;
    showTextureBackground = t != null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('Fit'),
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
              backgroundImage ??= imageViewModel.currentImage!;
              return AspectRatio(
                aspectRatio: x / y,
                child: Screenshot(
                  controller: screenshotController,
                  child: Stack(
                    children: [
                      if (showColorBackground)
                        Container(color: backgroundColor),
                      if (showImageBackground)
                        Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              fit: BoxFit.cover,
                              image: MemoryImage(backgroundImage!),
                            ),
                          ),
                        ).blurred(colorOpacity: 0, blur: blur),
                      if (showTextureBackground)
                        Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              fit: BoxFit.cover,
                              image: AssetImage(currentTexture.path!),
                            ),
                          ),
                        ),
                      Center(child: Image.memory(imageViewModel.currentImage!)),
                    ],
                  ),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.pink.shade700,
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 60,
                child: Stack(
                  children: [
                    if (showRatio) ratioWidget(),
                    if (showBlur) blurWidget(),
                    if (showColor) colorWidget(),
                    if (showRTexture) textureWidget(),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: _bottomBatItem(Icons.aspect_ratio, 'Ratio',
                        color: showRatio ? Colors.blue : null,
                        onPress: () => showActiveWidget(r: true)),
                  ),
                  Expanded(
                    child: _bottomBatItem(Icons.blur_linear, 'Blur',
                        color: showBlur ? Colors.blue : null,
                        onPress: () {
                          showBackgroundWidget(i: true);
                          showActiveWidget(b: true);
                        }),
                  ),
                  Expanded(
                    child: _bottomBatItem(Icons.color_lens_outlined, 'Color',
                        color: showColor ? Colors.blue : null,
                        onPress: () {
                          showBackgroundWidget(c: true);
                          showActiveWidget(c: true);
                        }),
                  ),
                  Expanded(
                    child: _bottomBatItem(Icons.texture, 'Texture',
                        color: showRTexture ? Colors.blue : null,
                        onPress: () {
                          showBackgroundWidget(t: true);
                          showActiveWidget(t: true);
                        }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBatItem(IconData icon, String title,
      {Color? color, required onPress}) {
    return InkWell(
      onTap: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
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

  Widget ratioWidget() {
    return Container(
      color: Colors.black,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var ratio in [
              [1, 1],
              [2, 1],
              [1, 2],
              [4, 3],
              [3, 4],
              [16, 9],
              [9, 16]
            ])
              TextButton(
                onPressed: () {
                  setState(() {
                    x = ratio[0];
                    y = ratio[1];
                  });
                },
                child: Text('${ratio[0]}:${ratio[1]}'),
              ),
          ],
        ),
      ),
    );
  }

  Widget blurWidget() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Row(
          children: [
            IconButton(
              onPressed: () {
                AppImagePicker(source: ImageSource.gallery).pick(
                  onPick: (File? image) async {
                    backgroundImage = await image!.readAsBytes();
                    setState(() {});
                  },
                );
              },
              icon: const Icon(Icons.photo_library_outlined, color: Colors.blue),
            ),
            Expanded(
              child: Slider(
                label: blur.toStringAsFixed(2),
                value: blur,
                max: 150,
                min: 0,
                onChanged: (value) {
                  setState(() {
                    blur = value;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget colorWidget() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: () {
                AppColorPicker().show(
                  context,
                  backgroundColor: backgroundColor,
                  onPick: (color) {
                    setState(() {
                      backgroundColor = color;
                    });
                  },
                );
              },
              icon: const Icon(Icons.color_lens_outlined, color: Colors.blue),
            ),
            IconButton(
              onPressed: () {
                PixelColorImage().show(
                  context,
                  backgroundColor: backgroundColor,
                  image: currentImage,
                  onPick: (color) {
                    setState(() {
                      backgroundColor = color;
                    });
                  },
                );
              },
              icon: const Icon(Icons.colorize, color: Colors.blue),
            ),
          ],
        ),
      ),
    );
  }

  Widget textureWidget() {
    return Container(
      color: Colors.black,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: textures.length,
        itemBuilder: (BuildContext context, int index) {
          t.Texture texture = textures[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          currentTexture = texture;
                        });
                      },
                      child: Image.asset(texture.path!),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
