import 'package:flutter/material.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:lindi/lindi.dart';
import 'package:photo_editor/lindi/image_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ImageViewModel imageViewModel;

  @override
  void initState() {
    imageViewModel = LindiInjector.get<ImageViewModel>();
    super.initState();
  }

  _savePhoto() async {
    final result = await ImageGallerySaver.saveImage(
      imageViewModel.currentImage!,
      quality: 100,
      name: "${DateTime.now().millisecondsSinceEpoch}",
    );

    if (!mounted) return;
    if (result['isSuccess']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image saved to Gallery')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink.shade700,
        title: const Text("Photo Editor", style: TextStyle(color: Colors.white)),
        leading: const CloseButton(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white),
                backgroundColor: Colors.white,
              ),
              onPressed: _savePhoto,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          Center(
            child: LindiBuilder(
              viewModel: imageViewModel,
              builder: (BuildContext context) {
                if (imageViewModel.currentImage != null) {
                  return Image.memory(imageViewModel.currentImage!);
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.black,
              ),
              child: LindiBuilder(
                viewModel: imageViewModel,
                builder: (context) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          imageViewModel.undo();
                        },
                        icon: Icon(
                          Icons.undo,
                          color: imageViewModel.canUndo
                              ? Colors.white
                              : Colors.pink.shade100,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          imageViewModel.redo();
                        },
                        icon: Icon(
                          Icons.redo,
                          color: imageViewModel.canRedo
                              ? Colors.white
                              : Colors.pink.shade100,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          )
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
                _bottomBatItem(Icons.crop_rotate, 'Crop', onPress: () {
                  Navigator.of(context).pushNamed('/crop');
                }),
                _bottomBatItem(Icons.filter_vintage_outlined, 'Filters', onPress: () {
                  Navigator.of(context).pushNamed('/filter');
                }),
                _bottomBatItem(Icons.tune, 'Adjust', onPress: () {
                  Navigator.of(context).pushNamed('/adjust');
                }),
                _bottomBatItem(Icons.fit_screen_sharp, 'Fit', onPress: () {
                  Navigator.of(context).pushNamed('/fit');
                }),
                _bottomBatItem(Icons.border_color_outlined, 'Tint', onPress: () {
                  Navigator.of(context).pushNamed('/tint');
                }),
                _bottomBatItem(Icons.blur_circular, 'Blur', onPress: () {
                  Navigator.of(context).pushNamed('/blur');
                }),
                _bottomBatItem(Icons.emoji_emotions_outlined, 'Sticker', onPress: () {
                  Navigator.of(context).pushNamed('/sticker');
                }),
                _bottomBatItem(Icons.text_fields, 'Text', onPress: () {
                  Navigator.of(context).pushNamed('/text');
                }),
                _bottomBatItem(Icons.draw, 'Draw', onPress: () {
                  Navigator.of(context).pushNamed('/draw');
                }),
                _bottomBatItem(Icons.star_border, 'Mask', onPress: () {
                  Navigator.of(context).pushNamed('/mask');
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBatItem(IconData icon, String title, {required onPress}) {
    return InkWell(
      onTap: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 3),
            Text(title, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
