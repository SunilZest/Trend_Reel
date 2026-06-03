import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reel_model.dart';
import '../services/firestore_service.dart';
import '../repositories/reel_repository.dart';
import '../core/constants.dart';

class ReelController extends GetxController {
  final FirestoreService _firestore = Get.find<FirestoreService>();
  late final ReelRepository _repo;

  final reels = <Reel>[].obs;
  final isLoading = false.obs;
  final currentIndex = 0.obs;
  final pageController = PageController();
  StreamSubscription<List<Reel>>? _sub;

  DocumentSnapshot? _lastDoc;

  @override
  void onInit() {
    super.onInit();
    _repo = ReelRepository(_firestore);
    _listenInitial();
    pageController.addListener(_onPageScroll);
  }

  void _listenInitial() {
    isLoading.value = true;
    // Subscribe to a realtime stream for first page. For more advanced real-time
    // pagination you'd open additional listeners per page.
    _sub = _repo.watchReels(limit: AppConstants.pageSize).listen((data) {
      reels.assignAll(data);
      isLoading.value = false;
    });
    // Also set _lastDoc for pagination from a one-off snapshot.
    _firestore.fetchReelsSnapshot(limit: AppConstants.pageSize).then((snap) {
      if (snap.docs.isNotEmpty) {
        _lastDoc = snap.docs.last;
      }
    }).catchError((_) {});
  }

  void _onPageScroll() {
    final page = pageController.page?.round() ?? 0;
    currentIndex.value = page;
    // Preload next pages
    if (page >= reels.length - 2) {
      loadMore();
    }
  }

  void setCurrentIndex(int i) {
    currentIndex.value = i;
  }

  Future<void> loadMore() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      // For simple pagination we fetch the next page and append, tracking
      // the last document snapshot for subsequent calls.
      final snap = await _firestore.fetchReelsSnapshot(limit: AppConstants.pageSize, startAfter: _lastDoc);
      if (snap.docs.isNotEmpty) {
        final fetched = snap.docs.map((d) => Reel.fromDoc(d)).toList();
        reels.addAll(fetched);
        _lastDoc = snap.docs.last;
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    pageController.dispose();
    super.onClose();
  }
}
