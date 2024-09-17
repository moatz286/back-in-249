import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

 cardImage(
    BuildContext context, double width, double height, List<String> images) {
  var imageWidth = width - 20;
  return images.length == 1
      ? Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                height: CachedNetworkImage(imageUrl: images[0],).height,
                child: CachedNetworkImage(
                  fit: BoxFit.fill,
                  placeholder: (context, url) => Container(
                    width: imageWidth,
                    height: height,
                    color: Theme.of(context).primaryColor, // set the color of the container
                  ),
                  imageUrl: images[0],
                ),
              ),
        ),
      )
      :
      // : GridView.builder(
      //     controller: _scrollController,
      //     scrollDirection: Axis.horizontal,
      //     itemCount: widget.feedPost.image.length,
      //     gridDelegate:
      //         const SliverGridDelegateWithFixedCrossAxisCount(
      //       crossAxisCount: 1,
      //       childAspectRatio: 1.15,
      //       mainAxisSpacing: 1,
      //     ),
      //     itemBuilder: (BuildContext context, int index) {
      //       return
      CarouselSlider(
          items: images
              .map((item) => ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: SizedBox(
                      height: CachedNetworkImage(imageUrl: item,).height,
                      child: CachedNetworkImage(
                        placeholder: (context, url) => Container(
                          width: imageWidth,
                          // height: 450,
                          color:
                              Colors.grey, // set the color of the container
                        ),
                        imageUrl: item,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ))
              .toList(),
          options: CarouselOptions(
            height: MediaQuery.sizeOf(context).height,
            autoPlay: false,
            enableInfiniteScroll: false,
            enlargeCenterPage: true,
            padEnds: false,
            // disableCenter: false,
            viewportFraction: 1,
            // enlargeStrategy: CenterPageEnlargeStrategy.scale
            // aspectRatio: 2.5,
          ),
        );
}
