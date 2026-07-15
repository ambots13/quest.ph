import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/dispute.dart';
import 'package:quest_ph_app/services/dispute_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final DisputeService _disputeService = DisputeService();
  late Future<List<Dispute>> _disputesFuture;

  @override
  void initState() {
    super.initState();
    _refreshDisputes();
  }

  void _refreshDisputes() {
    setState(() {
      _disputesFuture = _disputeService.getDisputes(status: 'arbitration');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(onPressed: _refreshDisputes, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Dispute>>(
        future: _disputesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No disputes in arbitration.'));
          }

          final disputes = snapshot.data!;
          return ListView.builder(
            itemCount: disputes.length,
            itemBuilder: (context, index) {
              final dispute = disputes[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text('Dispute ID: ${dispute.id}'),
                  subtitle: Text('Job ID: ${dispute.jobId}\nTriggered By: ${dispute.triggeredBy}'),
                  trailing: const Icon(Icons.gavel, color: Colors.red),
                  onTap: () {
                    _showResolveDialog(context, dispute);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showResolveDialog(BuildContext context, Dispute dispute) {
    final TextEditingController notesController = TextEditingController();
    String? selectedWinnerId;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Resolve Dispute'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Select Winner:'),
                  RadioListTile<String>(
                    title: const Text('Client'),
                    value: dispute.clientId,
                    groupValue: selectedWinnerId,
                    onChanged: (value) => setState(() => selectedWinnerId = value),
                  ),
                  RadioListTile<String>(
                    title: const Text('Freelancer'),
                    value: dispute.freelancerId,
                    groupValue: selectedWinnerId,
                    onChanged: (value) => setState(() => selectedWinnerId = value),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(labelText: 'Admin Notes'),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: selectedWinnerId == null
                      ? null
                      : () async {
                          Navigator.pop(context); // Close dialog
                          await _resolveDispute(dispute.id, selectedWinnerId!, notesController.text);
                        },
                  child: const Text('Resolve'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _resolveDispute(String disputeId, String winningPartyId, String notes) async {
    try {
      await _disputeService.resolveArbitration(disputeId, winningPartyId, notes);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dispute resolved successfully.')),
      );
      _refreshDisputes();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error resolving dispute: $e')),
      );
    }
  }
}