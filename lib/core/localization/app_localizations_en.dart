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
  String get postUnavailable => 'This post is no longer available';

  @override
  String get unknownUser => 'Unknown user';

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

  @override
  String get filter => 'Filter';

  @override
  String get filterByLocation => 'Location';

  @override
  String get filterByDate => 'Date range';

  @override
  String get clearFilters => 'Clear';

  @override
  String get applyFilters => 'Apply';

  @override
  String get noPostsMatchFilter => 'No memories match your filter';

  @override
  String get memoryMap => 'Memory map';

  @override
  String get pickOnMap => 'Pin on map';

  @override
  String get pinnedOnMap => 'Pinned on map';

  @override
  String get confirmLocation => 'Use this location';

  @override
  String get tapMapToPin => 'Or tap the map to drop a pin';

  @override
  String get noPinnedMemories =>
      'No pinned memories yet. Drop a pin when you post.';

  @override
  String get searchUsersTab => 'Users';

  @override
  String get searchPostsTab => 'Posts';

  @override
  String get searchForPosts => 'Search memories by place or caption';

  @override
  String get aboutTitle => 'About Back in 249';

  @override
  String get versionLabel => 'Version';

  @override
  String get aboutDescriptionTitle => 'Our story';

  @override
  String get aboutDescription =>
      'Back in 249 is where Sudan\'s memories live. Share your photos, see moments from every corner of the country, and reconnect with the people and places you miss.';

  @override
  String get aboutFeaturesTitle => 'What you get';

  @override
  String get aboutFeatures =>
      '• Share your photos and memories\n• Stay close to family and friends\n• Discover memories from all over Sudan\n• Search and filter by place and date, and see memories on a map\n• Notifications so you never miss a thing';

  @override
  String get aboutCreditsTitle => 'Made with love';

  @override
  String get aboutCredits => 'Made with love for Sudan.\nIn memory · لن ننسى';

  @override
  String get aboutSupport => 'Support';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutEmailCopied => 'Email copied!';

  @override
  String get aboutFeedbackTitle => 'Your feedback';

  @override
  String get aboutRatedThanks => 'Thank you for rating us!';

  @override
  String get aboutRatePlay => 'Rate us on Play Store';

  @override
  String get aboutThanks =>
      'Thank you for using Back in 249! We appreciate your support.';

  @override
  String get welcomeTitle1 => 'Take me back to Sudan';

  @override
  String get welcomeDesc1 => 'Bring back our beautiful memories of Sudan.';

  @override
  String get welcomeTitle2 => 'Stay close to your people';

  @override
  String get welcomeDesc2 =>
      'Follow family and friends and share your lovely moments with them.';

  @override
  String get welcomeTitle3 => 'Let\'s get started';

  @override
  String get welcomeDesc3 => 'Sign up and take a trip down memory lane.';

  @override
  String get searchTrending => 'Trending';

  @override
  String get searchRecent => 'Recent';

  @override
  String get noUsersFound => 'No users found';

  @override
  String get authError => 'Authentication error';

  @override
  String get cannotSharePost => 'Cannot share this post';

  @override
  String get errorSharing => 'Error while sharing';

  @override
  String get signedInSuccess => 'Signed in successfully!';

  @override
  String get signInFailed => 'Sign-in failed';

  @override
  String get chooseImages => 'Choose images';

  @override
  String get userNotAuthenticated => 'Please sign in first';

  @override
  String get userNotRegistered => 'This account is not registered yet';

  @override
  String get noImagesUploaded => 'No images were uploaded';

  @override
  String get failedToPickImages => 'Could not pick images';

  @override
  String get enableNotifications => 'Enable notifications';

  @override
  String get shareCheckOutPost => 'Check out this memory on Back in 249!';

  @override
  String get shareByLabel => 'By';

  @override
  String get shareGetApp => 'Get the app';

  @override
  String shareProfileText(String name) {
    return 'Check out $name\'s profile on Back in 249!';
  }

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String get updateAvailableBody =>
      'A new version of Back in 249 is ready with improvements and fixes.';

  @override
  String get updateNow => 'Update';

  @override
  String get updateLater => 'Later';

  @override
  String get updateDownloaded => 'Update downloaded. Restart to finish.';

  @override
  String get updateRestart => 'Restart';

  @override
  String get galleryTitle => 'Choose photos';

  @override
  String get galleryDone => 'Done';

  @override
  String get galleryAllowAccess => 'Allow photo access';

  @override
  String get galleryEmpty => 'No photos here';

  @override
  String get noInternetBanner => 'No internet connection';

  @override
  String get backOnlineBanner => 'Back online';

  @override
  String get noInternetSignIn =>
      'No internet connection. Check your Wi-Fi or mobile data and try again.';

  @override
  String get blockedAccounts => 'Blocked accounts';

  @override
  String get noBlockedAccounts => 'You haven\'t blocked anyone.';

  @override
  String get searchPeople => 'Search people';

  @override
  String get followSuggestionsDone =>
      'Done! Public accounts were followed. Private accounts will see your request.';

  @override
  String get followFailed =>
      'Couldn\'t follow right now. Check your connection and try again.';

  @override
  String get followBack => 'Follow back';

  @override
  String get peopleYouMayKnow => 'People you may know';

  @override
  String get suggestedForYou => 'Suggested for you';

  @override
  String get followsYou => 'Follows you';

  @override
  String get seeAll => 'See all';

  @override
  String get photoDate => 'Photo date';

  @override
  String get addPhotoDate => 'Add photo date';

  @override
  String get filledFromPhoto => 'Location and date filled in from your photo';

  @override
  String uploadingProgress(int current, int total) {
    return 'Uploading photo $current of $total';
  }

  @override
  String get uploadFailedRetry =>
      'Couldn\'t finish posting. Your photos and text are kept.';

  @override
  String get muteUser => 'Mute';

  @override
  String get unmute => 'Unmute';

  @override
  String get userMuted => 'Muted. You won\'t see their posts in your feed.';

  @override
  String get mutedAccounts => 'Muted accounts';

  @override
  String get noMutedAccounts => 'You haven\'t muted anyone.';

  @override
  String get undo => 'Undo';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'This permanently deletes your profile, posts, photos and followers. You can\'t undo it.';

  @override
  String get deleteAccountPasswordHint => 'Enter your password to confirm';

  @override
  String get deleteAccountConfirm => 'Delete forever';

  @override
  String get deleteAccountWrongPassword => 'That password isn\'t right.';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete the account. Check your connection and try again.';

  @override
  String get accountSetPrivate => 'Account set to private';

  @override
  String get accountSetPublic => 'Account set to public';

  @override
  String unfollowConfirmTitle(String name) {
    return 'Unfollow $name?';
  }

  @override
  String get unfollowConfirmBody =>
      'Their posts will disappear from your feed.';

  @override
  String get locationApproximate =>
      'Location rounded to about 1 km to protect your privacy. Move the pin to change it.';

  @override
  String get errorLoadingProfile => 'Couldn\'t load the profile.';

  @override
  String get languageChangedTo => 'Language changed to English';

  @override
  String get openSettings => 'Open settings';

  @override
  String get galleryPermissionNeeded =>
      'Allow photo access to pick pictures from your gallery.';

  @override
  String get photosEmpty => 'No photos in this album yet.';

  @override
  String get dateFilledFromPhoto => 'Date filled in from your photo';

  @override
  String get a11yReact => 'React';

  @override
  String get a11yShare => 'Share';

  @override
  String get a11yBookmark => 'Bookmark';

  @override
  String get a11yMoreOptions => 'More options';

  @override
  String get a11yClose => 'Close';

  @override
  String get a11yMenu => 'Menu';

  @override
  String get a11yTogglePassword => 'Show or hide password';

  @override
  String get a11yClear => 'Clear';

  @override
  String get reviewPhotos => 'Review photos';

  @override
  String get seeWhoReacted => 'See who reacted';

  @override
  String get noReactionsYet => 'No reactions yet';

  @override
  String reactedBy(int count) {
    return 'Reactions ($count)';
  }

  @override
  String get a11yRemovePhoto => 'Remove photo';

  @override
  String get a11yAddPhoto => 'Add photos';

  @override
  String a11yRate(int stars) {
    return 'Rate $stars stars';
  }

  @override
  String a11yPostPhoto(String name) {
    return 'Photo by $name';
  }

  @override
  String get verifyEmailTitle => 'Confirm your email';

  @override
  String get verifyEmailBody =>
      'We sent a link to this address. Open it to finish signing up, then come back here.';

  @override
  String get verifyEmailCheckSpam =>
      'Can\'t find it? Check your spam or junk folder.';

  @override
  String get verifyEmailDone => 'I\'ve confirmed it';

  @override
  String get verifyEmailNotYet =>
      'Not confirmed yet. Open the link in the email first.';

  @override
  String get verifyEmailResend => 'Send the link again';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Send again in ${seconds}s';
  }

  @override
  String get verifyEmailSent => 'Link sent. Check your inbox.';

  @override
  String get verifyEmailTooMany =>
      'Too many tries. Wait a few minutes and try again.';

  @override
  String get verifyEmailFailed =>
      'Something went wrong. Check your connection and try again.';

  @override
  String get verifyEmailWrong => 'Wrong email? Sign up again';

  @override
  String get verifyEmailWrongConfirm =>
      'This removes the account you just made, so you can sign up again with the right email.';

  @override
  String get verifyEmailWrongAction => 'Remove and start over';

  @override
  String get emailReminderText =>
      'Confirm your email so you can get back into your account if you ever log out or forget your password.';

  @override
  String get emailReminderSentText =>
      'We sent a link to this address. Open it, then tap Done.';

  @override
  String get emailReminderSend => 'Send link';

  @override
  String get emailReminderLater => 'Later';

  @override
  String get emailReminderDone => 'Done';

  @override
  String get emailReminderConfirmed => 'Email confirmed. Thank you!';

  @override
  String get changeEmail => 'Change email';

  @override
  String get changeEmailHint =>
      'Your email stays the same until you open the link we send to the new address.';

  @override
  String get changeEmailNew => 'New email';

  @override
  String get changeEmailPassword => 'Current password';

  @override
  String get changeEmailPasswordEmpty => 'Enter your current password.';

  @override
  String get changeEmailInvalid => 'Enter a valid email address.';

  @override
  String get changeEmailSame => 'That\'s already your email.';

  @override
  String get changeEmailWrongPassword => 'Wrong password.';

  @override
  String get changeEmailInUse => 'Another account already uses this email.';

  @override
  String get changeEmailSentTitle => 'Check your new email';

  @override
  String changeEmailSentBody(String email) {
    return 'We sent a link to $email. Open it to switch to this address, then sign in again with it.';
  }

  @override
  String get emailReminderChangePending =>
      'Open the link we sent to your new address, then tap Done and sign in again with it.';

  @override
  String get searchPlacesHint => 'Search for a place';

  @override
  String get searchPlacesNone =>
      'No places found. Try another spelling, or tap the map.';

  @override
  String get searchPlacesFailed =>
      'Couldn\'t search. Check your connection, or tap the map.';
}
