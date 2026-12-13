import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),

      body: CustomScrollView(
        slivers: [

          // =========================
          // HEADER
          // =========================
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: const Color(0xFF087F4F),
            foregroundColor: Colors.white,

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF075E3B),
                      Color(0xFF159A62),
                      Color(0xFF55C98A),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      const SizedBox(height: 25),

                      // PROFILE PHOTO
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: 0.15,
                              ),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 45,
                          backgroundColor: Color(0xFFE1F7EB),
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Color(0xFF159A62),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Pengguna Finance Tracker',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Kelola keuangan dengan lebih bijak 🌱',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // =========================
          // CONTENT
          // =========================
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // =========================
                  // ACCOUNT
                  // =========================
                  const Text(
                    'Akun',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B2B),
                    ),
                  ),

                  const SizedBox(height: 12),

                  _buildMenuCard(
                    icon: Icons.person_outline,
                    title: 'Informasi Profil',
                    subtitle: 'Kelola informasi akun',
                    onTap: () {
                      _showComingSoon(context);
                    },
                  ),

                  _buildMenuCard(
                    icon: Icons.notifications_none,
                    title: 'Notifikasi',
                    subtitle: 'Atur pemberitahuan aplikasi',
                    onTap: () {
                      _showComingSoon(context);
                    },
                  ),

                  const SizedBox(height: 24),

                  // =========================
                  // APP SETTINGS
                  // =========================
                  const Text(
                    'Pengaturan Aplikasi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B2B),
                    ),
                  ),

                  const SizedBox(height: 12),

                  _buildMenuCard(
                    icon: Icons.palette_outlined,
                    title: 'Tampilan',
                    subtitle: 'Atur tampilan aplikasi',
                    onTap: () {
                      _showComingSoon(context);
                    },
                  ),

                  _buildMenuCard(
                    icon: Icons.language_outlined,
                    title: 'Bahasa',
                    subtitle: 'Bahasa Indonesia',
                    onTap: () {
                      _showComingSoon(context);
                    },
                  ),

                  _buildMenuCard(
                    icon: Icons.security_outlined,
                    title: 'Keamanan',
                    subtitle: 'Privasi dan keamanan data',
                    onTap: () {
                      _showComingSoon(context);
                    },
                  ),

                  const SizedBox(height: 24),

                  // =========================
                  // ABOUT
                  // =========================
                  const Text(
                    'Tentang',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B2B),
                    ),
                  ),

                  const SizedBox(height: 12),

                  _buildMenuCard(
                    icon: Icons.info_outline,
                    title: 'Tentang Aplikasi',
                    subtitle: 'Finance Tracker AI',
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'Finance Tracker AI',
                        applicationVersion: '1.0.0',
                        applicationIcon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE1F7EB),
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet,
                            color: Color(0xFF159A62),
                          ),
                        ),
                        children: const [
                          Text(
                            'Aplikasi pencatatan keuangan '
                            'dengan fitur AI untuk membantu '
                            'mengelola transaksi dan keuangan.',
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // =========================
                  // LOGOUT
                  // =========================
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      icon: const Icon(
                        Icons.logout,
                        color: Color(0xFFE05252),
                      ),
                      label: const Text(
                        'Keluar',
                        style: TextStyle(
                          color: Color(0xFFE05252),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        side: const BorderSide(
                          color: Color(0xFFE05252),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      'Finance Tracker AI • v1.0.0',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MENU CARD
  // ============================================================

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),

        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F7EE),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF159A62),
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF173B2B),
            fontSize: 14,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
        ),

        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),

        onTap: onTap,
      ),
    );
  }

  // ============================================================
  // COMING SOON
  // ============================================================

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Fitur ini akan segera tersedia ✨',
        ),
        backgroundColor: const Color(0xFF159A62),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ============================================================
  // LOGOUT DIALOG
  // ============================================================

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Keluar dari aplikasi?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar?',
          ),
          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Logout berhasil',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFFE05252),
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }
}
