import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool isLogin = true;
  String email = '';
  String password = '';
  String selectedRole = 'User';
  bool _isPasswordVisible = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isTelugu = languageProvider.locale.languageCode == 'te';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1A237E).withOpacity(0.95),
              const Color(0xFF0D47A1).withOpacity(0.95),
              const Color(0xFF01579B).withOpacity(0.95),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom Back Button
              Align(
                alignment: Alignment.topLeft,
                child: Container(
                  margin: const EdgeInsets.only(top: 16, left: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        
                        // Animated Logo
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: ScaleTransition(
                            scale: _fadeAnimation,
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white,
                                    Colors.blue.shade50,
                                  ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 30,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          const Color(0xFF1976D2),
                                          const Color(0xFF42A5F5),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.health_and_safety,
                                    size: 50,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Animated Title
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFF1976D2),
                                    const Color(0xFF42A5F5),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1976D2).withOpacity(0.3),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Text(
                                isLogin 
                                    ? (isTelugu ? 'తిరిగి స్వాగతం!' : 'Welcome Back!')
                                    : (isTelugu ? 'ఈ రోజు చేరండి!' : 'Join Us Today!'),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 10),
                        
                        // Subtitle
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Text(
                            isLogin 
                                ? (isTelugu 
                                    ? 'ఆరోగ్య సేవలను యాక్సెస్ చేయడానికి సైన్ ఇన్ చేయండి'
                                    : 'Sign in to access healthcare services')
                                : (isTelugu 
                                    ? 'ప్రారంభించడానికి మీ ఖాతాను సృష్టించండి'
                                    : 'Create your account to get started'),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                        
                        // Form Card
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.98),
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    // Email Field
                                    TextFormField(
                                      key: const ValueKey('email'),
                                      decoration: InputDecoration(
                                        labelText: isTelugu ? 'ఇమెయిల్ చిరునామా' : 'Email Address',
                                        hintText: isTelugu ? 'ఉదాహరణ@హాస్పిటల్.కామ్' : 'example@hospital.com',
                                        prefixIcon: Container(
                                          margin: const EdgeInsets.all(12),
                                          child: const Icon(
                                            Icons.email_outlined,
                                            color: Color(0xFF1976D2),
                                            size: 22,
                                          ),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: BorderSide.none,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade200,
                                            width: 1,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF1976D2),
                                            width: 2,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                      ),
                                      keyboardType: TextInputType.emailAddress,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return isTelugu 
                                              ? 'దయచేసి మీ ఇమెయిల్ నమోదు చేయండి'
                                              : 'Please enter your email';
                                        }
                                        if (!value.contains('@')) {
                                          return isTelugu 
                                              ? 'దయచేసి చెల్లుబాటు అయ్యే ఇమెయిల్ నమోదు చేయండి'
                                              : 'Please enter a valid email';
                                        }
                                        return null;
                                      },
                                      onSaved: (value) {
                                        email = value!.trim();
                                      },
                                    ),
                                    
                                    const SizedBox(height: 20),
                                    
                                    // Password Field
                                    TextFormField(
                                      key: const ValueKey('password'),
                                      obscureText: !_isPasswordVisible,
                                      decoration: InputDecoration(
                                        labelText: isTelugu ? 'పాస్వర్డ్' : 'Password',
                                        hintText: isTelugu ? 'మీ పాస్వర్డ్ నమోదు చేయండి' : 'Enter your password',
                                        prefixIcon: Container(
                                          margin: const EdgeInsets.all(12),
                                          child: const Icon(
                                            Icons.lock_outline,
                                            color: Color(0xFF1976D2),
                                            size: 22,
                                          ),
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _isPasswordVisible 
                                                ? Icons.visibility_off 
                                                : Icons.visibility,
                                            color: Colors.grey[600],
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _isPasswordVisible = !_isPasswordVisible;
                                            });
                                          },
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: BorderSide.none,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade200,
                                            width: 1,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF1976D2),
                                            width: 2,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return isTelugu 
                                              ? 'దయచేసి మీ పాస్వర్డ్ నమోదు చేయండి'
                                              : 'Please enter your password';
                                        }
                                        if (value.length < 6) {
                                          return isTelugu 
                                              ? 'పాస్వర్డ్ కనీసం 6 అక్షరాలు ఉండాలి'
                                              : 'Password must be at least 6 characters';
                                        }
                                        return null;
                                      },
                                      onSaved: (value) {
                                        password = value!.trim();
                                      },
                                    ),
                                    
                                    const SizedBox(height: 20),
                                    
                                    // Role Dropdown (Only visible in Sign Up)
                                    if (!isLogin)
                                      DropdownButtonFormField<String>(
                                        value: selectedRole,
                                        decoration: InputDecoration(
                                          labelText: isTelugu ? 'పాత్రను ఎంచుకోండి' : 'Select Role',
                                          prefixIcon: Container(
                                            margin: const EdgeInsets.all(12),
                                            child: const Icon(
                                              Icons.person_outline,
                                              color: Color(0xFF1976D2),
                                              size: 22,
                                            ),
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            borderSide: BorderSide.none,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            borderSide: BorderSide(
                                              color: Colors.grey.shade200,
                                              width: 1,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            borderSide: const BorderSide(
                                              color: Color(0xFF1976D2),
                                              width: 2,
                                            ),
                                          ),
                                          filled: true,
                                          fillColor: Colors.grey.shade50,
                                        ),
                                        items: [
                                          DropdownMenuItem(
                                            value: 'User',
                                            child: Text(isTelugu ? '👤 సాధారణ వినియోగదారు' : '👤 General User'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'Hospital Employee',
                                            child: Text(isTelugu ? '🏥 ఆసుపత్రి ఉద్యోగి' : '🏥 Hospital Employee'),
                                          ),
                                        ],
                                        onChanged: (value) {
                                          setState(() {
                                            selectedRole = value!;
                                          });
                                        },
                                      ),
                                    
                                    const SizedBox(height: 30),
                                    
                                    // Submit Button
                                    Container(
                                      width: double.infinity,
                                      height: 55,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          if (_formKey.currentState!.validate()) {
                                            _formKey.currentState!.save();
                                            
                                            if (isLogin) {
                                              await authProvider.login(email, password, context);
                                            } else {
                                              await authProvider.signUp(email, password, selectedRole, context);
                                            }
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF1976D2),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          textStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        child: Text(
                                          isLogin 
                                              ? (isTelugu ? 'సైన్ ఇన్' : 'Sign In')
                                              : (isTelugu ? 'ఖాతా సృష్టించండి' : 'Create Account'),
                                        ),
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 20),
                                    
                                    // Switch Login/Signup
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          isLogin 
                                              ? (isTelugu ? "ఖాతా లేదా? " : "Don't have an account? ")
                                              : (isTelugu ? "ఇప్పటికే ఖాతా ఉందా? " : "Already have an account? "),
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            setState(() {
                                              isLogin = !isLogin;
                                            });
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            minimumSize: Size.zero,
                                          ),
                                          child: Text(
                                            isLogin 
                                                ? (isTelugu ? 'సైన్ అప్' : 'Sign Up')
                                                : (isTelugu ? 'సైన్ ఇన్' : 'Sign In'),
                                            style: const TextStyle(
                                              color: Color(0xFF1976D2),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Footer Text
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Text(
                            isTelugu 
                                ? 'సురక్షితమైన & ప్రైవేట్ ఆరోగ్య సేవల యాక్సెస్'
                                : 'Secure & Private Healthcare Access',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.6),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}