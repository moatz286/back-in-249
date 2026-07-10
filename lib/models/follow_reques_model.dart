// Create a model class
class FollowRequest {
  final String followerId;
  final String status;
  
  FollowRequest({required this.followerId, required this.status});
  
  factory FollowRequest.fromMap(Map<String, dynamic> map) {
    return FollowRequest(
      followerId: map['followerId'] ?? '',
      status: map['status'] ?? 'pending',
    );
  }
}
