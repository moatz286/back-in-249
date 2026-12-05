// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get retry => 'Retry !';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get feature_coming_soon => 'Feature coming soon!';

  @override
  String get post_reported => 'Post reported';

  @override
  String get albumPermissionDenied => 'Album access permission denied';

  @override
  String get suggested => 'Suggested';

  @override
  String get suggestedUsers => 'Suggested users';

  @override
  String get aboutApp => 'About App';

  @override
  String get done => 'Done';

  @override
  String get userDetailsNotAvailable => 'User details not available';

  @override
  String get userName => 'User Name';

  @override
  String get delete_account => 'Delete account';

  @override
  String get handlerNoAtSymbol => 'Handler cannot contain @ symbols';

  @override
  String get handlerNoSpaces => 'Handler cannot contain spaces';

  @override
  String get skip => 'Skip';

  @override
  String get failedToToggleFollow => 'Failed to toggle follow';

  @override
  String get sendRequest => 'Send request';

  @override
  String get handlerAlreadyTaken => 'This handler is already taken';

  @override
  String get handlerTooShort => 'Handler must be at least 3 characters long';

  @override
  String get user_unblocked => 'User unblocked';

  @override
  String get label_unblock => 'Unblock';

  @override
  String get you_have_blocked_this_user => 'You have blocked this user';

  @override
  String get post_reported_for => 'Post reported for:';

  @override
  String get user_reported_for => 'User reported for:';

  @override
  String get report_user => 'Report user';

  @override
  String get youAreBlocked => 'You\'re blocked';

  @override
  String get user_blocked => 'User blocked';

  @override
  String get label_report => 'Report';

  @override
  String get label_block => 'Block';

  @override
  String get label_are_you_sure => 'Are you sure';

  @override
  String get post_deleted => 'Post deleted';

  @override
  String get report_post => 'Report post';

  @override
  String get spam => 'Spam';

  @override
  String get inappropriate_content => 'Inappropriate Content';

  @override
  String get harassment => 'Harassment';

  @override
  String get violence_racism => 'Violence or racism';

  @override
  String get addPost => 'Add Post';

  @override
  String get postButton => 'Post';

  @override
  String get location => 'Location...';

  @override
  String get caption => 'Caption...';

  @override
  String get noImagesSelected => 'No images selected';

  @override
  String get postAdded => 'Post Added';

  @override
  String get error => 'Error';

  @override
  String errorUploadingImage(Object error) {
    return 'Error uploading image: $error';
  }

  @override
  String get photosPermissionDenied => 'Photos permission denied';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String errorLoading(Object error) {
    return 'Error: $error';
  }

  @override
  String get noBookmarks => 'You have not bookmarked any posts.';

  @override
  String get loading => 'Loading..';

  @override
  String get errorLoadingPost => 'Error loading post';

  @override
  String get postNotFound => 'Post not found';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get followingUsers => 'Following users...';

  @override
  String get followSuggestionsDescription =>
      'Follow users to see their posts in your feed.';

  @override
  String get noFollowRequests => 'No follow requests';

  @override
  String get errorLoadingRequests => 'Error loading requests';

  @override
  String get handlerMinLength => 'Handler must be at least 3 characters';

  @override
  String get handlerMaxLength => 'Handler cannot be more than 15 characters';

  @override
  String get errorUpdatingProfile => 'Error updating profile';

  @override
  String get addReaction => 'Add Reaction';

  @override
  String get notifications => 'Notifications';

  @override
  String get error_fetching_notifications => 'Error fetching notifications';

  @override
  String get no_notifications => 'No notifications';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearAllNotificationsTitle => 'Clear all notifications?';

  @override
  String get clearAllNotificationsMessage =>
      'This removes all your notifications and can\'t be undone.';

  @override
  String get followedYou => 'followed you.';

  @override
  String get reactToYourPost => 'react to your post';

  @override
  String get user => 'User';

  @override
  String get profile => 'Profile';

  @override
  String get requested => 'Requested';

  @override
  String get noCaption => 'No caption';

  @override
  String get noLocation => 'No location';

  @override
  String get sign_up => 'Sign Up';

  @override
  String get sign_in => 'Sign In';

  @override
  String get label_name => 'Name';

  @override
  String get label_email => 'Email';

  @override
  String get label_password => 'Password';

  @override
  String get label_confirm_password => 'Confirm Password';

  @override
  String get error_no_internet => 'No Internet Connection';

  @override
  String get error_invalid_email => 'The email address is invalid';

  @override
  String get error_user_not_found =>
      'User not found. Please check your credentials';

  @override
  String get error_wrong_password => 'Wrong password. Please try again';

  @override
  String get error_general => 'An error occurred. Please try again';

  @override
  String get button_create_account => 'Create an account';

  @override
  String get button_already_have_account => 'Already have an account? Sign In';

  @override
  String get button_sign_in_with_google => 'Sign In with Google';

  @override
  String get error_fix_form =>
      'Please fix the errors in red before submitting.';

  @override
  String get register => 'Register';

  @override
  String get login => 'Login';

  @override
  String get confirm_password_prompt => 'Please confirm your password';

  @override
  String get confirm_password_mismatch => 'Passwords do not match';

  @override
  String get error_enter_name => 'Please enter your name';

  @override
  String get error_enter_email => 'Please enter your email';

  @override
  String get error_enter_password => 'Please enter your password';

  @override
  String get error_password_length => 'Password must be at least 6 characters';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get logout => 'Logout';

  @override
  String get noPostsYet => 'No posts yet!';

  @override
  String get followRequestsTitle => 'Follow requests';

  @override
  String followRequests(Object number) {
    return 'You have $number follow requests';
  }

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get post => 'Post';

  @override
  String get searchForUsers => 'Search for users';

  @override
  String get feed => 'Feed';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String appVersion(Object string) {
    return 'App Version: $string';
  }

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get settings => 'Settings';

  @override
  String get addedToBookmarks => 'Added to bookmarks';

  @override
  String get removedFromBookmarks => 'Removed from bookmarks';

  @override
  String get tryFollowing => 'Try following people or add a post';

  @override
  String label_Reactions(Object ReactionsCount) {
    return '$ReactionsCount Reactions';
  }

  @override
  String get label_show_more => 'show more';

  @override
  String get label_show_less => 'show less';

  @override
  String get label_no_bio => 'No bio available';

  @override
  String get label_added_to_bookmarks => 'Added to bookmarks';

  @override
  String get label_removed_from_bookmarks => 'Removed from bookmarks';

  @override
  String get label_delete_post => 'Delete Post?';

  @override
  String get label_share_post => 'Share Post';

  @override
  String get label_delete => 'Delete';

  @override
  String get label_edit => 'Edit';

  @override
  String get label_save => 'Save';

  @override
  String get label_cancel => 'Cancel';

  @override
  String get profileUpdated => 'Profile updated successfully!';

  @override
  String get profileNotUpdated => 'Profile not updated successfully!';

  @override
  String get privateAccount => 'Private Account';

  @override
  String get accountSettings => 'Account Settings';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get name => 'Name';

  @override
  String get bio => 'Bio';

  @override
  String get handler => 'Handler';

  @override
  String get updateProfile => 'Update Profile';

  @override
  String get follow => 'Follow';

  @override
  String get unfollow => 'Unfollow';

  @override
  String get following => 'Following';

  @override
  String get followers => 'Followers';

  @override
  String get posts => 'posts';
}
