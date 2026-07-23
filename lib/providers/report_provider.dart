import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/report_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider({FirestoreService? firestore}) : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  List<ReportModel> _reports = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<ReportModel>>? _sub;

  List<ReportModel> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      _sub?.cancel();
      if (user == null) {
        _reports = [];
        notifyListeners();
      } else {
        _setLoading(true);
        try {
          final stream = _firestore.streamReports();
          _sub = stream.listen((list) {
            _reports = list;
            _setLoading(false);
          }, onError: (e) {
            _error = 'Failed to load reports.';
            _setLoading(false);
          });
        } catch (e) {
          _error = 'Failed to load reports.';
          _setLoading(false);
        }
      }
    });
  }

  Future<void> addReport(ReportModel r) async {
    _setLoading(true);
    try {
      await _firestore.saveReport(r);
    } catch (e) {
      _error = 'Unable to add report: $e';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateReport(ReportModel r) async {
    _setLoading(true);
    try {
      await _firestore.saveReport(r);
    } catch (e) {
      _error = 'Unable to update report.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteReport(String id) async {
    _setLoading(true);
    try {
      final report = _reports.firstWhere((r) => r.id == id);
      if (report.fileUrl != null && report.fileUrl!.isNotEmpty) {
        await StorageService().deleteFile(report.fileUrl!);
      }
      await _firestore.deleteReport(id);
    } catch (e) {
      _error = 'Unable to delete report.';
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
