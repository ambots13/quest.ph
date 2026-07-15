import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/models/dispute.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/services/dispute_service.dart';

class DisputeSection extends StatefulWidget {
  final Job job;
  final bool isClient;
  final bool isFreelancer;

  const DisputeSection({
    super.key,
    required this.job,
    required this.isClient,
    required this.isFreelancer,
  });

  @override
  State<DisputeSection> createState() => _DisputeSectionState();
}

class _DisputeSectionState extends State<DisputeSection> {
  final DisputeService _disputeService = DisputeService();
  final TextEditingController _offerController = TextEditingController();
  bool _isLoading = false;

  void _triggerDispute() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Raise Dispute?'),
        content: const Text(
            'This will lock the funds and start a 72-hour negotiation period. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Raise Dispute'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await _disputeService.triggerDispute(widget.job.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dispute raised successfully.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error raising dispute: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _makeOffer(String disputeId) async {
    final amountText = _offerController.text;
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0 || amount > widget.job.budget) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid offer amount.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _disputeService.makeOffer(disputeId, amount);
      _offerController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offer sent.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error making offer: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _acceptOffer(String disputeId) async {
    setState(() => _isLoading = true);
    try {
      await _disputeService.acceptOffer(disputeId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offer accepted. Dispute resolved.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accepting offer: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _requestArbitration(String disputeId) async {
    setState(() => _isLoading = true);
    try {
      await _disputeService.requestArbitration(disputeId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Arbitration requested.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error requesting arbitration: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // If dispute status is 'none', show "Raise Dispute" button if eligible
    if (widget.job.disputeStatus == 'none') {
      // Only allow raising dispute if job is funded and user is participant
      if (widget.job.paymentStatus == 'funded' &&
          (widget.isClient || widget.isFreelancer)) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _triggerDispute,
            icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
            label: const Text('Report Issue / Raise Dispute',
                style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    // If dispute exists, listen to stream
    final currentUserUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserUid == null) return const Text('Please log in.');

    return StreamBuilder<Dispute?>(
      stream: _disputeService.getDisputeStream(widget.job.id, currentUserUid, widget.isClient),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error loading dispute: ${snapshot.error}');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final dispute = snapshot.data!;
        return _buildDisputeUI(dispute);
      },
    );
  }

  Widget _buildDisputeUI(Dispute dispute) {
    final theme = Theme.of(context);
    final isResolved = dispute.status == DisputeStatus.resolved;
    final isArbitration = dispute.status == DisputeStatus.arbitration;
    final currentUserUid = FirebaseAuth.instance.currentUser?.uid;

    Color statusColor = Colors.orange;
    String statusText = 'Dispute in Progress';
    if (isResolved) {
      statusColor = Colors.green;
      statusText = 'Dispute Resolved';
    } else if (isArbitration) {
      statusColor = Colors.red;
      statusText = 'Under Arbitration';
    }

    return Card(
      color: statusColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: statusColor)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.gavel, color: statusColor),
                const SizedBox(width: 8),
                Text(statusText,
                    style: theme.textTheme.titleMedium?.copyWith(
                        color: statusColor, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            if (!isResolved && !isArbitration) ...[
              _buildTimer(dispute.negotiationExpiry),
              const SizedBox(height: 16),
              const Text('Negotiation: Make an offer to settle.',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildOffersList(dispute, currentUserUid),
              const SizedBox(height: 16),
              _buildOfferInput(dispute, currentUserUid),
            ],
            if (isArbitration)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text(
                    'Admins are reviewing this case. A decision will be made shortly.'),
              ),
            if (isResolved)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                    'Outcome: ${dispute.resolution?.type}. Awarded to: ${dispute.resolution?.outcome['awardedTo'] ?? 'Unknown'}'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimer(DateTime expiry) {
    // A simple timer display. For real-time ticking, we'd need a Timer.periodic in initState.
    // For MVP, just displaying the time left or "Expired" is okay, or use a stream.
    // We'll calculate diff.
    final diff = expiry.difference(DateTime.now());
    if (diff.isNegative) {
      return const Text('Negotiation period expired.',
          style: TextStyle(color: Colors.red));
    }
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return Text('Time left: $hours h $minutes m',
        style: const TextStyle(fontWeight: FontWeight.bold));
  }

  Widget _buildOffersList(Dispute dispute, String? currentUserUid) {
    if (dispute.offers.isEmpty) {
      return const Text('No offers made yet.');
    }
    final lastOffer = dispute.offers.last;
    final isMyOffer = lastOffer.madeBy == currentUserUid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
            'Last Offer: \$${lastOffer.amount.toStringAsFixed(2)} by ${isMyOffer ? 'You' : 'Other Party'}'),
        if (!isMyOffer)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: FilledButton(
              onPressed: _isLoading ? null : () => _acceptOffer(dispute.id),
              child: const Text('Accept Offer'),
            ),
          ),
      ],
    );
  }

  Widget _buildOfferInput(Dispute dispute, String? currentUserUid) {
    // Check if arbitration can be requested (expired)
    final isExpired = DateTime.now().isAfter(dispute.negotiationExpiry);
    if (isExpired) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isLoading ? null : () => _requestArbitration(dispute.id),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Request Admin Arbitration',
              style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _offerController,
            decoration: const InputDecoration(
              labelText: 'Offer Amount',
              prefixText: '\$',
              border: OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: _isLoading ? null : () => _makeOffer(dispute.id),
          icon: const Icon(Icons.send),
          tooltip: 'Send Offer',
        ),
      ],
    );
  }
}
