class Post {
  String imageUrl;
  String caption;
  String location;
  String userId;
  num like = 0;

  Post({
    required this.imageUrl,
    required this.caption,
    required this.location,
    required this.userId,
    required this.like
  });
}
