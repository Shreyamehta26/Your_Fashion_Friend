// lib/home_page.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hi/auth_service.dart'; // Ensure this path is correct
import 'package:hi/views/login.dart';
import 'package:hi/views/profile_page.dart'; // Assuming you have a separate ProfilePage

// 1. BottomTab Enum
/// Defines the tabs for the BottomNavigationBar.
enum BottomTab {
  home,
  selfieCapture,
  myWardrobe,
  virtualTryOn, // Screenshot Upload
  savedLooks, // Saved Looks (Heart Icon)
  profile,
}

// 2. AnimatedItem Widget (Kept for potential animations)
class AnimatedItem extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const AnimatedItem({super.key, required this.child, required this.delay});

  @override
  _AnimatedItemState createState() => _AnimatedItemState();
}

class _AnimatedItemState extends State<AnimatedItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(_animation),
        child: widget.child,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ❌ REMOVED: bool _isNavigating = false; // Not strictly needed with the new _onItemTap logic
  // ❌ REMOVED: bool _hasLoggedInOnce = false; // Not strictly needed with the new _onItemTap logic

  BottomTab _currentTab = BottomTab.home;

  // Color theme variables
  final Color primaryColor = Colors.purple.shade700;
  final Color accentColor = Colors.pink.shade400;

  // --- NEW STATE VARIABLES FOR TRY-ON FLOW ---
  // Item shown only on the Try-On tab's dummy model. (Source: Screenshot)
  Map<String, String>? _tryOnActiveItem;
  // Item shown on the Wardrobe tab's 3D model. (Source: Wardrobe item or Transferred Screenshot item)
  Map<String, String>? _wardrobeActiveItem;

  // Wardrobe Tab Logic
  int _selectedWardrobeTabIndex = 0;
  // --- NEW STATE FOR LEVEL 2 SELECTION ---
  String? _selectedSubCategory;

  final List<String> _wardrobeCategories = [
    "Dress",
    "Kurtis",
    "Makeup",
    "Hairstyle",
    "Blouse",
    "Shoes",
  ];

  // --- UPDATED Sample Data with Placeholder Asset Paths ---
  // NOTE: Ensure these images are in your 'assets/images/' folder and 'pubspec.yaml' is updated.
  final List<Map<String, String>> _clothingItems = [
    {
      "name": "Floral Kurti Set",
      "image": "asset/image.png",
      "source": "wardrobe",
    },
    {
      "name": "Silk Blend Saree",
      "image": "asset/image.png",
      "source": "wardrobe",
    },
    {
      "name": "Designer Party Dress",
      "image": "asset/image.png",
      "source": "wardrobe",
    },
    {
      "name": "Formal Trousers",
      "image": "asset/image.png",
      "source": "wardrobe",
    },
    {"name": "Heel Sandals", "image": "asset/image.png", "source": "wardrobe"},
    {
      "name": "Leather Jacket",
      "image": "asset/image.png",
      "source": "wardrobe",
    },
  ];

  // Sample saved looks (Used in Saved Looks Tab)
  final List<Map<String, String>> _savedLooks = [
    {
      "name": "Wedding Reception Look",
      "image": "asset/image.png",
      "category": "Saree",
      "date": "Oct 5",
    },
    {
      "name": "Client Meeting Wear",
      "image": "asset/image.png",
      "category": "Blazer",
      "date": "Sep 28",
    },
  ];

  // --- Sub-Category Data for Wardrobe (Nested Tabs Data) ---
  final Map<String, List<String>> _subCategories = {
    "Dress": [
      "All Dresses",
      "Party Wear",
      "Beach Wear",
      "Formals",
      "A-Line",
      "Gowns",
    ],
    "Kurtis": ["All Kurtis", "Anarkali", "Straight", "A-Line", "Front Slit"],
    "Blouse": ["All Blouses", "V-Neck", "Boat Neck", "Halter", "Backless"],
    "Shoes": ["All Shoes", "Heels", "Sneakers", "Flats", "Boots"],
    "Makeup": [
      "All Makeup",
      "Nude Look",
      "Smokey Eyes",
      "Glam Look",
      "Everyday",
    ],
    "Hairstyle": [
      "All Hair",
      "Bun",
      "Short Hair",
      "Braid",
      "Open Curls",
      "Straight",
    ],
  };

  // --- Helper Widgets ---

  @override
  void initState() {
    super.initState();
    // Initialize the selected sub-category for the default main category ("Dress")
    _updateSubCategorySelection(_wardrobeCategories[_selectedWardrobeTabIndex]);
  }

  void _updateSubCategorySelection(String mainCategory) {
    // Set the initial selected sub-category to the first one in the list (e.g., "All Dresses")
    final subCategories = _subCategories[mainCategory];
    if (subCategories != null && subCategories.isNotEmpty) {
      // Don't call setState here, only update the variable
      _selectedSubCategory = subCategories.first;
    } else {
      _selectedSubCategory = null;
    }
  }

  // ✅ FIX APPLIED: Removed the redundant login check.
  // The app should only reach HomePage if the user is already logged in or signed up.
  void _onItemTap(Map<String, String> item) async {
    // The previous login check block has been removed here.
    // Assuming if the user is on the HomePage, they are authorized to use the main features.

    // Continue with item action (e.g., try on Wardrobe item)
    setState(() {
      _wardrobeActiveItem = item;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${item['name']!} applied to the 3D model in Wardrobe!"),
      ),
    );
  }

  // UPDATED: To use Image.asset
  Widget _buildClothingItemCard(
    Map<String, String> item, {
    IconData icon = Icons.checkroom,
  }) {
    // Determine if this item is currently selected in the 3D view
    final isSelected =
        _wardrobeActiveItem != null &&
        _wardrobeActiveItem!['name'] == item['name'];

    // Check if the image path starts with 'assets/' to use Image.asset
    // Corrected the path check from 'asset\image.png' to include 'assets/' or 'asset/'
    final isRealImage =
        item['image'] != null &&
        (item['image']!.startsWith('asset/') ||
            item['image']!.startsWith('assets/'));

    return InkWell(
      onTap: () => _onItemTap(item),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side:
              isSelected
                  ? BorderSide(color: accentColor, width: 3.0)
                  : BorderSide.none,
        ),
        elevation: isSelected ? 12 : 6,
        shadowColor:
            isSelected
                ? accentColor.withOpacity(0.5)
                : primaryColor.withOpacity(0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child:
                  isRealImage
                      ? Image.asset(
                        // Use Image.asset for real image
                        item['image']!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                      : Container(
                        // Fallback for placeholder
                        color: Colors.grey.shade100, // Placeholder color
                        alignment: Alignment.center,
                        child: Icon(
                          icon,
                          size: 50,
                          color: primaryColor.withOpacity(0.5),
                        ),
                      ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                item['name']!,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: primaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Try-On Model View for Wardrobe (Top Half) ---
  Widget _buildWardrobeTryOnModel() {
    // Check if an item was transferred from the Try-On tab or selected from Wardrobe
    String currentItemName =
        _wardrobeActiveItem != null
            ? _wardrobeActiveItem!['name']!
            : "Default Avatar Outfit";

    // Check if the model is wearing a screenshot item that was transferred
    bool wearingScreenshotItem =
        _wardrobeActiveItem != null &&
        _wardrobeActiveItem!['source'] == 'screenshot';

    return Container(
      height: 280, // Height for the 3D view
      width: double.infinity,
      color: primaryColor.withOpacity(0.05),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.view_in_ar, size: 80, color: primaryColor),
            const SizedBox(height: 8),
            Text(
              '3D Avatar Wearing: $currentItemName',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (wearingScreenshotItem) ...[
              const SizedBox(height: 4),
              // The requested prompt/navigation button
              TextButton.icon(
                icon: Icon(Icons.recommend, size: 18, color: accentColor),
                label: Text(
                  'See more suggestions with this outfit',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "AI Suggestions for the uploaded outfit coming soon...",
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              // Clear the active item (to revert to the Wardrobe items)
              TextButton(
                onPressed: () {
                  setState(() {
                    _wardrobeActiveItem = null;
                  });
                },
                child: const Text(
                  'Clear Active Item & Use Wardrobe Items',
                  style: TextStyle(
                    color: Colors.grey,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                'Select an item below to try on.',
                style: TextStyle(
                  fontSize: 14,
                  color: primaryColor.withOpacity(0.8),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --- NEW WIDGET: AI STYLIST CHAT MODAL (Bottom Sheet) ---
  void _showAiStylistChatModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allow modal to take almost full height
      backgroundColor:
          Colors.transparent, // Make background transparent for rounded corners
      builder: (BuildContext context) {
        // Get height to reserve space for keyboard
        final double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
        final double screenHeight = MediaQuery.of(context).size.height;

        // Calculate modal height (e.g., 85% of screen height)
        final double modalHeight = screenHeight * 0.85;

        return Container(
          height:
              modalHeight + keyboardHeight, // Adjust height based on keyboard
          margin: EdgeInsets.only(bottom: keyboardHeight),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(25.0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle and close button
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 48), // Spacer for centering title
                  Text(
                    'AI Stylist Chat',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),

              const Divider(height: 1),

              // Chat Content Area (Placeholder for your Chat Logic)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        color: primaryColor.withOpacity(0.5),
                        size: 60,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Start your style conversation!',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Ask about outfit matching, trends, or body type suggestions.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),

              // Input Field (Simulated)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Type your fashion query...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30.0),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        // Auto-focus the field when the modal opens
                        autofocus: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryColor,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: () {
                          // Action to send message (Placeholder)
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Sending query to AI Stylist..."),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Tab Builders ---

  // 1. Home Tab (Unchanged)
  Widget _buildHomeTab() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: const Text(
            'StyleMate',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: primaryColor,
          pinned: true,
          actions: [
            InkWell(
              onTap: () {
                setState(() {
                  _currentTab = BottomTab.profile;
                });
              },
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: accentColor,
                  child: const Icon(Icons.person, color: Colors.white),
                ),
              ),
            ),
          ],
        ),

        // 1. PROMINENT GRADIENT CARD
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(
              top: 16.0,
              left: 16.0,
              right: 16.0,
              bottom: 8.0,
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  _currentTab = BottomTab.virtualTryOn;
                });
              },
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withOpacity(0.9),
                      accentColor.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Get, Set, Style',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap to try on a screenshot instantly!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // 2. AI STYLIST SUGGESTION BLOCK (Opens Chat Modal)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: InkWell(
              onTap: () {
                // Open the custom AI Stylist chat bottom sheet
                _showAiStylistChatModal(context);
              },
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.3),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.psychology_alt_outlined,
                      color: primaryColor,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Stylist Suggestion',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '"Which color kurti would suit my body type?"',
                            style: TextStyle(
                              fontSize: 14,
                              color: primaryColor.withOpacity(0.8),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: primaryColor,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 3. Trending Outfits Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 16.0, right: 16.0),
            child: Text(
              'Trending Items',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ),
        ),

        // 4. Trending Outfits Grid
        SliverPadding(
          padding: const EdgeInsets.all(16.0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
              childAspectRatio: 0.7,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              return _buildClothingItemCard(_clothingItems[index]);
            }, childCount: _clothingItems.length),
          ),
        ),
      ],
    );
  }

  // 2. Selfie Capture Tab (For 3D Model Generation) (Unchanged)
  Widget _buildSelfieCaptureTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Capture for 3D Avatar',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.face_retouching_natural_outlined,
                size: 100,
                color: accentColor,
              ),
              const SizedBox(height: 16),
              Text(
                'Create Your Virtual Model',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload a photo for a 3D model with exact body match.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              // Placeholder for Selfie Preview/Upload Area
              Container(
                height: 250,
                width: 250,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(0.5)),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.person_add_alt_1,
                        size: 40,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Upload/Capture Photo Here",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Capture Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Generating 3D Model from Photo..."),
                      ),
                    );
                  },
                  icon: const Icon(Icons.auto_fix_high, color: Colors.white),
                  label: const Text(
                    'GENERATE MY 3D AVATAR',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper to build the content for sub-category tabs
  Widget _buildSubCategoryContent(String mainCategory, String subCategory) {
    IconData icon;
    // Determine icon based on main category
    if (mainCategory == "Hairstyle") {
      icon = Icons.face_retouching_natural_outlined;
    } else if (mainCategory == "Makeup") {
      icon = Icons.palette_outlined;
    } else if (mainCategory == "Shoes") {
      icon = Icons.sensor_door_outlined;
    } else {
      icon = Icons.checkroom;
    }

    // Filter items based on selected sub-category if needed,
    // but for now, we just show sample items based on the main category.
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 4, // Fixed number of sample items per sub-category
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.0,
        mainAxisSpacing: 16.0,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        // Create sample data based on sub-category name
        final item = {
          // NOTE: Using a placeholder image for wardrobe items inside this view
          "name": "$subCategory Item ${index + 1}",
          "image":
              "asset/images/placeholder_${mainCategory.toLowerCase()}_${index + 1}.jpg",
          "source": "wardrobe",
        };
        // Use the updated _buildClothingItemCard to handle real/placeholder images
        return _buildClothingItemCard(item, icon: icon);
      },
    );
  }

  // --- NEW WIDGET: Level 2 Sub-Category Chips (Non-Scrolling TabBar) ---
  Widget _buildSubCategoryChips(String mainCategory) {
    final subCategories = _subCategories[mainCategory] ?? ["All Items"];

    // Fallback if the selected sub-category is no longer valid (e.g., after switching main tabs)
    if (!subCategories.contains(_selectedSubCategory)) {
      _selectedSubCategory = subCategories.first;
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children:
              subCategories.map((sub) {
                final isSelected = _selectedSubCategory == sub;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(sub),
                    selected: isSelected,
                    selectedColor: accentColor.withOpacity(0.9),
                    backgroundColor: primaryColor.withOpacity(0.1),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : primaryColor,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color:
                            isSelected
                                ? accentColor
                                : primaryColor.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedSubCategory = sub;
                        });
                      }
                    },
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  // 3. My Wardrobe Tab (NOW THE MAIN TRY-ON STUDIO with 3D Model on top)
  Widget _buildMyWardrobeTab() {
    return DefaultTabController(
      length: _wardrobeCategories.length,
      initialIndex: _selectedWardrobeTabIndex,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'My Digital Studio (Wardrobe)',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: primaryColor,
          elevation: 0,
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: accentColor,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            onTap: (index) {
              setState(() {
                _selectedWardrobeTabIndex = index;
                _updateSubCategorySelection(_wardrobeCategories[index]);
              });
            },
            tabs:
                _wardrobeCategories
                    .map((category) => Tab(text: category))
                    .toList(),
          ),
        ),
        body: Column(
          children: [
            // Top Half: 3D Model View
            _buildWardrobeTryOnModel(),

            // Level 2 Tab Bar (Sub-Categories)
            _buildSubCategoryChips(
              _wardrobeCategories[_selectedWardrobeTabIndex],
            ),

            // Bottom Half: Items Grid (Content of the selected sub-category)
            Expanded(
              child: TabBarView(
                children:
                    _wardrobeCategories.map((mainCategory) {
                      return _buildSubCategoryContent(
                        mainCategory,
                        _selectedSubCategory ?? "All Items",
                      );
                    }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4. Virtual Try-On Tab (Screenshot Upload) (Unchanged)
  Widget _buildVirtualTryOnTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Virtual Try-On (Screenshot)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.camera_enhance_outlined,
                size: 100,
                color: accentColor,
              ),
              const SizedBox(height: 16),
              Text(
                'Upload a Screenshot',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload an image of an outfit from any online shop to try it on your 3D model.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              // Placeholder for Screenshot Preview/Upload Area
              Container(
                height: 250,
                width: 250,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(0.5)),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_tryOnActiveItem != null) ...[
                        Image.asset(
                          // Placeholder image for the virtual try-on item
                          _tryOnActiveItem!['image']!,
                          height: 150,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _tryOnActiveItem!['name']!,
                          style: TextStyle(color: primaryColor),
                        ),
                      ] else
                        const Column(
                          children: [
                            Icon(
                              Icons.image_search,
                              size: 40,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Upload Screenshot Here",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Upload/Try-On Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Simulate image upload and try-on
                    final uploadedItem = {
                      "name": "Uploaded Summer Dress",
                      "image": "asset/image.png", // Placeholder image
                      "source": "screenshot",
                    };

                    setState(() {
                      _tryOnActiveItem = uploadedItem;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Try-On successful! ${uploadedItem['name']} is on the model.",
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.upload, color: Colors.white),
                  label: const Text(
                    'UPLOAD & VIRTUAL TRY-ON',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              if (_tryOnActiveItem != null) ...[
                const SizedBox(height: 16),
                // Button to transfer the item to the persistent Wardrobe 3D view
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _wardrobeActiveItem = _tryOnActiveItem;
                      _tryOnActiveItem = null;
                      _currentTab = BottomTab.myWardrobe; // Switch to Wardrobe
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Outfit transferred to My Digital Studio!",
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: Icon(Icons.fit_screen, color: primaryColor),
                  label: Text(
                    'TRANSFER TO DIGITAL STUDIO',
                    style: TextStyle(
                      fontSize: 16,
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // 5. Saved Looks Tab (Unchanged)
  Widget _buildSavedLooksTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Saved Looks',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
      ),
      body:
          _savedLooks.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 80,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No looks saved yet.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Try on items and tap the heart to save them!',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: _savedLooks.length,
                itemBuilder: (context, index) {
                  final look = _savedLooks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        radius: 30,
                        backgroundColor: primaryColor.withOpacity(0.1),
                        child: Icon(Icons.checkroom, color: primaryColor),
                      ),
                      title: Text(
                        look['name']!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: primaryColor,
                        ),
                      ),
                      subtitle: Text(
                        'Category: ${look['category']} • Saved: ${look['date']}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: Icon(
                        Icons.favorite,
                        color: accentColor,
                        size: 24,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Viewing saved look: ${look['name']!}",
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
    );
  }

  // 6. Profile Tab (Unchanged)
  Widget _buildProfileTab() {
    // Note: The actual content should be in ProfilePage, this is just a wrapper for the tab structure.
    return const ProfilePage(
      primaryColor: Colors.purple,
      accentColor: Colors.pink,
    );
  }

  // Main method to determine which tab content to display
  Widget _buildCurrentTab() {
    switch (_currentTab) {
      case BottomTab.home:
        return _buildHomeTab();
      case BottomTab.selfieCapture:
        return _buildSelfieCaptureTab();
      case BottomTab.myWardrobe:
        return _buildMyWardrobeTab();
      case BottomTab.virtualTryOn:
        return _buildVirtualTryOnTab();
      case BottomTab.savedLooks:
        return _buildSavedLooksTab();
      case BottomTab.profile:
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The body changes based on the selected tab
      body: _buildCurrentTab(),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: BottomTab.values.indexOf(_currentTab),
        onTap: (index) {
          setState(() {
            _currentTab = BottomTab.values[index];
            // Reset index on the Wardrobe tab when switching away and back
            if (_currentTab == BottomTab.myWardrobe) {
              _selectedWardrobeTabIndex = 0;
              _updateSubCategorySelection(_wardrobeCategories[0]);
            }
          });
        },
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey.shade600,
        type: BottomNavigationBarType.fixed, // Fixed style
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Selfie',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checkroom),
            label: 'Studio', // My Wardrobe
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mobile_friendly),
            label: 'Try-On', // Virtual Try-On
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Saved', // Saved Looks
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
