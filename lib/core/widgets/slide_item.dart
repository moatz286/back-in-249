import 'package:flutter/material.dart';

class SlideItem extends StatelessWidget {
  final String title;
  final String description;
  final String image;

  const SlideItem({
    super.key,
    required this.title,
    required this.description,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        // color: Theme.of(context).,
        image: DecorationImage(
          image: AssetImage(image), // Make sure the image exists in your assets
          fit: BoxFit.fitHeight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.headlineLarge
          ),
          const SizedBox(height: 20.0),
          Text(
            description,
            textAlign: TextAlign.center,
            
            style: Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.black87,backgroundColor: Colors.teal.shade50).copyWith(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
