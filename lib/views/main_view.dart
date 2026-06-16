import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/navigation_view_model.dart';
import 'home_view.dart';
import 'phone_view.dart';
import 'email_view.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final navigationViewModel = context.read<NavigationViewModel>();
    _pageController = PageController(initialPage: navigationViewModel.currentIndex);
    
    // Listen to tab index changes from the ViewModel to update PageController
    navigationViewModel.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    final navigationViewModel = context.read<NavigationViewModel>();
    final newIndex = navigationViewModel.currentIndex;
    if (_pageController.hasClients && _pageController.page?.round() != newIndex) {
      _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    context.read<NavigationViewModel>().removeListener(_handleTabChange);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigationViewModel = context.watch<NavigationViewModel>();
    final currentIndex = navigationViewModel.currentIndex;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          navigationViewModel.changeTab(index);
        },
        children: const [
          HomeView(),
          PhoneView(),
          EmailView(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            navigationViewModel.changeTab(index);
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
            );
          },
          backgroundColor: Theme.of(context).colorScheme.surface,
          indicatorColor: Theme.of(context).colorScheme.primaryContainer,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.phone_outlined),
              selectedIcon: Icon(Icons.phone),
              label: 'Llamar',
            ),
            NavigationDestination(
              icon: Icon(Icons.email_outlined),
              selectedIcon: Icon(Icons.email),
              label: 'Correo',
            ),
          ],
        ),
      ),
    );
  }
}
