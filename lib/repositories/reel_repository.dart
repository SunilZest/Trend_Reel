import '../models/reel_model.dart';
import '../services/firestore_service.dart';

class ReelRepository {
  final FirestoreService _service;

  ReelRepository(this._service);

  Stream<List<Reel>> watchReels({int limit = 6}) => _service.streamReels(limit: limit);

  Future<List<Reel>> fetchPage({int limit = 6, startAfter}) => _service.fetchReelsPage(limit: limit, startAfter: startAfter);
}
