import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:lindi/lindi.dart';
import 'package:lindi_sticker_widget/lindi_controller.dart';
import 'package:lindi_sticker_widget/lindi_sticker_icon.dart';
import 'package:lindi_sticker_widget/lindi_sticker_widget.dart';
import 'package:photo_editor/helper/fonts.dart';
import 'package:photo_editor/lindi/image_view_model.dart';
import 'package:text_editor/text_editor.dart';

class TextScreen extends StatefulWidget {
  const TextScreen({Key? key}) : super(key: key);

  @override
  State<TextScreen> createState() => _TextScreenState();
}

class _TextScreenState extends State<TextScreen> {
  late ImageViewModel imageViewModel;
  late LindiController controller;

  bool showEditor = true;

  @override
  void initState() {
    imageViewModel = LindiInjector.get<ImageViewModel>();
    controller = LindiController(icons: [
      LindiStickerIcon(
        icon: Icons.done,
        iconColor: Colors.white,
        alignment: Alignment.topRight,
        onTap: () {
          controller.selectedWidget?.done();
        },
      ),
      LindiStickerIcon(
        icon: Icons.lock_open,
        lockedIcon: Icons.lock,
        iconColor: Colors.white,
        alignment: Alignment.topCenter,
        type: IconType.lock,
        onTap: () {
          controller.selectedWidget?.lock();
        },
      ),
      LindiStickerIcon(
        icon: Icons.close,
        iconColor: Colors.white,
        alignment: Alignment.topLeft,
        onTap: () {
          controller.selectedWidget?.delete();
        },
      ),
      LindiStickerIcon(
        icon: Icons.layers,
        iconColor: Colors.white,
        alignment: Alignment.bottomCenter,
        onTap: () {
          controller.selectedWidget?.stack();
        },
      ),
      LindiStickerIcon(
        icon: Icons.flip,
        iconColor: Colors.white,
        alignment: Alignment.bottomLeft,
        onTap: () {
          controller.selectedWidget?.flip();
        },
      ),
      LindiStickerIcon(
        icon: Icons.crop_free,
        iconColor: Colors.white,
        alignment: Alignment.bottomRight,
        type: IconType.resize,
      ),
    ]);

    controller.onPositionChange((index) {
      debugPrint("widgets size: ${controller.widgets.length}, current index: $index");
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            leading: const CloseButton(color: Colors.white),
            title: const Text('Text', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.pink.shade700,
            actions: [
              IconButton(
                onPressed: () async {
                  Uint8List? image = await controller.saveAsUint8List();
                  imageViewModel.changeImage(image!);
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.done, color: Colors.white),
              ),
            ],
          ),
          body: Center(
            child: LindiBuilder(
              viewModel: imageViewModel,
              builder: (BuildContext context) {
                if (imageViewModel.currentImage != null) {
                  return LindiStickerWidget(
                    controller: controller,
                    child: Image.memory(imageViewModel.currentImage!),
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
          bottomNavigationBar: Container(
            width: double.infinity,
            height: 100,
            color: Colors.pink.shade700,
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        showEditor = true;
                      });
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.white),
                        SizedBox(width: 6),
                        Text("Add Text", style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (showEditor)
          Scaffold(
            backgroundColor: Colors.black.withOpacity(0.85),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: TextEditor(
                  fonts: Fonts().list(),
                  textStyle: const TextStyle(color: Colors.white),
                  minFontSize: 10,
                  maxFontSize: 70,
                  onEditCompleted: (style, align, text) {
                    setState(() {
                      showEditor = false;
                      if (text.isNotEmpty) {
                        controller.add(
                          Text(text, textAlign: align, style: style),
                        );
                      }
                    });
                  },
                ),
              ),
            ),
          )
      ],
    );
  }
}
