import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();

  Future<void> sendReport(ReportModel report) async {
    await _reportService.sendReport(report);
    notifyListeners();
  }

  Future<void> updateStatus(String documentId, String status) async {
    await _reportService.updateStatus(documentId, status);
    notifyListeners();
  }

  Future<void> deleteReport(String documentId) async {
    await _reportService.deleteReport(documentId);
    notifyListeners();
  }
}