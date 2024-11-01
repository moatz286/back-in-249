import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';

cardImage(
    BuildContext context, double width, double height, List<String> images) {
  var imageWidth = width - 20;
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
                  child: CachedNetworkImage(
                    fit: BoxFit.fitHeight,
                    placeholder: (contextImage, url) => Container(
                      width: imageWidth,
                      height: height,
                      color: Theme.of(context)
                          .primaryColor, // set the color of the container
                    ),
                    imageUrl: images[0],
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
              height: height, // Set to full screen height
              width: width,    // Set to full screen width
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: CachedNetworkImage(
                        placeholder: (context, url) => Container(
                          width: double.infinity,
                          height: double.infinity, // Ensure the placeholder covers the full area
                          color: Theme.of(context).primaryColorLight,
                        ),
                        imageUrl: item,
                        fit: BoxFit.cover, // Fill the area without distortion
                        width: width,      // Ensures width is filled
                        height: height * 0.8,    // Ensures height is filled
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
        height: height * 0.8, // Set height for the carousel itself to full screen height
        autoPlay: false,
        enableInfiniteScroll: false,
        padEnds: false,
        viewportFraction: 1,
      ),
    );
}
