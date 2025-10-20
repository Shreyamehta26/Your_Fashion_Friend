import 'package:flutter/material.dart';
//import 'package:flutter_application_1/model/chat_message.dart'; // For StyleItem, Occasion, ChatMessage
import 'dart:async';

import 'package:hi/models.dart'; // For simulation delay

// NOTE: You need to define StyleItem, Occasion, ChatMessage in chat_message.dart.
// The content of chat_message.dart is already correct based on previous steps.

class StylePreferencesPage extends StatefulWidget {
  const StylePreferencesPage({super.key});

  @override
  _StylePreferencesPageState createState() => _StylePreferencesPageState();
}

class _StylePreferencesPageState extends State<StylePreferencesPage> {
  final Color primaryColor = Colors.purple.shade700;
  final Color accentColor = Colors.pink.shade400;

  // --- Style Categories Data ---
  final List<String> _mainCategories = [
    "Hairstyle",
    "Makeup",
    "Dress",
    "Blouse",
    "Saree",
    "Accessories",
  ];

  // --- Sub-Category/Items Data (Placeholder) ---
  final Map<String, List<Map<String, dynamic>>> _categoryItems = {
    "Hairstyle": [
      {"name": "Bun", "icon": Icons.lens_blur_outlined},
      {"name": "Curls", "icon": Icons.waving_hand_outlined},
      {"name": "Braid", "icon": Icons.mediation_outlined},
      {"name": "Straight", "icon": Icons.linear_scale},
    ],
    "Makeup": [
      {"name": "Nude Look", "icon": Icons.palette_outlined},
      {"name": "Smokey Eyes", "icon": Icons.remove_red_eye_outlined},
      {"name": "Glam Look", "icon": Icons.diamond_outlined},
    ],
    "Dress": [
      {"name": "Party Wear", "icon": Icons.stars_outlined},
      {"name": "A-Line", "icon": Icons.ac_unit_outlined},
      {"name": "Gowns", "icon": Icons.castle_outlined},
    ],
    "Blouse": [
      {"name": "V-Neck", "icon": Icons.architecture_outlined},
      {"name": "Boat Neck", "icon": Icons.anchor_outlined},
      {"name": "Backless", "icon": Icons.invert_colors_off},
    ],
    "Saree": [
      {"name": "Silk", "icon": Icons.local_florist_outlined},
      {"name": "Cotton", "icon": Icons.texture_outlined},
      {"name": "Georgette", "icon": Icons.grain_outlined},
    ],
    "Accessories": [
      {"name": "Jewelry", "icon": Icons.diamond},
      {"name": "Bags", "icon": Icons.work_outline},
      {"name": "Footwear", "icon": Icons.hiking},
    ],
  };

  String _selectedMainCategory = "Hairstyle";
  List<ChatMessage> _chatHistory = []; // Placeholder for Chat history
  final TextEditingController _chatController = TextEditingController();

  // --- Helper Widgets ---

  // Category Selector Bar (Horizontal scrollable tabs)
  Widget _buildCategorySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children:
            _mainCategories.map((category) {
              final isSelected = _selectedMainCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: ChoiceChip(
                  label: Text(category),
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
                        _selectedMainCategory = category;
                      });
                    }
                  },
                ),
              );
            }).toList(),
      ),
    );
  }

  // Item Grid for the selected category (Bottom half)
  Widget _buildCategoryItemsGrid() {
    final items = _categoryItems[_selectedMainCategory] ?? [];
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16.0,
        mainAxisSpacing: 16.0,
        childAspectRatio: 0.7, // Adjust for better spacing
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${item['name']} applied to the model!')),
            );
          },
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryColor.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item['icon'] as IconData,
                          size: 40,
                          color: accentColor,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedMainCategory == "Dress" ? 'Try On' : 'Apply',
                          style: TextStyle(color: primaryColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item['name'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Chat Bot Implementation (Separate from the Try-On View) ---
  void _sendChatMessage() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _chatHistory.add(ChatMessage(text: text, isUser: true));
    });
    _chatController.clear();

    // Simulate AI response delay
    await Future.delayed(const Duration(seconds: 1));

    // Simulate AI logic based on the prompt
    String aiResponse;
    if (text.toLowerCase().contains('kurti') ||
        text.toLowerCase().contains('dress')) {
      aiResponse =
          "Based on your request, I've curated some stylish kurti/dress options for you. Check the 'AI Suggestions' tab for try-on!";
    } else if (text.toLowerCase().contains('saree')) {
      aiResponse =
          "Sarees are timeless! Are you looking for a specific fabric or occasion? I can suggest the best look for your body type.";
    } else {
      aiResponse =
          "That's a great fashion query! Let me check the trends and your profile. I suggest trying the 'Bun' hairstyle for a chic look.";
    }

    setState(() {
      _chatHistory.add(ChatMessage(text: aiResponse, isUser: false));
    });
  }

  Widget _buildChatTab() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.all(16.0),
            itemCount: _chatHistory.length,
            itemBuilder: (context, index) {
              final message = _chatHistory[_chatHistory.length - 1 - index];
              return _buildChatMessage(message);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  decoration: InputDecoration(
                    hintText: 'Ask your AI Stylist a question...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                  ),
                  onSubmitted: (_) => _sendChatMessage(),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 24,
                backgroundColor: accentColor,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _sendChatMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChatMessage(ChatMessage message) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(top: 8, bottom: 8, left: 60),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(
              12,
            ).copyWith(topRight: Radius.zero),
          ),
          child: Text(
            message.text,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      );
    } else {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(top: 8, bottom: 8, right: 60),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(
              12,
            ).copyWith(topLeft: Radius.zero),
          ),
          child: Text(
            message.text,
            style: TextStyle(color: Colors.grey.shade800, fontSize: 16),
          ),
        ),
      );
    }
  }

  // --- Main Try-On Body ---

  Widget _buildTryOnBody() {
    return Column(
      children: [
        // Top Half: 3D Model/Live View
        Expanded(
          flex: 4,
          child: Container(
            color: primaryColor.withOpacity(0.05),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // FIX: Replaced Icons.three_d_rotation with Icons.view_in_ar
                  Icon(Icons.view_in_ar, size: 100, color: primaryColor),
                  const SizedBox(height: 8),
                  const Text(
                    '3D Avatar View / Live Try-On',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Styling: $_selectedMainCategory',
                    style: TextStyle(fontSize: 14, color: accentColor),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Horizontal Category Selector
        _buildCategorySelector(),

        // Bottom Half: Items Grid
        Expanded(flex: 3, child: _buildCategoryItemsGrid()),
      ],
    );
  }

  // --- Tabs for Style Preferences Page ---
  Widget _buildStyleTab() =>
      _buildTryOnBody(); // Style tab is now the Try-On Body
  Widget _buildOccasionTab() =>
      const Center(child: Text("Occasion Selection Coming Soon..."));
  Widget _buildAISuggestionsTab() =>
      const Center(child: Text("AI Suggested Outfits Coming Soon..."));

  Widget _buildBody(int selectedIndex) {
    switch (selectedIndex) {
      case 0: // Style Tab (Now Try-On Studio)
        return _buildStyleTab();
      case 1: // Occasion Tab
        return _buildOccasionTab();
      case 2: // AI Suggestions Tab
        return _buildAISuggestionsTab();
      case 3: // Chat Tab
        return _buildChatTab();
      default:
        return const Center(child: Text("Unknown tab"));
    }
  }

  // State to manage the Bottom Navigation Index
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedTabIndex == 3 ? "AI Stylist Chat" : "Try-On Studio",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
      ),
      body: _buildBody(_selectedTabIndex),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTabIndex,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.style),
            label: "Try-On",
          ), // Changed label
          BottomNavigationBarItem(icon: Icon(Icons.event), label: "Occasion"),
          BottomNavigationBarItem(
            icon: Icon(Icons.recommend),
            label: "AI Suggestion",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "AI Chat"),
        ],
      ),
    );
  }
}
