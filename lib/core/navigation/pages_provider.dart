import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Define the state for PageControllerProvider
class PageControllerState {
  final PageController pageController;
  final int currentPage;

  PageControllerState({
    required this.pageController,
    this.currentPage = 0,
  });

  PageControllerState copyWith({
    PageController? pageController,
    int? currentPage,
  }) {
    return PageControllerState(
      pageController: pageController ?? this.pageController,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

// Create a Notifier for PageControllerProvider
class PageControllerNotifier extends Notifier<PageControllerState> {
  @override
  PageControllerState build() {
    return PageControllerState(pageController: PageController());
  }

  void setPage(int page) {
    if (state.pageController.hasClients) {
      state.pageController.jumpToPage(page);
      state = state.copyWith(currentPage: page);
    }
  }

void reset() {
    state.pageController.dispose(); // Dispose of the current PageController
    state = PageControllerState(pageController: PageController()); // Create a new PageController
  }
  
}

// Create a Riverpod provider for PageControllerNotifier
final pageControllerProvider = NotifierProvider<PageControllerNotifier, PageControllerState>(() {
  return PageControllerNotifier();
});