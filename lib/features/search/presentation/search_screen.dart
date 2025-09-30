import 'dart:async';
import 'package:flutter/material.dart';

import '../../../core/constants/constants.dart';
import '../../../core/models/models.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/widgets/post_card.dart';
import '../../post/presentation/post_detail_screen.dart';
import '../../profile/presentation/profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  late final TabController _tabController;
  Timer? _debounceTimer;

  List<User> _userResults = [];
  List<Post> _postResults = [];

  bool _isLoadingUsers = false;
  bool _isLoadingPosts = false;
  bool _hasSearchedUsers = false;
  bool _hasSearchedPosts = false;

  bool get _isUsersTab => _tabController.index == 0;
  String get _currentQuery => _searchController.text.trim();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {}); // Atualiza UI (placeholder, estado da aba)
      if (_currentQuery.isNotEmpty) {
        _handleSearch(_currentQuery);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _handleSearch(String value) {
    final query = value.trim();
    if (_isUsersTab) {
      _searchUsers(query);
    } else {
      _searchPosts(query);
    }
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      setState(() {
        _userResults = [];
        _hasSearchedUsers = false;
      });
      return;
    }

    setState(() {
      _isLoadingUsers = true;
      _hasSearchedUsers = true;
    });

    try {
      final users = await _apiService.getUsers(search: query);
      if (mounted) {
        setState(() => _userResults = users);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _userResults = []);
      _showSearchError();
    } finally {
      if (mounted) {
        setState(() => _isLoadingUsers = false);
      }
    }
  }

  Future<void> _searchPosts(String query) async {
    if (query.isEmpty) {
      setState(() {
        _postResults = [];
        _hasSearchedPosts = false;
      });
      return;
    }

    setState(() {
      _isLoadingPosts = true;
      _hasSearchedPosts = true;
    });

    try {
      final posts = await _apiService.getPosts(search: query);
      if (mounted) {
        setState(() => _postResults = posts);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _postResults = []);
      _showSearchError();
    } finally {
      if (mounted) {
        setState(() => _isLoadingPosts = false);
      }
    }
  }

  void _clearResults() {
    setState(() {
      _searchController.clear();
      _userResults = [];
      _postResults = [];
      _hasSearchedUsers = false;
      _hasSearchedPosts = false;
    });
  }

  void _showSearchError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ErrorMessages.searchError),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildUsersTab() {
    if (_isLoadingUsers) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasSearchedUsers && _userResults.isEmpty) {
      return _EmptyState(
        icon: Icons.search_off,
        message: UIStrings.noUsersFound,
      );
    }

    if (!_hasSearchedUsers) {
      return _EmptyState(
        icon: Icons.search,
        message: UIStrings.typeToSearch,
      );
    }

    return ListView.builder(
      itemCount: _userResults.length,
      itemBuilder: (context, index) {
        final user = _userResults[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).primaryColor,
            child: Text(
              user.login[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            user.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text('@${user.login}'),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ProfileScreen(userLogin: user.login),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPostsTab() {
    if (_isLoadingPosts) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasSearchedPosts && _postResults.isEmpty) {
      return _EmptyState(
        icon: Icons.article_outlined,
        message: UIStrings.noPostsFound,
      );
    }

    if (!_hasSearchedPosts) {
      return _EmptyState(
        icon: Icons.search,
        message: UIStrings.typeToSearchPosts,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      itemCount: _postResults.length,
      itemBuilder: (context, index) {
        final post = _postResults[index];
        return PostCard(
          post: post,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => PostDetailScreen(post: post),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(UIStrings.searchTitle),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText:
                    _isUsersTab ? UIStrings.searchUsersHint : UIStrings.searchPostsHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _debounceTimer?.cancel();
                          _clearResults();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                fillColor: Colors.white,
                filled: true,
              ),
              onChanged: (value) {
                setState(() {}); 
                
                _debounceTimer?.cancel();
                
                _debounceTimer = Timer(const Duration(milliseconds: 500), () {
                  if (!mounted) return;
                  if (_searchController.text == value) {
                    _handleSearch(value);
                  }
                });
              },
              onSubmitted: _handleSearch,
            ),
          ),
          TabBar(
            controller: _tabController,
            indicatorColor: Theme.of(context).primaryColor,
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: UIStrings.searchUsersTabTitle),
              Tab(text: UIStrings.searchPostsTabTitle),
            ],
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUsersTab(),
                _buildPostsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
