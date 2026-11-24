import 'package:back_in_249/l10n/app_localizations.dart';
import 'package:back_in_249/pages/home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:back_in_249/providers/user_provider.dart';
import 'package:back_in_249/models/user.dart';
import 'package:cached_network_image/cached_network_image.dart';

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
      final suggestedUsers = await ref.read(userProvider.notifier).getSuggestions();
      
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
      final suggestedUsers = await ref.read(userProvider.notifier).getSuggestions(forceBasic: true);
      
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
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _retryWithBasic,
                        child: Text(local.retry),
                      ),
                    ],
                  ),
                )
              : SafeArea(
                  child: Column(
                    children: [
                      if (_suggestedUsers.isEmpty) ...[
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                 Icon(Icons.people_outline, size: 64, color: theme.primaryColor,),
                                const SizedBox(height: 16),
                                Text(local.tryFollowing),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _retryWithBasic,
                                  child: Text(local.retry),
                                ),
                              ],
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
                                        await ref.read(userProvider.notifier).toggleFollow(_selectedUsers);
                                        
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
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: theme.primaryColor,
          backgroundImage: user.profilePicUrl.isNotEmpty
              ? CachedNetworkImageProvider(user.profilePicUrl)
              : null,
          child: user.profilePicUrl.isEmpty
              ? Text(
                  user.name.isNotEmpty ? user.name.substring(0, 1).toUpperCase() : '?',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                )
              : null,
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