import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/navigation/home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  @override
  void initState() {
    super.initState();
    _loadSuggestedUsers();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final local = AppLocalizations.of(context);
    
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
                      if (_suggestedUsers.isEmpty) ...[
                        Expanded(
                          child: EmptyStateWidget(
                            icon: Icons.people_outline,
                            title: local.tryFollowing,
                            action: ElevatedButton(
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
                            itemCount: _suggestedUsers.length,
                            itemBuilder: (context, index) {
                              final user = _suggestedUsers[index];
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
                              onPressed: _selectedUsers.isNotEmpty
                                  ? () async {
                                      try {
                                        // Show loading
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(local.followingUsers),
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );

                                        // Follow selected users
                                        await ref.read(userRelationsProvider.notifier).toggleFollow(_selectedUsers);
                                        
                                        widget.onComplete();
                                        if (!mounted) return;
                                        
                                        if (widget.isComplete && context.mounted) {
                                          Navigator.of(context).pop();
                                        } else {
                                          if (!context.mounted) return;
                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(builder: (ctx) => Home()),
                                          );
                                        }
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('${local.error}: $e'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                              child: Text(local.done),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                widget.onComplete();
                                if (widget.isComplete) {
                                  Navigator.of(context).pop();
                                } else {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(builder: (ctx) => Home()),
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
    final isSelected = _selectedUsers.contains(user.id);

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
        title: Text(
          user.name.isNotEmpty ? user.name : 'Unknown User',
          style:  TextStyle(fontWeight: FontWeight.bold, color: theme.primaryColor),
        ),
        subtitle: Text('@${user.handler}'),
        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.add_circle_outline,
          color: isSelected ? theme.primaryColor : Colors.grey,
        ),
        onTap: () => _toggleUserSelection(user.id),
      ),
    );
  }
}