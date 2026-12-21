import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry !'**
  String get retry;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @feature_coming_soon.
  ///
  /// In en, this message translates to:
  /// **'Feature coming soon!'**
  String get feature_coming_soon;

  /// No description provided for @post_reported.
  ///
  /// In en, this message translates to:
  /// **'Post reported'**
  String get post_reported;

  /// No description provided for @albumPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Album access permission denied'**
  String get albumPermissionDenied;

  /// No description provided for @suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get suggested;

  /// No description provided for @suggestedUsers.
  ///
  /// In en, this message translates to:
  /// **'Suggested users'**
  String get suggestedUsers;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @userDetailsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'User details not available'**
  String get userDetailsNotAvailable;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userName;

  /// No description provided for @delete_account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get delete_account;

  /// No description provided for @handlerNoAtSymbol.
  ///
  /// In en, this message translates to:
  /// **'Handler cannot contain @ symbols'**
  String get handlerNoAtSymbol;

  /// No description provided for @handlerNoSpaces.
  ///
  /// In en, this message translates to:
  /// **'Handler cannot contain spaces'**
  String get handlerNoSpaces;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @failedToToggleFollow.
  ///
  /// In en, this message translates to:
  /// **'Failed to toggle follow'**
  String get failedToToggleFollow;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @handlerAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'This handler is already taken'**
  String get handlerAlreadyTaken;

  /// No description provided for @handlerTooShort.
  ///
  /// In en, this message translates to:
  /// **'Handler must be at least 3 characters long'**
  String get handlerTooShort;

  /// No description provided for @user_unblocked.
  ///
  /// In en, this message translates to:
  /// **'User unblocked'**
  String get user_unblocked;

  /// No description provided for @label_unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get label_unblock;

  /// No description provided for @you_have_blocked_this_user.
  ///
  /// In en, this message translates to:
  /// **'You have blocked this user'**
  String get you_have_blocked_this_user;

  /// No description provided for @post_reported_for.
  ///
  /// In en, this message translates to:
  /// **'Post reported for:'**
  String get post_reported_for;

  /// No description provided for @user_reported_for.
  ///
  /// In en, this message translates to:
  /// **'User reported for:'**
  String get user_reported_for;

  /// No description provided for @report_user.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get report_user;

  /// No description provided for @youAreBlocked.
  ///
  /// In en, this message translates to:
  /// **'You\'re blocked'**
  String get youAreBlocked;

  /// No description provided for @user_blocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked'**
  String get user_blocked;

  /// No description provided for @label_report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get label_report;

  /// No description provided for @label_block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get label_block;

  /// No description provided for @label_are_you_sure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure'**
  String get label_are_you_sure;

  /// No description provided for @post_deleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted'**
  String get post_deleted;

  /// No description provided for @report_post.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get report_post;

  /// No description provided for @spam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get spam;

  /// No description provided for @inappropriate_content.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate Content'**
  String get inappropriate_content;

  /// No description provided for @harassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get harassment;

  /// No description provided for @violence_racism.
  ///
  /// In en, this message translates to:
  /// **'Violence or racism'**
  String get violence_racism;

  /// No description provided for @addPost.
  ///
  /// In en, this message translates to:
  /// **'Add Post'**
  String get addPost;

  /// No description provided for @postButton.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postButton;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location...'**
  String get location;

  /// No description provided for @caption.
  ///
  /// In en, this message translates to:
  /// **'Caption...'**
  String get caption;

  /// No description provided for @noImagesSelected.
  ///
  /// In en, this message translates to:
  /// **'No images selected'**
  String get noImagesSelected;

  /// No description provided for @postAdded.
  ///
  /// In en, this message translates to:
  /// **'Post Added'**
  String get postAdded;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @errorUploadingImage.
  ///
  /// In en, this message translates to:
  /// **'Error uploading image: {error}'**
  String errorUploadingImage(Object error);

  /// No description provided for @photosPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Photos permission denied'**
  String get photosPermissionDenied;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorLoading(Object error);

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'You have not bookmarked any posts.'**
  String get noBookmarks;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading..'**
  String get loading;

  /// No description provided for @errorLoadingPost.
  ///
  /// In en, this message translates to:
  /// **'Error loading post'**
  String get errorLoadingPost;

  /// No description provided for @postNotFound.
  ///
  /// In en, this message translates to:
  /// **'Post not found'**
  String get postNotFound;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @followingUsers.
  ///
  /// In en, this message translates to:
  /// **'Following users...'**
  String get followingUsers;

  /// No description provided for @followSuggestionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Follow users to see their posts in your feed.'**
  String get followSuggestionsDescription;

  /// No description provided for @noFollowRequests.
  ///
  /// In en, this message translates to:
  /// **'No follow requests'**
  String get noFollowRequests;

  /// No description provided for @errorLoadingRequests.
  ///
  /// In en, this message translates to:
  /// **'Error loading requests'**
  String get errorLoadingRequests;

  /// No description provided for @handlerMinLength.
  ///
  /// In en, this message translates to:
  /// **'Handler must be at least 3 characters'**
  String get handlerMinLength;

  /// No description provided for @handlerMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Handler cannot be more than 15 characters'**
  String get handlerMaxLength;

  /// No description provided for @errorUpdatingProfile.
  ///
  /// In en, this message translates to:
  /// **'Error updating profile'**
  String get errorUpdatingProfile;

  /// No description provided for @addReaction.
  ///
  /// In en, this message translates to:
  /// **'Add Reaction'**
  String get addReaction;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @error_fetching_notifications.
  ///
  /// In en, this message translates to:
  /// **'Error fetching notifications'**
  String get error_fetching_notifications;

  /// No description provided for @no_notifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get no_notifications;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @clearAllNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all notifications?'**
  String get clearAllNotificationsTitle;

  /// No description provided for @clearAllNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes all your notifications and can\'t be undone.'**
  String get clearAllNotificationsMessage;

  /// No description provided for @followedYou.
  ///
  /// In en, this message translates to:
  /// **'followed you.'**
  String get followedYou;

  /// No description provided for @reactToYourPost.
  ///
  /// In en, this message translates to:
  /// **'react to your post'**
  String get reactToYourPost;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// No description provided for @noCaption.
  ///
  /// In en, this message translates to:
  /// **'No caption'**
  String get noCaption;

  /// No description provided for @noLocation.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get noLocation;

  /// No description provided for @sign_up.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get sign_up;

  /// No description provided for @sign_in.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get sign_in;

  /// No description provided for @label_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get label_name;

  /// No description provided for @label_email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get label_email;

  /// No description provided for @label_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get label_password;

  /// No description provided for @label_confirm_password.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get label_confirm_password;

  /// No description provided for @error_no_internet.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get error_no_internet;

  /// No description provided for @error_invalid_email.
  ///
  /// In en, this message translates to:
  /// **'The email address is invalid'**
  String get error_invalid_email;

  /// No description provided for @error_user_not_found.
  ///
  /// In en, this message translates to:
  /// **'User not found. Please check your credentials'**
  String get error_user_not_found;

  /// No description provided for @error_wrong_password.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Please try again'**
  String get error_wrong_password;

  /// No description provided for @error_general.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again'**
  String get error_general;

  /// No description provided for @button_create_account.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get button_create_account;

  /// No description provided for @button_already_have_account.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get button_already_have_account;

  /// No description provided for @button_sign_in_with_google.
  ///
  /// In en, this message translates to:
  /// **'Sign In with Google'**
  String get button_sign_in_with_google;

  /// No description provided for @error_fix_form.
  ///
  /// In en, this message translates to:
  /// **'Please fix the errors in red before submitting.'**
  String get error_fix_form;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @confirm_password_prompt.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get confirm_password_prompt;

  /// No description provided for @confirm_password_mismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get confirm_password_mismatch;

  /// No description provided for @error_enter_name.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get error_enter_name;

  /// No description provided for @error_enter_email.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get error_enter_email;

  /// No description provided for @error_enter_password.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get error_enter_password;

  /// No description provided for @error_password_length.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get error_password_length;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @noPostsYet.
  ///
  /// In en, this message translates to:
  /// **'No posts yet!'**
  String get noPostsYet;

  /// No description provided for @followRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow requests'**
  String get followRequestsTitle;

  /// No description provided for @followRequests.
  ///
  /// In en, this message translates to:
  /// **'You have {number} follow requests'**
  String followRequests(Object number);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @searchForUsers.
  ///
  /// In en, this message translates to:
  /// **'Search for users'**
  String get searchForUsers;

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feed;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version: {string}'**
  String appVersion(Object string);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @addedToBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Added to bookmarks'**
  String get addedToBookmarks;

  /// No description provided for @removedFromBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmarks'**
  String get removedFromBookmarks;

  /// No description provided for @tryFollowing.
  ///
  /// In en, this message translates to:
  /// **'Try following people or add a post'**
  String get tryFollowing;

  /// No description provided for @label_Reactions.
  ///
  /// In en, this message translates to:
  /// **'{ReactionsCount} Reactions'**
  String label_Reactions(Object ReactionsCount);

  /// No description provided for @label_show_more.
  ///
  /// In en, this message translates to:
  /// **'show more'**
  String get label_show_more;

  /// No description provided for @label_show_less.
  ///
  /// In en, this message translates to:
  /// **'show less'**
  String get label_show_less;

  /// No description provided for @postUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This post is no longer available'**
  String get postUnavailable;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get unknownUser;

  /// No description provided for @label_no_bio.
  ///
  /// In en, this message translates to:
  /// **'No bio available'**
  String get label_no_bio;

  /// No description provided for @label_added_to_bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Added to bookmarks'**
  String get label_added_to_bookmarks;

  /// No description provided for @label_removed_from_bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmarks'**
  String get label_removed_from_bookmarks;

  /// No description provided for @label_delete_post.
  ///
  /// In en, this message translates to:
  /// **'Delete Post?'**
  String get label_delete_post;

  /// No description provided for @label_share_post.
  ///
  /// In en, this message translates to:
  /// **'Share Post'**
  String get label_share_post;

  /// No description provided for @label_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get label_delete;

  /// No description provided for @label_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get label_edit;

  /// No description provided for @label_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get label_save;

  /// No description provided for @label_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get label_cancel;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdated;

  /// No description provided for @profileNotUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile not updated successfully!'**
  String get profileNotUpdated;

  /// No description provided for @privateAccount.
  ///
  /// In en, this message translates to:
  /// **'Private Account'**
  String get privateAccount;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @handler.
  ///
  /// In en, this message translates to:
  /// **'Handler'**
  String get handler;

  /// No description provided for @updateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get updateProfile;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @unfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @posts.
  ///
  /// In en, this message translates to:
  /// **'posts'**
  String get posts;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @filterByLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get filterByLocation;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get filterByDate;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearFilters;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilters;

  /// No description provided for @noPostsMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No memories match your filter'**
  String get noPostsMatchFilter;

  /// No description provided for @memoryMap.
  ///
  /// In en, this message translates to:
  /// **'Memory map'**
  String get memoryMap;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pin on map'**
  String get pickOnMap;

  /// No description provided for @pinnedOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pinned on map'**
  String get pinnedOnMap;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get confirmLocation;

  /// No description provided for @tapMapToPin.
  ///
  /// In en, this message translates to:
  /// **'Or tap the map to drop a pin'**
  String get tapMapToPin;

  /// No description provided for @noPinnedMemories.
  ///
  /// In en, this message translates to:
  /// **'No pinned memories yet. Drop a pin when you post.'**
  String get noPinnedMemories;

  /// No description provided for @searchUsersTab.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get searchUsersTab;

  /// No description provided for @searchPostsTab.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get searchPostsTab;

  /// No description provided for @searchForPosts.
  ///
  /// In en, this message translates to:
  /// **'Search memories by place or caption'**
  String get searchForPosts;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Back in 249'**
  String get aboutTitle;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @aboutDescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Our story'**
  String get aboutDescriptionTitle;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Back in 249 is where Sudan\'s memories live. Share your photos, see moments from every corner of the country, and reconnect with the people and places you miss.'**
  String get aboutDescription;

  /// No description provided for @aboutFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get aboutFeaturesTitle;

  /// No description provided for @aboutFeatures.
  ///
  /// In en, this message translates to:
  /// **'• Share your photos and memories\n• Stay close to family and friends\n• Discover memories from all over Sudan\n• Search and filter by place and date, and see memories on a map\n• Notifications so you never miss a thing'**
  String get aboutFeatures;

  /// No description provided for @aboutCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Made with love'**
  String get aboutCreditsTitle;

  /// No description provided for @aboutCredits.
  ///
  /// In en, this message translates to:
  /// **'Made with love for Sudan.\nIn memory · لن ننسى'**
  String get aboutCredits;

  /// No description provided for @aboutSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get aboutSupport;

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// No description provided for @aboutEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email copied!'**
  String get aboutEmailCopied;

  /// No description provided for @aboutFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get aboutFeedbackTitle;

  /// No description provided for @aboutRatedThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for rating us!'**
  String get aboutRatedThanks;

  /// No description provided for @aboutRatePlay.
  ///
  /// In en, this message translates to:
  /// **'Rate us on Play Store'**
  String get aboutRatePlay;

  /// No description provided for @aboutThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for using Back in 249! We appreciate your support.'**
  String get aboutThanks;

  /// No description provided for @welcomeTitle1.
  ///
  /// In en, this message translates to:
  /// **'Take me back to Sudan'**
  String get welcomeTitle1;

  /// No description provided for @welcomeDesc1.
  ///
  /// In en, this message translates to:
  /// **'Bring back our beautiful memories of Sudan.'**
  String get welcomeDesc1;

  /// No description provided for @welcomeTitle2.
  ///
  /// In en, this message translates to:
  /// **'Stay close to your people'**
  String get welcomeTitle2;

  /// No description provided for @welcomeDesc2.
  ///
  /// In en, this message translates to:
  /// **'Follow family and friends and share your lovely moments with them.'**
  String get welcomeDesc2;

  /// No description provided for @welcomeTitle3.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get started'**
  String get welcomeTitle3;

  /// No description provided for @welcomeDesc3.
  ///
  /// In en, this message translates to:
  /// **'Sign up and take a trip down memory lane.'**
  String get welcomeDesc3;

  /// No description provided for @searchTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get searchTrending;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsersFound;

  /// No description provided for @authError.
  ///
  /// In en, this message translates to:
  /// **'Authentication error'**
  String get authError;

  /// No description provided for @cannotSharePost.
  ///
  /// In en, this message translates to:
  /// **'Cannot share this post'**
  String get cannotSharePost;

  /// No description provided for @errorSharing.
  ///
  /// In en, this message translates to:
  /// **'Error while sharing'**
  String get errorSharing;

  /// No description provided for @signedInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully!'**
  String get signedInSuccess;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed'**
  String get signInFailed;

  /// No description provided for @chooseImages.
  ///
  /// In en, this message translates to:
  /// **'Choose images'**
  String get chooseImages;

  /// No description provided for @userNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Please sign in first'**
  String get userNotAuthenticated;

  /// No description provided for @userNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'This account is not registered yet'**
  String get userNotRegistered;

  /// No description provided for @noImagesUploaded.
  ///
  /// In en, this message translates to:
  /// **'No images were uploaded'**
  String get noImagesUploaded;

  /// No description provided for @failedToPickImages.
  ///
  /// In en, this message translates to:
  /// **'Could not pick images'**
  String get failedToPickImages;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableNotifications;

  /// No description provided for @shareCheckOutPost.
  ///
  /// In en, this message translates to:
  /// **'Check out this memory on Back in 249!'**
  String get shareCheckOutPost;

  /// No description provided for @shareByLabel.
  ///
  /// In en, this message translates to:
  /// **'By'**
  String get shareByLabel;

  /// No description provided for @shareGetApp.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get shareGetApp;

  /// No description provided for @shareProfileText.
  ///
  /// In en, this message translates to:
  /// **'Check out {name}\'s profile on Back in 249!'**
  String shareProfileText(String name);

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'A new version of Back in 249 is ready with improvements and fixes.'**
  String get updateAvailableBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded. Restart to finish.'**
  String get updateDownloaded;

  /// No description provided for @updateRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get updateRestart;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get galleryTitle;

  /// No description provided for @galleryDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get galleryDone;

  /// No description provided for @galleryAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow photo access'**
  String get galleryAllowAccess;

  /// No description provided for @galleryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos here'**
  String get galleryEmpty;

  /// No description provided for @noInternetBanner.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetBanner;

  /// No description provided for @backOnlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get backOnlineBanner;

  /// No description provided for @noInternetSignIn.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your Wi-Fi or mobile data and try again.'**
  String get noInternetSignIn;

  /// No description provided for @blockedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Blocked accounts'**
  String get blockedAccounts;

  /// No description provided for @noBlockedAccounts.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get noBlockedAccounts;

  /// No description provided for @searchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get searchPeople;

  /// No description provided for @followSuggestionsDone.
  ///
  /// In en, this message translates to:
  /// **'Done! Public accounts were followed. Private accounts will see your request.'**
  String get followSuggestionsDone;

  /// No description provided for @followFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t follow right now. Check your connection and try again.'**
  String get followFailed;

  /// No description provided for @followBack.
  ///
  /// In en, this message translates to:
  /// **'Follow back'**
  String get followBack;

  /// No description provided for @peopleYouMayKnow.
  ///
  /// In en, this message translates to:
  /// **'People you may know'**
  String get peopleYouMayKnow;

  /// No description provided for @suggestedForYou.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you'**
  String get suggestedForYou;

  /// No description provided for @followsYou.
  ///
  /// In en, this message translates to:
  /// **'Follows you'**
  String get followsYou;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @photoDate.
  ///
  /// In en, this message translates to:
  /// **'Photo date'**
  String get photoDate;

  /// No description provided for @addPhotoDate.
  ///
  /// In en, this message translates to:
  /// **'Add photo date'**
  String get addPhotoDate;

  /// No description provided for @filledFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Location and date filled in from your photo'**
  String get filledFromPhoto;

  /// No description provided for @uploadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo {current} of {total}'**
  String uploadingProgress(int current, int total);

  /// No description provided for @uploadFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t finish posting. Your photos and text are kept.'**
  String get uploadFailedRetry;

  /// No description provided for @muteUser.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteUser;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @userMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted. You won\'t see their posts in your feed.'**
  String get userMuted;

  /// No description provided for @mutedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Muted accounts'**
  String get mutedAccounts;

  /// No description provided for @noMutedAccounts.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t muted anyone.'**
  String get noMutedAccounts;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, posts, photos and followers. You can\'t undo it.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password isn\'t right.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the account. Check your connection and try again.'**
  String get deleteAccountFailed;

  /// No description provided for @accountSetPrivate.
  ///
  /// In en, this message translates to:
  /// **'Account set to private'**
  String get accountSetPrivate;

  /// No description provided for @accountSetPublic.
  ///
  /// In en, this message translates to:
  /// **'Account set to public'**
  String get accountSetPublic;

  /// No description provided for @unfollowConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfollow {name}?'**
  String unfollowConfirmTitle(String name);

  /// No description provided for @unfollowConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Their posts will disappear from your feed.'**
  String get unfollowConfirmBody;

  /// No description provided for @locationApproximate.
  ///
  /// In en, this message translates to:
  /// **'Location rounded to about 1 km to protect your privacy. Move the pin to change it.'**
  String get locationApproximate;

  /// No description provided for @errorLoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the profile.'**
  String get errorLoadingProfile;

  /// No description provided for @languageChangedTo.
  ///
  /// In en, this message translates to:
  /// **'Language changed to English'**
  String get languageChangedTo;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @galleryPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Allow photo access to pick pictures from your gallery.'**
  String get galleryPermissionNeeded;

  /// No description provided for @photosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos in this album yet.'**
  String get photosEmpty;

  /// No description provided for @dateFilledFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Date filled in from your photo'**
  String get dateFilledFromPhoto;

  /// No description provided for @a11yReact.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get a11yReact;

  /// No description provided for @a11yShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get a11yShare;

  /// No description provided for @a11yBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get a11yBookmark;

  /// No description provided for @a11yMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get a11yMoreOptions;

  /// No description provided for @a11yClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get a11yClose;

  /// No description provided for @a11yMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get a11yMenu;

  /// No description provided for @a11yTogglePassword.
  ///
  /// In en, this message translates to:
  /// **'Show or hide password'**
  String get a11yTogglePassword;

  /// No description provided for @a11yClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get a11yClear;

  /// No description provided for @reviewPhotos.
  ///
  /// In en, this message translates to:
  /// **'Review photos'**
  String get reviewPhotos;

  /// No description provided for @seeWhoReacted.
  ///
  /// In en, this message translates to:
  /// **'See who reacted'**
  String get seeWhoReacted;

  /// No description provided for @noReactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No reactions yet'**
  String get noReactionsYet;

  /// No description provided for @reactedBy.
  ///
  /// In en, this message translates to:
  /// **'Reactions ({count})'**
  String reactedBy(int count);

  /// No description provided for @a11yRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get a11yRemovePhoto;

  /// No description provided for @a11yAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get a11yAddPhoto;

  /// No description provided for @a11yRate.
  ///
  /// In en, this message translates to:
  /// **'Rate {stars} stars'**
  String a11yRate(int stars);

  /// No description provided for @a11yPostPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo by {name}'**
  String a11yPostPhoto(String name);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to this address. Open it to finish signing up, then come back here.'**
  String get verifyEmailBody;

  /// No description provided for @verifyEmailCheckSpam.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Check your spam or junk folder.'**
  String get verifyEmailCheckSpam;

  /// No description provided for @verifyEmailDone.
  ///
  /// In en, this message translates to:
  /// **'I\'ve confirmed it'**
  String get verifyEmailDone;

  /// No description provided for @verifyEmailNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed yet. Open the link in the email first.'**
  String get verifyEmailNotYet;

  /// No description provided for @verifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Send the link again'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {seconds}s'**
  String verifyEmailResendIn(int seconds);

  /// No description provided for @verifyEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Link sent. Check your inbox.'**
  String get verifyEmailSent;

  /// No description provided for @verifyEmailTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a few minutes and try again.'**
  String get verifyEmailTooMany;

  /// No description provided for @verifyEmailFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your connection and try again.'**
  String get verifyEmailFailed;

  /// No description provided for @verifyEmailWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong email? Sign up again'**
  String get verifyEmailWrong;

  /// No description provided for @verifyEmailWrongConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes the account you just made, so you can sign up again with the right email.'**
  String get verifyEmailWrongConfirm;

  /// No description provided for @verifyEmailWrongAction.
  ///
  /// In en, this message translates to:
  /// **'Remove and start over'**
  String get verifyEmailWrongAction;

  /// No description provided for @emailReminderText.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email so you can get back into your account if you ever log out or forget your password.'**
  String get emailReminderText;

  /// No description provided for @emailReminderSentText.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to this address. Open it, then tap Done.'**
  String get emailReminderSentText;

  /// No description provided for @emailReminderSend.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get emailReminderSend;

  /// No description provided for @emailReminderLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get emailReminderLater;

  /// No description provided for @emailReminderDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get emailReminderDone;

  /// No description provided for @emailReminderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed. Thank you!'**
  String get emailReminderConfirmed;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @changeEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Your email stays the same until you open the link we send to the new address.'**
  String get changeEmailHint;

  /// No description provided for @changeEmailNew.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get changeEmailNew;

  /// No description provided for @changeEmailPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changeEmailPassword;

  /// No description provided for @changeEmailPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get changeEmailPasswordEmpty;

  /// No description provided for @changeEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get changeEmailInvalid;

  /// No description provided for @changeEmailSame.
  ///
  /// In en, this message translates to:
  /// **'That\'s already your email.'**
  String get changeEmailSame;

  /// No description provided for @changeEmailWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password.'**
  String get changeEmailWrongPassword;

  /// No description provided for @changeEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'Another account already uses this email.'**
  String get changeEmailInUse;

  /// No description provided for @changeEmailSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your new email'**
  String get changeEmailSentTitle;

  /// No description provided for @changeEmailSentBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it to switch to this address, then sign in again with it.'**
  String changeEmailSentBody(String email);

  /// No description provided for @emailReminderChangePending.
  ///
  /// In en, this message translates to:
  /// **'Open the link we sent to your new address, then tap Done and sign in again with it.'**
  String get emailReminderChangePending;

  /// No description provided for @searchPlacesHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get searchPlacesHint;

  /// No description provided for @searchPlacesNone.
  ///
  /// In en, this message translates to:
  /// **'No places found. Try another spelling, or tap the map.'**
  String get searchPlacesNone;

  /// No description provided for @searchPlacesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search. Check your connection, or tap the map.'**
  String get searchPlacesFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
