import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:zoom_pinch_overlay/zoom_pinch_overlay.dart';

Widget cardImage(
    BuildContext context, double width, double height, List<String> images, String location) {
  final imageWidth = width - 20;
  final theme = Theme.of(context);
  // final isDarkMode = ref.rethemeProvider
  return images.length == 1
      ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              children: [
                SizedBox(
                  height: CachedNetworkImage(
                    imageUrl: images[0],
                  ).height,
                  child: Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      ZoomOverlay(
                        twoTouchOnly: true,
                        child: CachedNetworkImage(
                          fit: BoxFit.fitHeight,
                          errorWidget: (context, url, error) => Container(
                            width: imageWidth,
                            height: height * 0.7,
                            color: Theme.of(context)
                                .primaryColor.withValues(alpha:0.5), // set the color of the container
                                child: Icon(Icons.camera_alt_outlined,size: 30,),
                          ),
                          placeholder: (contextImage, url) => Container(
                            width: imageWidth,
                            height: height * 0.7,
                            color: Theme.of(context)
                                .primaryColor.withValues(alpha:0.5), // set the color of the container
                          ),
                          imageUrl: images[0],
                          width: width,
                        ),
                      ),
                      location.isEmpty ? const SizedBox() : Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(4.0),
                                color: Colors.black12,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                     Icon(Icons.location_on_outlined, color: Colors.white.withValues(alpha:0.7),),
                                    Text(location,style: TextStyle(color: Colors.white.withValues(alpha:0.8), fontWeight: FontWeight.w600),),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
      :  CarouselSlider(
      items: images
          .map(
            (item) => SizedBox(
              height: height * 0.8, // Set to full screen height
              width: width,    // Set to full screen width
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          CachedNetworkImage(
                            placeholder: (context, url) => Container(
                              width: height * 0.9,
                              height: width, // Ensure the placeholder covers the full area
                              color:  theme.primaryColorLight,
                            ),
                            errorWidget: (context, url, error) => Container(
                          width: imageWidth,
                          height: height * 0.9,
                          color: theme
                              .primaryColor, // set the color of the container
                        ),
                            imageUrl: item,
                            fit: BoxFit.cover, // Fill the area without distortion
                            width: width,      // Ensures width is filled
                            height: height * 0.77,    // Ensures height is filled
                          ),
                          location.isEmpty ? const SizedBox() : Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(4.0),
                                color: Colors.white12,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                     Icon(Icons.location_on_outlined, color: theme.appBarTheme.backgroundColor,),
                                    Text(location,style: TextStyle(color: theme.cardColor, fontWeight: FontWeight.w600),),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black38,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          "${images.indexOf(item) + 1}/${images.length}",
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
          .toList(),
      options: CarouselOptions(
        height: height * 0.9, // Set height for the carousel itself to full screen height
        autoPlay: false,
        enableInfiniteScroll: false,
        padEnds: false,
        viewportFraction: 1,
      ),
    );
}
