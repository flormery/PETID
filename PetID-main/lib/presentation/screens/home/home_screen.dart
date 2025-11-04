import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pet_provider.dart';
import '../../providers/post_provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/chat_provider.dart';
import '../pets/my_pets.dart';
import '../social/discover_screen.dart';
import '../social/feed_screen.dart';
import '../social/post_create_screen.dart';
import '../matches/match_screen.dart';
import '../social/profile_screen.dart';
import '../chat/chat_list_screen.dart';
import '../ai/ai_hub_screen.dart';

// Enums para mejor tipado y mantenimiento
enum NavigationTab {
  feed(0, Icons.home, 'Inicio'),
  discover(1, Icons.explore, 'Explorar'),
  chats(2, Icons.chat_bubble, 'Chats'),
  matches(3, Icons.favorite, 'Matches'),
  pets(4, Icons.pets, 'Mascotas'),
  profile(5, Icons.person, 'Perfil');

  const NavigationTab(this.tabIndex, this.icon, this.label);
  final int tabIndex;
  final IconData icon;
  final String label;
}


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  // Controllers y animaciones
  late PageController _pageController;
  late AnimationController _fabAnimationController;
  late AnimationController _appBarAnimationController;
  late Animation<double> _fabAnimation;
  late Animation<double> _appBarAnimation;

  NavigationTab _currentTab = NavigationTab.feed;
  bool _isInitialized = false;

  // Screens con lazy loading
  final Map<NavigationTab, Widget> _screens = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeScreens();

    // Inicializar providers después del primer frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
    });
  }

  void _initializeControllers() {
    _pageController = PageController();

    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _appBarAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fabAnimationController,
        curve: Curves.elasticOut,
      ),
    );

    _appBarAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _appBarAnimationController,
        curve: Curves.easeOutBack,
      ),
    );

    // Iniciar animaciones
    _appBarAnimationController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _fabAnimationController.forward();
    });
  }

  void _initializeScreens() {
    _screens[NavigationTab.feed] = const FeedScreen();
    _screens[NavigationTab.discover] = const DiscoverScreen();
    _screens[NavigationTab.chats] = const ChatListScreen();
    _screens[NavigationTab.matches] = const MatchScreen();
    _screens[NavigationTab.pets] = const MyPetsScreen();
    _screens[NavigationTab.profile] = const ProfileScreen();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fabAnimationController.dispose();
    _appBarAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildBody() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: NavigationTab.values.map((tab) => _screens[tab]!).toList(),
      ),
    );
  }

  PreferredSizeWidget? _buildAppBar() {
    if (!_shouldShowAppBar()) return null;

    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: AnimatedBuilder(
        animation: _appBarAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -50 * (1 - _appBarAnimation.value)),
            child: Opacity(
              opacity: _appBarAnimation.value,
              child: AppBar(
                backgroundColor: AppColors.surface.withOpacity(0.95),
                elevation: 0,
                automaticallyImplyLeading: false,
                titleSpacing: 20,
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.surface.withOpacity(0.9),
                        AppColors.background.withOpacity(0.9),
                      ],
                    ),
                  ),
                ),
                title: _buildAppBarTitle(),
                actions: [_buildAIButton()],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBarTitle() {
    return Text(
      _getAppBarTitle(),
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildAIButton() {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        boxShadow: AppColors.buttonShadow,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(25),
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: _openAIHub,
          child: Container(
            padding: const EdgeInsets.all(12),
            child: const Icon(
              Icons.psychology,
              color: AppColors.textOnPrimary,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    if (!_shouldShowFab()) return null;

    return ScaleTransition(
      scale: _fabAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: AppColors.buttonShadow,
        ),
        child: FloatingActionButton.extended(
          onPressed: _createPost,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          elevation: 0,
          icon: const Icon(Icons.add, size: 24),
          label: const Text(
            'Publicar',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimaryWithOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: NavigationTab.values
                .map((tab) => _buildNavItem(tab))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(NavigationTab tab) {
    final isSelected = _currentTab == tab;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabTapped(tab),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isSelected
                ? AppColors.primaryWithOpacity(0.1)
                : Colors.transparent,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTabIcon(tab, isSelected),
              const SizedBox(height: 4),
              _buildTabLabel(tab, isSelected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabIcon(NavigationTab tab, bool isSelected) {
    switch (tab) {
      case NavigationTab.profile:
        return _buildProfileIcon(isSelected);
      case NavigationTab.chats:
        return _buildChatsIcon(tab, isSelected);
      case NavigationTab.matches:
        return _buildMatchesIcon(tab, isSelected);
      default:
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            tab.icon,
            color: isSelected ? AppColors.primary : AppColors.grey400,
            size: isSelected ? 26 : 24,
          ),
        );
    }
  }

  Widget _buildProfileIcon(bool isSelected) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.currentUser;

        if (user?.photoURL != null) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 30 : 28,
            height: isSelected ? 30 : 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.grey400,
                width: 2,
              ),
            ),
            child: CircleAvatar(
              backgroundImage: NetworkImage(user!.photoURL!),
              backgroundColor: AppColors.grey100,
            ),
          );
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isSelected ? 30 : 28,
          height: isSelected ? 30 : 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.grey400,
              width: 2,
            ),
          ),
          child: Icon(
            Icons.person_outline,
            size: isSelected ? 18 : 16,
            color: isSelected ? AppColors.primary : AppColors.grey400,
          ),
        );
      },
    );
  }

  Widget _buildChatsIcon(NavigationTab tab, bool isSelected) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        final unreadCount = chatProvider.totalUnreadCount;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                tab.icon,
                color: isSelected ? AppColors.primary : AppColors.grey400,
                size: isSelected ? 26 : 24,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                right: -8,
                top: -6,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.error.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: const TextStyle(
                      color: AppColors.textOnPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildMatchesIcon(NavigationTab tab, bool isSelected) {
    return Consumer<MatchProvider>(
      builder: (context, matchProvider, child) {
        final hasPendingRequests = matchProvider.pendingMatches.isNotEmpty;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                tab.icon,
                color: isSelected ? AppColors.primary : AppColors.grey400,
                size: isSelected ? 26 : 24,
              ),
            ),
            if (hasPendingRequests)
              Positioned(
                right: -8,
                top: -6,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surface,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    '${matchProvider.pendingMatches.length}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildTabLabel(NavigationTab tab, bool isSelected) {
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 200),
      style: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.grey400,
        fontSize: isSelected ? 12 : 11,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        letterSpacing: 0.2,
      ),
      child: Text(
        tab.label,
        textAlign: TextAlign.center,
      ),
    );
  }

  // Event handlers
  void _onPageChanged(int index) {
    final tab = NavigationTab.values[index];
    setState(() {
      _currentTab = tab;
    });
    _onTabChanged(tab);
  }

  void _onTabTapped(NavigationTab tab) {
    HapticFeedback.lightImpact();

    if (tab == NavigationTab.profile) {
      _navigateToProfile();
      return;
    }

    if (tab != _currentTab) {
      setState(() {
        _currentTab = tab;
      });
      _pageController.animateToPage(
        tab.index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  // Utility methods
  bool _shouldShowAppBar() {
    return _currentTab == NavigationTab.feed || _currentTab == NavigationTab.pets;
  }

  bool _shouldShowFab() {
    return _currentTab == NavigationTab.feed;
  }

  String _getAppBarTitle() {
    switch (_currentTab) {
      case NavigationTab.feed:
        return 'Inicio';
      case NavigationTab.pets:
        return 'Mis Mascotas';
      default:
        return 'PetID';
    }
  }

  // Navigation methods
  void _openAIHub() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AIHubScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation.drive(
              Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOutCubic)),
            ),
            child: child,
          );
        },
      ),
    );
  }

  void _navigateToProfile() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      HapticFeedback.lightImpact();

      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const ProfileScreen(
            isEditable: true,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ).then((_) => _refreshAfterProfileUpdate());
    }
  }

  void _createPost() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const PostCreateScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation.drive(
              Tween(begin: const Offset(0.0, 1.0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOutCubic)),
            ),
            child: child,
          );
        },
      ),
    ).then((_) => _refreshFeedAfterPost());
  }

  // Data management methods
  Future<void> _initializeProviders() async {
    if (_isInitialized) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (authProvider.currentUser == null) {
        print('❌ No hay usuario autenticado');
        return;
      }

      print('🚀 HomeScreen: Inicializando providers...');

      await _loadInitialData();

      setState(() {
        _isInitialized = true;
      });

      print('🎉 HomeScreen: Inicialización completa');
    } catch (e) {
      print('❌ Error inicializando providers: $e');
    }
  }

  Future<void> _loadInitialData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser!.id;

    // Cargar datos en paralelo para mejor rendimiento
    await Future.wait([
      _loadUserData(userId),
      _loadFeedData(),
      _loadUserPets(userId),
      _loadUserMatches(userId),
      _loadUserChats(userId),
    ]);
  }

  Future<void> _loadUserData(String userId) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.getUserById(userId);
    await userProvider.loadSuggestedUsers();
  }

  Future<void> _loadFeedData() async {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    await postProvider.loadFeedPosts(refresh: true);

    final authorIds = postProvider.feedPosts
        .map((post) => post.authorId)
        .toSet()
        .toList();

    if (authorIds.isNotEmpty) {
      await userProvider.preloadUsersForFeed(authorIds);
    }
  }

  Future<void> _loadUserPets(String userId) async {
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    petProvider.loadUserPets(userId);
  }

  Future<void> _loadUserMatches(String userId) async {
    final matchProvider = Provider.of<MatchProvider>(context, listen: false);
    await matchProvider.loadUserMatches(userId);
  }

  Future<void> _loadUserChats(String userId) async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    await chatProvider.loadUserChats(userId);
  }

  void _onTabChanged(NavigationTab tab) {
    switch (tab) {
      case NavigationTab.feed:
        _refreshFeedIfNeeded();
        break;
      case NavigationTab.discover:
        _loadSuggestedUsersIfNeeded();
        break;
      case NavigationTab.chats:
        _refreshChatsIfNeeded();
        break;
      case NavigationTab.matches:
        _loadMatchesIfNeeded();
        break;
      case NavigationTab.pets:
        _refreshPetsIfNeeded();
        break;
      case NavigationTab.profile:
        _loadProfileStats();
        break;
    }
  }

  Future<void> _refreshFeedIfNeeded() async {
    final postProvider = Provider.of<PostProvider>(context, listen: false);

    if (postProvider.feedPosts.isEmpty) {
      await _loadFeedData();
    }
  }

  Future<void> _loadSuggestedUsersIfNeeded() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (userProvider.suggestedUsers.isEmpty) {
      await userProvider.loadSuggestedUsers();
    }
  }

  Future<void> _refreshChatsIfNeeded() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    if (authProvider.currentUser != null && chatProvider.userChats.isEmpty) {
      await chatProvider.refreshChats(authProvider.currentUser!.id);
    }
  }

  Future<void> _loadMatchesIfNeeded() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final matchProvider = Provider.of<MatchProvider>(context, listen: false);

    if (authProvider.currentUser != null && matchProvider.userMatches.isEmpty) {
      await matchProvider.loadUserMatches(authProvider.currentUser!.id);
    }
  }

  void _refreshPetsIfNeeded() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final petProvider = Provider.of<PetProvider>(context, listen: false);

    if (authProvider.currentUser != null && petProvider.userPets.isEmpty) {
      petProvider.loadUserPets(authProvider.currentUser!.id);
    }
  }

  Future<void> _loadProfileStats() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      await userProvider.getUserStats(authProvider.currentUser!.id);
    }
  }

  Future<void> _refreshAfterProfileUpdate() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      await authProvider.refreshUserData();

      if (authProvider.currentUser != null) {
        userProvider.updateUserInCache(authProvider.currentUser!);
      }

      if (_currentTab == NavigationTab.profile) {
        await _loadProfileStats();
      }

      print('🔄 Datos actualizados después de editar perfil');
    } catch (e) {
      print('❌ Error refrescando datos: $e');
    }
  }

  Future<void> _refreshFeedAfterPost() async {
    await _loadFeedData();
    print('🔄 Feed refrescado después de crear post');
  }
}
