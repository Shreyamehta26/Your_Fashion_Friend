import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hi/storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class SignupPage extends StatefulWidget {
  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final StorageService _storageService = StorageService();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  File? _selectedImage;
  bool _isLoading = false;
  bool _otpSent = false;
  String _verificationId = '';
  int _resendToken = 0;

  // ✅ Image pick function
  Future<void> _pickImage() async {
    try {
      final File? imageFile = await _storageService.pickImage(
        ImageSource.gallery,
      );
      if (imageFile != null) {
        setState(() {
          _selectedImage = imageFile;
        });
      }
    } catch (e) {
      _showSnackBar('Error picking image: ${e.toString()}');
    }
  }

  // ✅ Send OTP Function
  Future<void> _sendOTP() async {
    String phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      _showSnackBar('Please enter phone number');
      return;
    }

    // Format phone number for Twilio (ensure +91 format for India)
    String formattedPhone = phone;
    if (!phone.startsWith('+')) {
      formattedPhone = '+91$phone'; // Default to India code
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('📱 Sending OTP to: $formattedPhone');

      // Firebase Phone Auth with Twilio
      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieval or instant verification
          print('✅ Auto verification completed');
          await _verifyOTP(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          print('❌ Verification failed: ${e.message}');
          _showSnackBar('OTP sending failed: ${e.message}');
          setState(() {
            _isLoading = false;
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          print('✅ OTP sent successfully');
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken ?? 0;
            _otpSent = true;
            _isLoading = false;
          });
          _showSnackBar('OTP sent to $formattedPhone');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('⏰ Code auto retrieval timeout');
        },
        timeout: Duration(seconds: 60),
      );
    } catch (e) {
      print('❌ OTP sending error: $e');
      _showSnackBar('OTP sending failed: ${e.toString()}');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ✅ Verify OTP Function
  Future<void> _verifyOTP([PhoneAuthCredential? credential]) async {
    String otp = _otpController.text.trim();

    if (!_otpSent && credential == null) {
      _showSnackBar('Please send OTP first');
      return;
    }

    if (credential == null && otp.isEmpty) {
      _showSnackBar('Please enter OTP');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      PhoneAuthCredential phoneCredential =
          credential ??
          PhoneAuthProvider.credential(
            verificationId: _verificationId,
            smsCode: otp,
          );

      // Verify OTP
      UserCredential userCredential = await _auth.signInWithCredential(
        phoneCredential,
      );
      print('✅ OTP verified successfully: ${userCredential.user!.uid}');

      // Proceed with email signup after OTP verification
      await _completeSignup();
    } catch (e) {
      print('❌ OTP verification failed: $e');
      _showSnackBar('OTP verification failed: ${e.toString()}');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ✅ Complete Signup after OTP Verification
  Future<void> _completeSignup() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String name = _nameController.text.trim();

    try {
      // Get current user (OTP verified user)
      User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // ✅ Step 1: Link email and password with phone account
      AuthCredential emailCredential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await currentUser.linkWithCredential(emailCredential);
      print('✅ Email linked with phone account');

      // ✅ Step 2: Update user profile
      await currentUser.updateDisplayName(name);
      print('✅ User profile updated with name: $name');

      // ✅ Step 3: Upload image if selected
      if (_selectedImage != null) {
        String imageUrl = await _storageService.uploadImage(
          _selectedImage!,
          currentUser.uid,
          'profile_images',
        );
        await currentUser.updatePhotoURL(imageUrl);
        print('✅ Profile image uploaded');
      }

      // ✅ Success
      print('🎉 Signup completed successfully!');
      _showSnackBar('Account created successfully! Welcome $name');

      // Navigate to home screen
      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
    } catch (e) {
      print('❌ Signup completion error: $e');
      _showSnackBar('Signup failed: ${e.toString()}');

      // If linking fails, create new email account
      await _createNewUserWithEmail();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ✅ Fallback: Create new user with email if linking fails
  Future<void> _createNewUserWithEmail() async {
    try {
      String email = _emailController.text.trim();
      String password = _passwordController.text.trim();
      String name = _nameController.text.trim();

      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      await userCredential.user!.updateDisplayName(name);

      if (_selectedImage != null) {
        String imageUrl = await _storageService.uploadImage(
          _selectedImage!,
          userCredential.user!.uid,
          'profile_images',
        );
        await userCredential.user!.updatePhotoURL(imageUrl);
      }

      _showSnackBar('Account created successfully!');
    } catch (e) {
      print('❌ Email signup also failed: $e');
      rethrow;
    }
  }

  // ✅ Resend OTP
  Future<void> _resendOTP() async {
    String phone = _phoneController.text.trim();
    String formattedPhone = phone.startsWith('+') ? phone : '+91$phone';

    setState(() {
      _isLoading = true;
    });

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _verifyOTP(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          _showSnackBar('Resend failed: ${e.message}');
          setState(() {
            _isLoading = false;
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken ?? 0;
            _isLoading = false;
          });
          _showSnackBar('OTP resent successfully');
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
        forceResendingToken: _resendToken,
        timeout: Duration(seconds: 60),
      );
    } catch (e) {
      _showSnackBar('Resend failed: ${e.toString()}');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sign Up with OTP'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Profile Image
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[300],
                backgroundImage:
                    _selectedImage != null ? FileImage(_selectedImage!) : null,
                child:
                    _selectedImage == null
                        ? Icon(
                          Icons.camera_alt,
                          size: 40,
                          color: Colors.grey[600],
                        )
                        : null,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Tap to add profile photo',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 20),

            // Name Field
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            SizedBox(height: 15),

            // Email Field
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 15),

            // Password Field
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            SizedBox(height: 15),

            // Phone Field
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Phone Number (with country code)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
                hintText: '+91XXXXXXXXXX',
              ),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 15),

            // OTP Field (only show after OTP sent)
            if (_otpSent) ...[
              TextField(
                controller: _otpController,
                decoration: InputDecoration(
                  labelText: 'Enter OTP',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.sms),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _resendOTP,
                      child: Text('Resend OTP'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
            ],

            // Send OTP / Verify OTP Button
            ElevatedButton(
              onPressed: _isLoading ? null : (_otpSent ? _verifyOTP : _sendOTP),
              child:
                  _isLoading
                      ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : Text(_otpSent ? 'Verify OTP & Sign Up' : 'Send OTP'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _otpSent ? Colors.green : Colors.blue,
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
