import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_dectection_app/models/detection_history.dart';
import 'package:image_dectection_app/providers/history_provider.dart';
import 'package:image_dectection_app/providers/user_provider.dart';
import 'package:image_dectection_app/screens/chat_screen.dart';
import 'package:image_dectection_app/screens/history_screen.dart';
import 'package:image_dectection_app/widgets/edit_name_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:line_icons/line_icons.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
  }

  // NEW METHOD: Show Developer Info Bottom Sheet
  void _showDeveloperInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Developer Icon/Image
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.code,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                const SizedBox(height: 16),

                // Title
                Text(
                  'Developer Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSecondary,
                  ),
                ),

                const SizedBox(height: 8),

                // Developer Name
                Text(
                  'Nomi dev', // Replace with actual developer name
                  style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).colorScheme.onSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                // Role
                Text(
                  'Flutter Developer',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSecondary.withOpacity(0.8),
                  ),
                ),

                const SizedBox(height: 20),

                // Information Items
                _buildInfoItem(
                  context,
                  icon: Icons.email,
                  title: 'Email',
                  value: 'nomi.devx@gmail.com', // Replace with actual email
                ),

                const SizedBox(height: 12),

                _buildInfoItem(
                  context,
                  icon: Icons.business,
                  title: 'Company',
                  value: 'AgencyX Tech Inc.', // Replace with actual company
                ),

                const SizedBox(height: 24),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(
                        context,
                      ).colorScheme.onSecondary,
                      side: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSecondary.withOpacity(0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper method for info items
  Widget _buildInfoItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.secondary.withOpacity(0.8),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.onSecondary.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSecondary.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileOptions(BuildContext context, UserProvider userProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Edit Name Option
                _buildProfileOption(
                  context,
                  icon: Icons.edit,
                  title: 'Edit Name',
                  onTap: () {
                    Navigator.pop(context);
                    _editUserName(context, userProvider);
                  },
                ),

                const SizedBox(height: 12),

                // Take Photo Option
                _buildProfileOption(
                  context,
                  icon: Icons.camera_alt,
                  title: 'Take Photo',
                  onTap: () async {
                    Navigator.pop(context);
                    await userProvider.updateImageFromCamera();
                  },
                ),

                const SizedBox(height: 12),

                // Choose from Gallery Option
                _buildProfileOption(
                  context,
                  icon: Icons.photo_library,
                  title: 'Choose from Gallery',
                  onTap: () async {
                    Navigator.pop(context);
                    await userProvider.updateImageFromGallery();
                  },
                ),

                const SizedBox(height: 12),

                // Reset to Default Option
                _buildProfileOption(
                  context,
                  icon: Icons.restore,
                  title: 'Reset to Default',
                  onTap: () async {
                    Navigator.pop(context);
                    await userProvider.resetToDefault();
                  },
                ),

                const SizedBox(height: 20),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(
                        context,
                      ).colorScheme.onSecondary,
                      side: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSecondary.withOpacity(0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).colorScheme.secondary.withOpacity(0.8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.onSecondary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editUserName(
    BuildContext context,
    UserProvider userProvider,
  ) async {
    final currentName = userProvider.user?.name ?? 'Click Here';

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => EditNameDialog(currentName: currentName),
    );

    if (newName != null && newName.isNotEmpty && newName != currentName) {
      await userProvider.updateName(newName);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Name updated to $newName'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _openCameraAndSendToChat(BuildContext context) async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1920,
    );

    if (photo != null) {
      _navigateToChatScreen(File(photo.path));
    }
  }

  Future<void> _uploadFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
    );

    if (image != null && mounted) {
      Navigator.pop(context); // Close bottom sheet
      _navigateToChatScreen(File(image.path));
    }
  }

  void _deleteChat(BuildContext context, int index) async {
    final historyProvider = Provider.of<HistoryProvider>(
      context,
      listen: false,
    );

    try {
      // Use the provider's delete method which handles saving automatically
      await historyProvider.deleteHistory(index);

      // Show confirmation snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Chat deleted successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Show error snackbar if something goes wrong
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete chat'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _addFromURL() async {
    if (mounted) Navigator.pop(context); // Close bottom sheet

    final TextEditingController urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Image from URL'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            hintText: 'Enter image URL',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (urlController.text.isNotEmpty) {
                Navigator.pop(context);
                // Here you would typically download the image from URL
                // For now, we'll just show a snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('URL feature coming soon!')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _searchFromWeb() async {
    if (mounted) Navigator.pop(context); // Close bottom sheet

    final TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Image from Web'),
        content: TextField(
          controller: searchController,
          decoration: const InputDecoration(
            hintText: 'Enter search term',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                Navigator.pop(context);
                // Here you would typically search for images
                // For now, we'll just show a snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Searching for "${searchController.text}"...',
                    ),
                  ),
                );
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _navigateToChatScreen(File imageFile) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChatScreen(imageFile: imageFile)),
    );
  }

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);

    if (index == 0) {
      _showUploadBottomSheet();
    } else if (index == 1) {
      _openCameraAndSendToChat(context);
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HistoryScreen()),
      );
    }
  }

  void _showUploadBottomSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.secondary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBottomSheetItem(
                icon: LineIcons.upload,
                text: 'Upload from Gallery',
                onTap: _uploadFromGallery,
              ),
              const SizedBox(height: 16),
              _buildBottomSheetItem(
                icon: LineIcons.link,
                text: 'Add from URL',
                onTap: _addFromURL,
              ),
              const SizedBox(height: 16),
              _buildBottomSheetItem(
                icon: LineIcons.search,
                text: 'Search from Web',
                onTap: _searchFromWeb,
              ),
              const SizedBox(height: 20),
              // Close button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: BorderSide(color: Colors.black54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Close'),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.black87),
            const SizedBox(width: 14),
            Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final historyProvider = Provider.of<HistoryProvider>(context);
    final recentHistory = historyProvider.history;

    return Scaffold(
      backgroundColor: theme.colorScheme.secondary,
      body: SafeArea(
        child: Stack(
          children: [
            // Original content (unchanged)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile Row
                  Consumer<UserProvider>(
                    builder: (context, userProvider, child) {
                      final user = userProvider.user;
                      return GestureDetector(
                        onTap: () => _showProfileOptions(context, userProvider),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundImage: user?.imagePath != null
                                  ? user!.imagePath!.startsWith('assets/')
                                        ? AssetImage(user.imagePath!)
                                              as ImageProvider
                                        : FileImage(File(user.imagePath!))
                                  : const AssetImage(
                                      'assets/images/profile_picture.jpeg',
                                    ),
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontSize: 20,
                                    color: theme.colorScheme.onSecondary,
                                  ),
                                ),
                                Text(
                                  user?.name ?? 'Click Here',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // Data Containers Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildDataContainer(
                        'Image searches',
                        recentHistory.length.toString(),
                        theme.colorScheme.primary,
                        theme,
                      ),
                      const SizedBox(width: 20),
                      _buildDataContainer(
                        'Categories Explored',
                        '8.4M', // Fixed number of categories
                        theme.colorScheme.primary,
                        theme,
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Categories Title
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Categories',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSecondary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Categories Horizontal List
                  SizedBox(
                    height: 150,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildCategoryCard("Camera", LineIcons.camera, theme),
                        _buildCategoryCard(
                          "Headphones",
                          LineIcons.headphones,
                          theme,
                        ),
                        _buildCategoryCard("Food", LineIcons.hamburger, theme),
                        _buildCategoryCard("Laptop", LineIcons.laptop, theme),
                        _buildCategoryCard("Nature", LineIcons.tree, theme),
                        _buildCategoryCard("Machine", LineIcons.cogs, theme),
                        _buildCategoryCard("Human", LineIcons.user, theme),
                        _buildCategoryCard("Objects", LineIcons.box, theme),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Recent Searches Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Searches',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSecondary,
                          ),
                        ),
                        if (recentHistory.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const HistoryScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'See All',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Recent Searches List
                  Expanded(
                    child: recentHistory.isEmpty
                        ? _buildEmptyState(theme)
                        : SizedBox(
                            height: 180,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: recentHistory.length,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemBuilder: (context, index) {
                                final item = recentHistory[index];
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: _buildRecentSearchItem(
                                    context: context,
                                    index: index,
                                    historyItem: item,
                                    backgroundColor: _getRandomColor(index),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),

            // ADDED: 3-dot menu button using Positioned widget (floating)
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () => _showDeveloperInfo(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.more_vert,
                    color: theme.colorScheme.onSecondary,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: theme.colorScheme.primary,
        selectedItemColor: theme.colorScheme.secondary,
        unselectedItemColor: theme.colorScheme.onPrimary,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LineIcons.upload),
            label: 'Upload',
          ),
          BottomNavigationBarItem(
            icon: Icon(LineIcons.camera),
            label: 'Camera',
          ),
          BottomNavigationBarItem(
            icon: Icon(LineIcons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LineIcons.image,
            size: 80,
            color: theme.colorScheme.onSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 20),
          Text(
            'No recent searches',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSecondary.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Start by uploading an image or using camera',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSecondary.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getRandomColor(int index) {
    final colors = [
      const Color(0xFFB8E986), // Light Green
      const Color(0xFFA2D2FF), // Light Blue
      const Color(0xFFFFAFCC), // Light Pink
      const Color(0xFFFFD670), // Light Yellow
      const Color(0xFFC8B6FF), // Light Purple
    ];
    return colors[index % colors.length];
  }
}

// CATEGORY CARD
Widget _buildCategoryCard(
  String categoryName,
  IconData iconData,
  ThemeData theme,
) {
  return Container(
    margin: const EdgeInsets.only(right: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: theme.colorScheme.secondary,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.2),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: theme.colorScheme.primary, width: 1),
          ),
          child: Icon(iconData, size: 40, color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 12),
        Text(
          categoryName,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    ),
  );
}

// DATA CONTAINER
Widget _buildDataContainer(
  String title,
  String data,
  Color bgColor,
  ThemeData theme,
) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            data.toString(),
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

// RECENT SEARCH ITEM - UPDATED
Widget _buildRecentSearchItem({
  required BuildContext context,
  required int index,
  required HistoryItem historyItem,
  required Color backgroundColor,
}) {
  // Find the first image message in the chat
  String? firstImagePath;
  for (var message in historyItem.messages) {
    if (message['image'] != null) {
      firstImagePath = message['image'] is File
          ? (message['image'] as File).path
          : message['image'] as String?;
      break;
    }
  }

  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ChatScreen(fromHistory: true, fullChat: historyItem.messages),
        ),
      );
    },
    onLongPress: () {
      _showDeleteBottomSheet(context, index);
    },
    child: Container(
      width: 160,
      height: 180,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        image: firstImagePath != null
            ? DecorationImage(
                image: firstImagePath.startsWith('http')
                    ? NetworkImage(firstImagePath) as ImageProvider
                    : FileImage(File(firstImagePath)),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  backgroundColor.withOpacity(0.3),
                  BlendMode.srcATop,
                ),
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  historyItem.date,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  historyItem.month,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  historyItem.time,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Icon(Icons.favorite_border, color: Colors.black45),
            ),
          ],
        ),
      ),
    ),
  );
}

void _showDeleteBottomSheet(BuildContext context, int index) {
  final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
  final historyItem = historyProvider.history[index];

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Delete Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.delete_outline, size: 30, color: Colors.red),
              ),

              const SizedBox(height: 16),

              // Title
              Text(
                'Delete Chat?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSecondary,
                ),
              ),

              const SizedBox(height: 8),

              // Description
              Text(
                'This action will permanently remove this chat from your history.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSecondary.withOpacity(0.7),
                ),
              ),

              const SizedBox(height: 24),

              // Buttons Row
              Row(
                children: [
                  // Cancel Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onSecondary,
                        side: BorderSide(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondary.withOpacity(0.3),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Delete Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final historyProvider = Provider.of<HistoryProvider>(
                          context,
                          listen: false,
                        );
                        try {
                          await historyProvider.deleteHistory(index);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Chat deleted successfully'),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to delete chat'),
                                backgroundColor: Colors.red,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
