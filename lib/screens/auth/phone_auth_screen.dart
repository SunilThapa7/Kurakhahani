import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../utils/validators.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _otpController = TextEditingController();

  String? _verificationId;
  bool _codeSent = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Phone Verification')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_codeSent) _buildPhoneForm(auth) else _buildOtpForm(auth),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneForm(AuthProvider auth) {
    return Form(
      key: _phoneFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            label: 'Full Name',
            controller: _nameController,
            prefixIcon: Icons.person_outline,
            validator: Validators.validateName,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Phone Number',
            hint: '+97798XXXXXXXX',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone,
            validator: Validators.validatePhone,
          ),
          const SizedBox(height: 24),
          if (auth.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(auth.errorMessage!, style: TextStyle(color: Colors.red[700])),
            ),
          CustomButton(
            text: 'Send Code',
            isLoading: auth.isLoading,
            onPressed: () async {
              if (_phoneFormKey.currentState!.validate()) {
                await auth.verifyPhoneNumber(
                  phoneNumber: _phoneController.text.trim(),
                  onCodeSent: (verificationId, forceResendToken) {
                    setState(() {
                      _verificationId = verificationId;
                      _codeSent = true;
                    });
                  },
                  onError: (msg) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                  },
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOtpForm(AuthProvider auth) {
    return Form(
      key: _otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('We have sent a verification code to:'),
          const SizedBox(height: 4),
          Text(
            _phoneController.text.trim(),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Enter OTP',
            controller: _otpController,
            keyboardType: TextInputType.number,
            prefixIcon: Icons.verified_outlined,
            validator: (v) => (v == null || v.length < 4) ? 'Enter valid code' : null,
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Verify',
            isLoading: auth.isLoading,
            onPressed: () async {
              if (_otpFormKey.currentState!.validate() && _verificationId != null) {
                final ok = await auth.verifyPhoneOTP(
                  verificationId: _verificationId!,
                  smsCode: _otpController.text.trim(),
                  name: _nameController.text.trim(),
                );
                if (ok && mounted) Navigator.pop(context);
              }
            },
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              setState(() {
                _codeSent = false;
              });
            },
            child: const Text('Change phone number'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _otpController.dispose();
    super.dispose();
  }
}
