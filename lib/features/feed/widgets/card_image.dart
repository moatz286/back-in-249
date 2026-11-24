import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:zoom_pinch_overlay/zoom_pinch_overlay.dart';
import 'package:back_in_249/core/widgets/post_image_fallback.dart';

/// Fixed height for a post's image area, matched against
/// `ShimmerPostCard`'s 280px placeholder (slightly taller) so the real post
/// doesn't visibly jump in size once it replaces the shimmer.
const double kPostImageHeight = 300;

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
                  // Was `CachedNetworkImage(imageUrl: images[0]).height`,
                  // which reads the `height` *constructor parameter* of a
                  // freshly-built widget that was never passed one -- always
                  // null, so this box sized itself to each photo's own
                  // aspect ratio via BoxFit.fitHeight below. That made every
                  // post card a different height and didn't match
                  // ShimmerPostCard's fixed placeholder, causing a visible
                  // layout jump once the real image loaded in.
                  height: kPostImageHeight,
                  child: Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      ZoomOverlay(
                        twoTouchOnly: true,
                        child: CachedNetworkImage(
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) =>
                              PostImageFallback(
                            width: imageWidth,
                            height: kPostImageHeight,
                            isError: true,
                          ),
                          placeholder: (contextImage, url) =>
                              PostImageFallback(
                            width: imageWidth,
                            height: kPostImageHeight,
                          ),
                          imageUrl: images[0],
                          width: width,
                          height: kPostImageHeight,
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
              height: kPostImageHeight,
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
                            placeholder: (context, url) => PostImageFallback(
                              width: imageWidth,
                              height: kPostImageHeight,
                            ),
                            errorWidget: (context, url, error) =>
                                PostImageFallback(
                              width: imageWidth,
                              height: kPostImageHeight,
                              isError: true,
                            ),
                            imageUrl: item,
                            fit: BoxFit.cover, // Fill the area without distortion
                            width: width,      // Ensures width is filled
                            height: kPostImageHeight,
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
        height: kPostImageHeight,
        autoPlay: false,
        enableInfiniteScroll: false,
        padEnds: false,
        viewportFraction: 1,
      ),
    );
}
