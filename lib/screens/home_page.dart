import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
import 'package:image_picker/image_picker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  File? pickedImage;
  Uint8List? result;

  void removeBG() async {
    SelfieSegmenter segmenter = SelfieSegmenter(mode: SegmenterMode.single);
    InputImage inputImage = InputImage.fromFilePath(pickedImage!.path);
    SegmentationMask? mask = await segmenter.processImage(inputImage);
    img.Image?  originalImage = img.decodeImage(await pickedImage! .readAsBytes());

    if (mask != null) {
      final confidence = mask.confidences;
      for (int y = 0; y < mask.height; y++) {
        for (int x = 0; x < mask.width; x++) {
          int index = y * mask.width + x;
          double value = confidence[index];
          if(value < 0.5) {
            originalImage!.setPixelRgb(x, y, 255, 255, 0);
          }
        }
      }
      final png = img.encodePng(originalImage!);
      setState(() {
        result = png;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home Screen'),
        centerTitle: true,
        actions: [
          IconButton(
              onPressed: () async {
                final result = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (result != null) {
                  setState(() {
                    pickedImage = File(result.path);
                  });
                }
              },
              icon: Icon(Icons.add))
        ],
      ),
      body: Center(
        child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                if (pickedImage != null) 
                  Image.file(pickedImage!, height: 300),
                const SizedBox(height: 15),
                if (result != null)
                  Image.memory(result!, height: 300,),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: (){
                      removeBG();
                  }, child: Text('Remove Background'))
              ],
            ),
        ),
      ),
    );
  }
}
