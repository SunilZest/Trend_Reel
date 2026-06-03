import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/bottom_nav_controller.dart';
import 'home_view.dart';
import 'reels_view.dart';
import 'create_view.dart';
import 'add_reel_view.dart';
import 'search_view.dart';
import 'profile_view.dart';

class RootView extends StatefulWidget {
  const RootView({super.key});

  @override
  State<RootView> createState() => _RootViewState();
}

class _RootViewState extends State<RootView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    // Rebuild when window metrics (safe area insets) change so padding updates.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.put(BottomNavController());
    final windowPadding = MediaQueryData.fromWindow(WidgetsBinding.instance.window).viewPadding;
    final bottomInset = windowPadding.bottom;
    final topInset = windowPadding.top;
    final pages = [
      const HomeView(),
      const ReelsView(),
      const CreateView(),
      const SearchView(),
      const ProfileView(),
    ];

    return Obx(() => SafeArea(
          top: false,
          child: Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(kToolbarHeight + topInset),
              child: Padding(
                padding: EdgeInsets.only(top: topInset),
                child: AppBar(
                  leading: IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      // open create
                      nav.setIndex(2);
                    },
                  ),
                  title: Text(_titleForIndex(nav.index.value)),
                  centerTitle: true,
                  actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border))],
                ),
              ),
            ),
            body: pages[nav.index.value],
            floatingActionButton: nav.index.value == 1
                ? FloatingActionButton(
                    onPressed: () => Get.to(() => const AddReelView()),
                    child: const Icon(Icons.add),
                  )
                : null,
            bottomNavigationBar: Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: BottomNavigationBar(
                currentIndex: nav.index.value,
                onTap: nav.setIndex,
                type: BottomNavigationBarType.fixed,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
                  BottomNavigationBarItem(icon: Icon(Icons.video_collection_outlined), label: 'Reels'),
                  BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Create'),
                  BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
                  BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
                ],
              ),
            ),
          ),
        ));
  }
}
  String _titleForIndex(int idx) {
    switch (idx) {
      case 0:
        return 'Home';
      case 1:
        return 'Reels';
      case 2:
        return 'Create';
      case 3:
        return 'Search';
      case 4:
        return 'Profile';
      default:
        return 'Trend Reel';
    }
  }

