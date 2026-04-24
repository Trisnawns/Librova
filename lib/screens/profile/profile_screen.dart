import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/screens/home/home_screen.dart';
import 'package:librova/screens/reviews/reviews_screen.dart';
import 'package:librova/screens/achievements/achievements_screen.dart';
import 'package:librova/screens/profile/edit_profile_screen.dart';
import 'package:librova/screens/profile/about_screen.dart';
import 'package:librova/screens/auth/welcome_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'User';
  String _userEmail = '';
  
  // ✅ Stats variables
  int _totalBooks = 0;
  int _totalReviews = 0;
  int _totalFinished = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadStats();
  }

  // ✅ Load user data from Supabase
  Future<void> _loadUserData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      setState(() {
        _userEmail = user.email ?? '';
        _userName = user.userMetadata?['username'] ?? user.email?.split('@').first ?? 'User';
      });
    }
  }

  // ✅ Load stats from database
  Future<void> _loadStats() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      // Fetch all books for this user
      final response = await Supabase.instance.client
          .from('books')
          .select()
          .eq('user_id', user.id);

      final books = response;

      // ✅ Hitung stats
      final totalBooks = books.length;
      final totalReviews = books.where((b) => 
        b['review'] != null && b['review'].toString().isNotEmpty
      ).length;
      final totalFinished = books.where((b) => 
        b['status'] == 'selesai'
      ).length;

      setState(() {
        _totalBooks = totalBooks;
        _totalReviews = totalReviews;
        _totalFinished = totalFinished;
        _isLoadingStats = false;
      });
    } catch (e) {
      print('❌ Error loading stats: $e');
      setState(() {
        _isLoadingStats = false;
      });
    }
  }

  // ✅ Refresh stats ketika screen ditampilkan
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // 🔵 HEADER BIRU DENGAN JUDUL
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 50, left: 25, right: 25, bottom: 30),
              decoration: const BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.elliptical(180, 35),
                  bottomRight: Radius.elliptical(180, 35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profil',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Kelola akun dan preferensimu.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 25),
                  
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 60,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  
                  Center(
                    child: Text(
                      _userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  
                  Center(
                    child: Text(
                      _userEmail,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 📊 STATS CARD - Dengan data real dari database
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: _isLoadingStats
                    ? const Center(
                        child: SizedBox(
                          height: 40,
                          width: 40,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            icon: Icons.book_rounded,
                            value: '$_totalBooks',
                            label: 'Total Buku',
                            color: AppTheme.primaryBlue,
                          ),
                          _buildDivider(),
                          _buildStatItem(
                            icon: Icons.edit_note_rounded,
                            value: '$_totalReviews',
                            label: 'Review',
                            color: Colors.orange,
                          ),
                          _buildDivider(),
                          _buildStatItem(
                            icon: Icons.check_circle_rounded,
                            value: '$_totalFinished',
                            label: 'Selesai',
                            color: Colors.green,
                          ),
                        ],
                      ),
              ),
            ),

            // ⚙️ MENU LIST
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // ✅ Edit Profil - Dengan Auto Refresh
                  _buildMenuItem(
                    icon: Icons.person_outline_rounded,
                    title: 'Edit Profil',
                    color: AppTheme.primaryBlue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                      ).then((_) {
                        // ✅ Refresh data ketika kembali
                        if (mounted) {
                          _loadUserData();
                          _loadStats();
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // ✅ Tentang
                  _buildMenuItem(
                    icon: Icons.info_outline_rounded,
                    title: 'Tentang',
                    color: Colors.indigo,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AboutScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // ✅ Logout
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.danger.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.danger.withOpacity(0.3),
                      ),
                    ),
                    child: GestureDetector(
                      onTap: _showLogoutDialog,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.danger.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.logout_rounded,
                              color: AppTheme.danger,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 15),
                          const Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.danger,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.danger.withOpacity(0.5),
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),

      // 🧭 BOTTOM NAVIGATION
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.lightText,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.grey.shade200,
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.darkText,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.lightText,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            },
            child: _buildNavItemContent(
              isSelected: false,
              iconOutline: Icons.book_rounded,
              iconFilled: Icons.book,
              label: 'Buku',
            ),
          ),
          
          GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ReviewsScreen()),
              );
            },
            child: _buildNavItemContent(
              isSelected: false,
              iconOutline: Icons.lightbulb_outline_rounded,
              iconFilled: Icons.lightbulb,
              label: 'Review',
            ),
          ),
          
          GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AchievementsScreen()),
              );
            },
            child: _buildNavItemContent(
              isSelected: false,
              iconOutline: Icons.emoji_events_outlined,
              iconFilled: Icons.emoji_events,
              label: 'Pencapaian',
            ),
          ),
          
          GestureDetector(
            onTap: () {},
            child: _buildNavItemContent(
              isSelected: true,
              iconOutline: Icons.person_outline_rounded,
              iconFilled: Icons.person,
              label: 'Profil',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItemContent({
    required bool isSelected,
    required IconData iconOutline,
    required IconData iconFilled,
    required String label,
  }) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 12 : 8,
                vertical: isSelected ? 8 : 6,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isSelected ? iconFilled : iconOutline,
                color: isSelected ? Colors.white : AppTheme.lightText,
                size: isSelected ? 24 : 22,
              ),
            ),
            if (isSelected)
              AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 250),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.logout_rounded, color: AppTheme.danger),
            const SizedBox(width: 10),
            const Text('Logout'),
          ],
        ),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (mounted) {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WelcomeScreen(),
                  ),
                );
              }
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}