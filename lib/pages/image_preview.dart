import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ImagePreview extends StatelessWidget {
  final List<String> imageSrc;
  final String postLocation;
  final String postCaption;
  const ImagePreview({super.key, required this.imageSrc, required this.postLocation, required this.postCaption});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(title: const Text("Post"),
      centerTitle: true,),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            children: [
              const Text('data'),
              SizedBox(
                  width: double.infinity,
                  height: height / 1.40,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Center(
                      child: imageSrc.length == 1 ? Column(
                        children: [
                          Expanded(
                            child: Image(
                              image: CachedNetworkImageProvider(imageSrc[0]),
                            ),
                          ),
                          
                        ],
                      ) : ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: imageSrc.map((image) {
                                    return  Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Image(image: 
                                        CachedNetworkImageProvider(image),
                                        width: 400,
                                        height: 350,
                                        fit: BoxFit.cover,
                                      ),
                                    );
                                  }).toList(),
                                ),
                    ),
                  )),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("Caption"),
                                    Text(postCaption),
                                  ],
                                ),
                                const SizedBox(height: 20,),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Location"),
                                Text(postLocation),
                              ],
                            ),
                              ],
                            ),
                          ),
            ],
          ),
        ),
      ),
    );
  }
}
