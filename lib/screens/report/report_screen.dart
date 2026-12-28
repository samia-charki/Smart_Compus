import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../models/report_model.dart';
import '../../providers/report_provider.dart';

class ReportScreen extends StatefulWidget {
  final String itemId;
  final String reporterId;

  const ReportScreen({
    super.key,
    required this.itemId,
    required this.reporterId,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {

  final _formKey = GlobalKey<FormState>();

  String selectedReason = "Spam";

  final List<String> reasons = [
    "Spam",
    "Faux objet",
    "Contenu inapproprié",
    "Informations incorrectes",
    "Autre",
  ];

  final TextEditingController _reasonController =
      TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Signaler un objet"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              DropdownButtonFormField<String>(
                value: selectedReason,
                decoration: const InputDecoration(
                  labelText: "Motif",
                  border: OutlineInputBorder(),
                ),
                items: reasons.map((reason) {
                  return DropdownMenuItem(
                    value: reason,
                    child: Text(reason),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedReason = value!;
                  });
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Commentaire (optionnel)",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),
SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: () async {

      final report = ReportModel(
        id: '',
        itemId: widget.itemId,
        reporterId: widget.reporterId,
        reason: selectedReason +
            (_reasonController.text.trim().isNotEmpty
                ? " : ${_reasonController.text.trim()}"
                : ""),
        status: "pending",
        createdAt: Timestamp.now(),
      );

      await context
          .read<ReportProvider>()
          .sendReport(report);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Signalement envoyé avec succès.",
          ),
        ),
      );

      Navigator.pop(context);
    },
    child: const Text("Signaler"),
  ),
),
            ],
          ),
        ),
      ),
    );
  }
}