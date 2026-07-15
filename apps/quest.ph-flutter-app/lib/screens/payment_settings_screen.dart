import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/payment_details.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';

class PaymentSettingsScreen extends StatefulWidget {
  const PaymentSettingsScreen({Key? key}) : super(key: key);

  @override
  _PaymentSettingsScreenState createState() => _PaymentSettingsScreenState();
}

class _PaymentSettingsScreenState extends State<PaymentSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bankCodeController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _holderNameController = TextEditingController();
  final _userProfileService = UserProfileService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() => _isLoading = true);
    final details = await _userProfileService.getPaymentDetails();
    if (details != null) {
      _bankCodeController.text = details.bankCode;
      _accountNumberController.text = details.accountNumber;
      _holderNameController.text = details.holderName;
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveDetails() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final details = PaymentDetails(
        bankCode: _bankCodeController.text,
        accountNumber: _accountNumberController.text,
        holderName: _holderNameController.text,
      );
      await _userProfileService.savePaymentDetails(details);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment details saved successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Settings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _bankCodeController,
                      decoration: const InputDecoration(labelText: 'Bank Code (e.g., BCA, BNI)'),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                    TextFormField(
                      controller: _accountNumberController,
                      decoration: const InputDecoration(labelText: 'Account Number'),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                      keyboardType: TextInputType.number,
                    ),
                    TextFormField(
                      controller: _holderNameController,
                      decoration: const InputDecoration(labelText: 'Account Holder Name'),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _saveDetails,
                      child: const Text('Save Details'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
