import 'package:back_in_249/features/auth/widgets/email_reminder_banner.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/navigation/home.dart';
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/profile/providers/user_discovery_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';
import 'package:back_in_249/models/user.dart';
import 'package:back_in_249/core/widgets/empty_state.dart';
import 'package:back_in_249/core/widgets/error_state.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';

class UserSuggestionsPage extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  final bool isComplete;

  const UserSuggestionsPage({
    super.key, 
    required this.onComplete, 
    required this.isComplete
  });

  @override
  ConsumerState<UserSuggestionsPage> createState() =>
      _UserSuggestionsPageState();
}

class _UserSuggestionsPageState extends ConsumerState<UserSuggestionsPage> {
  final List<String> _selectedUsers = [];
  bool _isLoading = true;
  List<UserModel> _suggestedUsers = [];
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSuggestedUsers();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(userDiscoveryProvider.notifier).searchUsers(value.trim());
    });
  }

  Future<void> _onDone(AppLocalizations local) async {
    if (_saving) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      messenger.showSnackBar(SnackBar(
        content: Text(local.followingUsers),
        duration: const Duration(seconds: 2),
      ));
      await ref
          .read(userRelationsProvider.notifier)
          .followMany(List<String>.from(_selectedUsers));

      widget.onComplete();
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(local.followSuggestionsDone),
        duration: const Duration(seconds: 3),
      ));
      if (widget.isComplete) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (ctx) => _homeWithReminder()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(local.followFailed),
        backgroundColor: Colors.red,
      ));
      setState(() => _saving = false);
    }
  }

  Future<void> _loadSuggestedUsers() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final suggestedUsers = await ref.read(userDiscoveryProvider.notifier).getSuggestions();
      
      if (!mounted) return;
      
      setState(() {
        _suggestedUsers = suggestedUsers;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load suggestions: $e';
      });
    }
  }

  Future<void> _retryWithBasic() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final suggestedUsers = await ref.read(userDiscoveryProvider.notifier).getSuggestions(forceBasic: true);
      
      if (!mounted) return;
      
      setState(() {
        _suggestedUsers = suggestedUsers;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load suggestions: $e';
      });
    }
  }

  void _toggleUserSelection(String userId) {
    setState(() {
      if (_selectedUsers.contains(userId)) {
        _selectedUsers.remove(userId);
      } else {
        _selectedUsers.add(userId);
      }
    });
  }

  /// Home with the email reminder (older, unconfirmed accounts), the same
  /// wrapper main.dart uses, so finishing this screen doesn't drop the banner.
  Widget _homeWithReminder() => EmailReminderBanner(
        key: ValueKey(
            'email-reminder-${FirebaseAuth.instance.currentUser?.uid}'),
        onSignOut: () => ref.read(userProvider.notifier).signOut(ref),
        child: const Home(),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final local = AppLocalizations.of(context);
    final me = FirebaseAuth.instance.currentUser?.uid;
    final searching = _searchController.text.trim().isNotEmpty;
    final discovery = ref.watch(userDiscoveryProvider);
    final visibleUsers = (searching ? discovery.searchResults : _suggestedUsers)
        .where((u) => u.id != me)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(local!.suggestedUsers),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _errorMessage != null
              ? ErrorStateWidget(
                  message: _errorMessage!,
                  onRetry: _retryWithBasic,
                  retryLabel: local.retry,
                )
              : SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: local.searchPeople,
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: searching
                                ? IconButton(
                                    tooltip: AppLocalizations.of(context)!.a11yClear,
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearchChanged('');
                                    },
                                  )
                                : null,
                            isDense: true,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      if (visibleUsers.isEmpty) ...[
                        Expanded(
                          child: EmptyStateWidget(
                            icon: Icons.people_outline,
                            title: local.tryFollowing,
                            action: searching
                                ? null
                                : ElevatedButton(
                                    onPressed: _retryWithBasic,
                                    child: Text(local.retry),
                                  ),
                          ),
                        ),
                      ] else ...[
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            local.followSuggestionsDescription,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: visibleUsers.length,
                            itemBuilder: (context, index) {
                              final user = visibleUsers[index];
                              return _buildUserCard(user, theme);
                            },
                          ),
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton(
                              onPressed: _selectedUsers.isNotEmpty && !_saving
                                  ? () => _onDone(local)
                                  : null,
                              child: _saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : Text(
                                      _selectedUsers.isEmpty
                                          ? local.done
                                          : '${local.done} (${_selectedUsers.length})'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                widget.onComplete();
                                if (widget.isComplete) {
                                  Navigator.of(context).pop();
                                } else {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(builder: (ctx) => _homeWithReminder()),
                                  );
                                }
                              },
                              child: Text(local.skip),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildUserCard(UserModel user, ThemeData theme) {
    final local = AppLocalizations.of(context)!;
    final following =
        ref.watch(userProvider.select((u) => u.userModel?.following)) ??
            const <String>[];
    final alreadyFollowing = following.contains(user.id);
    final alreadyRequested =
        ref.watch(pendingFollowRequestsProvider).contains(user.id);
    final locked = alreadyFollowing || alreadyRequested;
    final isSelected = !locked && _selectedUsers.contains(user.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected
          ? theme.primaryColor.withValues(alpha: 0.5)
          : theme.cardColor,
      child: ListTile(
        leading: UserAvatar(
          profilePicUrl: user.profilePicUrl,
          name: user.name,
          radius: 24,
          backgroundColor: theme.primaryColor,
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                user.name.isNotEmpty ? user.name : 'Unknown User',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: theme.primaryColor),
              ),
            ),
            if (user.isPrivate) ...[
              const SizedBox(width: 6),
              Icon(Icons.lock, size: 14, color: theme.primaryColor),
            ],
          ],
        ),
        subtitle: Text('@${user.handler}'),
        trailing: locked
            ? Text(
                alreadyFollowing ? local.following : local.requested,
                style: TextStyle(color: theme.primaryColor, fontSize: 13),
              )
            : Icon(
                isSelected ? Icons.check_circle : Icons.add_circle_outline,
                color: isSelected ? theme.primaryColor : Colors.grey,
              ),
        onTap: locked ? null : () => _toggleUserSelection(user.id),
      ),
    );
  }
}
