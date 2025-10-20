import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hi/auth_service.dart';
import 'package:hi/views/login.dart';
import 'package:hi/views/style_preferences_page.dart';
import 'package:hi/views/custom_snackbar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required MaterialColor primaryColor,
    required MaterialColor accentColor,
  });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // MODIFIED: Initial selection is now "View Profile" or an equivalent sentinel
  String _selectedMenu = "View Profile";
  bool _isMenuExpanded = true;

  late final Color primaryColor;
  late final Color accentColor;

  late StreamSubscription _authStateSubscription;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    primaryColor = Theme.of(context).primaryColor;
    accentColor = Theme.of(context).colorScheme.secondary;
  }

  // MODIFIED: Removed the static "Profile" item.
  List<Map<String, dynamic>> get _menuItems {
    // Dynamically adjust the Auth item based on login status
    String authTitle = AuthService.isLoggedIn ? "View Profile" : "Login/Signup";
    IconData authIcon =
        AuthService.isLoggedIn ? Icons.account_circle : Icons.login;

    return [
      {"title": authTitle, "icon": authIcon, "isAuth": true},
      {"title": "Preferences", "icon": Icons.style_outlined},
      {"title": "Selfie Capture", "icon": Icons.camera_alt_outlined},
    ];
  }

  @override
  void initState() {
    super.initState();
    _authStateSubscription = AuthService.authStateChanges.listen((user) {
      if (mounted) {
        // When logged out, ensure the menu switches to the default/login view.
        if (user == null && _selectedMenu == "View Profile") {
          _selectedMenu = "Login/Signup";
        }
        // When logged in, ensure the menu switches to View Profile.
        if (user != null && _selectedMenu == "Login/Signup") {
          _selectedMenu = "View Profile";
        }
        setState(() {}); // Refresh UI when login/logout happens
      }
    });
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }

  // --- MENU BUILDING ---
  Widget _buildMenu() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _isMenuExpanded ? 200 : 70,
      color: primaryColor.withOpacity(0.05),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(
                  _isMenuExpanded
                      ? Icons.arrow_back_ios
                      : Icons.arrow_forward_ios,
                  size: 18,
                ),
                color: primaryColor,
                onPressed: () {
                  setState(() {
                    _isMenuExpanded = !_isMenuExpanded;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children:
                  _menuItems.map((item) {
                    // MODIFIED: Selection logic now solely relies on the item's title
                    final isSelected = item['title'] == _selectedMenu;

                    return _buildMenuItem(item['icon'], item['title'], () async {
                      if (item['isAuth'] == true) {
                        if (AuthService.isLoggedIn) {
                          // Already logged in, select "View Profile" (its title)
                          setState(() {
                            _selectedMenu = "View Profile";
                          });
                        } else {
                          // Not logged in, navigate to login page
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                          // After navigation, refresh the menu to reflect the new login state
                          setState(() {
                            _selectedMenu =
                                AuthService.isLoggedIn
                                    ? "View Profile"
                                    : "Login/Signup";
                          });
                        }
                      } else {
                        setState(() {
                          _selectedMenu = item['title'];
                        });
                      }
                    }, isSelected);
                  }).toList(),
            ),
          ),
          if (AuthService.isLoggedIn) _buildLogoutTile(),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap,
    bool isSelected,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      child: Material(
        color: isSelected ? primaryColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment:
                  _isMenuExpanded
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
              children: [
                SizedBox(width: _isMenuExpanded ? 12 : 0),
                Icon(icon, color: primaryColor),
                if (_isMenuExpanded) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutTile() {
    return _buildOptionTile(Icons.logout, "Logout", () async {
      await AuthService.logout();

      setState(() {
        _selectedMenu =
            "Login/Signup"; // Set menu to the default logged-out state
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Logged out successfully")));

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }, color: Colors.red.shade700);
  }

  // --- PROFILE EDITING (UNCHANGED) ---
  void _editProfileName(BuildContext context) async {
    final user = AuthService.currentUser;
    if (user == null) return;

    TextEditingController nameController = TextEditingController(
      text: user.displayName ?? "",
    );

    bool changesMade = false;

    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile Name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Full Name"),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () async {
                final newName = nameController.text.trim();

                if (newName.isEmpty) {
                  CustomSnackbar().showCustomSnackbar(
                    context,
                    "Name cannot be empty",
                    bgColor: Colors.red,
                  );
                  return;
                }

                if (newName != user.displayName) {
                  try {
                    await AuthService.updateProfile(
                      displayName: newName,
                      photoURL: user.photoURL,
                    );
                    changesMade = true;
                  } on FirebaseAuthException catch (e) {
                    CustomSnackbar().showCustomSnackbar(
                      context,
                      "Update failed: ${e.message}",
                      bgColor: Colors.red,
                    );
                    Navigator.of(dialogContext).pop();
                    return;
                  } catch (e) {
                    CustomSnackbar().showCustomSnackbar(
                      context,
                      "An unknown error occurred",
                      bgColor: Colors.red,
                    );
                    Navigator.of(dialogContext).pop();
                    return;
                  }
                }
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );

    if (changesMade) {
      setState(() {});
      CustomSnackbar().showCustomSnackbar(
        context,
        "Profile updated successfully!",
        bgColor: Colors.green,
      );
    }
  }

  // --- PROFILE CONTENT WIDGETS ---

  Widget _buildProfileContent(BuildContext context) {
    // MODIFIED: Check against "View Profile" or "Login/Signup" to show content
    if (_selectedMenu == "View Profile" || _selectedMenu == "Login/Signup") {
      if (!AuthService.isLoggedIn) {
        return _buildLoginPrompt();
      }

      return ListView(
        children: [
          _buildHeader(),

          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: TextButton.icon(
              icon: const Icon(Icons.edit, size: 18),
              label: const Text("Edit Profile"),
              onPressed: () => _editProfileName(context),
              style: TextButton.styleFrom(foregroundColor: primaryColor),
            ),
          ),

          _divider(),
          _buildStatsRow(),
          _divider(),

          _buildOptionTile(Icons.style, "Style Preferences", () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StylePreferencesPage()),
            );
          }),
          _buildOptionTile(Icons.settings, "Account Settings", () {}),
          _buildOptionTile(Icons.notifications, "Notifications", () {}),
          _buildOptionTile(Icons.help_outline, "Help & Support", () {}),
        ],
      );
    } else if (_selectedMenu == "Preferences") {
      return const StylePreferencesPage();
    } else {
      return _buildUnderConstructionContent();
    }
  }

  // (All other helper widgets remain UNCHANGED)
  Widget _buildStatsRow() {
    final user = AuthService.currentUser;
    final int posts = 12;
    final int followers = 58 + (user?.uid.hashCode ?? 0) % 100;
    final int following = 23;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(posts.toString(), "Posts"),
          _buildStatItem(
            followers.toString(),
            "Followers",
            onTap: () => _handleFollowersTap(),
          ),
          _buildStatItem(following.toString(), "Following"),
        ],
      ),
    );
  }

  void _handleFollowersTap() {
    CustomSnackbar().showCustomSnackbar(
      context,
      "Redirecting to Followers List...",
      bgColor: accentColor,
    );
  }

  Widget _buildStatItem(String count, String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_open, size: 64, color: accentColor),
          const SizedBox(height: 16),
          const Text(
            "Access Denied",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Please log in or sign up to view your profile.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.login),
            label: const Text("Login / Sign Up"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final user = AuthService.currentUser;
    final name = user?.displayName ?? "Guest User";
    final email = user?.email ?? "Not logged in";
    final image = user?.photoURL;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: primaryColor,
            backgroundImage:
                image != null && image.isNotEmpty
                    ? NetworkImage(image)
                    : const AssetImage('assets/images/default_avatar.png')
                        as ImageProvider,
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildUnderConstructionContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 64, color: accentColor),
          const SizedBox(height: 16),
          Text(
            _selectedMenu,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Coming Soon",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? primaryColor),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Icon(Icons.keyboard_arrow_right, color: Colors.grey.shade400),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  Widget _divider() => const Divider(height: 1, thickness: 0.6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            _buildMenu(), // left drawer menu
            Expanded(child: _buildProfileContent(context)),
          ],
        ),
      ),
    );
  }
}
