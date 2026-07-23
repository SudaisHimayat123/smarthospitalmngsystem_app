import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../services/firestore_service.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({FirestoreService? firestore}) : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<NotificationModel>>? _sub;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      _sub?.cancel();
      if (user == null) {
        _notifications = [];
        notifyListeners();
      } else {
        _setLoading(true);
        try {
          final stream = _firestore.streamNotifications();
          _sub = stream.listen((list) {
            _notifications = list;
            _setLoading(false);
          }, onError: (e) {
            _error = 'Failed to load notifications.';
            _setLoading(false);
          });
        } catch (e) {
          _error = 'Failed to load notifications.';
          _setLoading(false);
        }
      }
    });
  }

  Future<void> markRead(String id) async {
    _setLoading(true);
    try {
      await _firestore.markNotificationRead(id);
    } catch (e) {
      _error = 'Unable to mark notification read.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> markAllRead() async {
    _setLoading(true);
    try {
      for (final n in _notifications) {
        if (!n.isRead) {
          await _firestore.markNotificationRead(n.id);
        }
      }
    } catch (e) {
      _error = 'Unable to mark all notifications.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteNotification(String id) async {
    _setLoading(true);
    try {
      await _firestore.deleteNotification(id);
    } catch (e) {
      _error = 'Unable to delete notification.';
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
