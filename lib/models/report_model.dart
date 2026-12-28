import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String itemId;
  final String reporterId;
  final String reason;
  final String status;
  final Timestamp createdAt;

  ReportModel({
    required this.id,
    required this.itemId,
    required this.reporterId,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'reporterId': reporterId,
      'reason': reason,
      'status': status,
      'createdAt': createdAt,
    };
  }

  factory ReportModel.fromMap(
      Map<String, dynamic> map, String documentId) {
    return ReportModel(
      id: documentId,
      itemId: map['itemId'] ?? '',
      reporterId: map['reporterId'] ?? '',
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'open',
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }
}