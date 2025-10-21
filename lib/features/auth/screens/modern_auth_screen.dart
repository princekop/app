import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:country_picker/country_picker.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

/// 🔥 ULTRA MODERN AUTH SCREEN - Matte Black with Smoky Gradients
class ModernAuthScreen extends ConsumerStatefulWidget {
  const ModernAuthScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ModernAuthScreen> createState() => _ModernAuthScreenState();
}

class _ModernAuthScreenState extends ConsumerState<ModernAuthScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLogin = true;
  bool _obscurePassword = true;
  String _countryCode = '+91'; // Default India
  String _countryFlag = '🇮🇳';
  
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _animController.forward();
    _detectCountry();
  }

  @override
  void dispose() {
    _animController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Auto-detect country from device locale
  void _detectCountry() {
    // You can enhance this with actual location detection
    // For now, using India as default
    setState(() {
      _countryCode = '+91';
      _countryFlag = '🇮🇳';
    });
  }

  void _showCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      countryListTheme: CountryListThemeData(
        backgroundColor: const Color(0xFF0A0A0A),
        textStyle: const TextStyle(color: Colors.white),
        searchTextStyle: const TextStyle(color: Colors.white),
        inputDecoration: InputDecoration(
          hintText: 'Search country',
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0xFF1A1A1A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF00FF88)),
          ),
        ),
      ),
      onSelect: (Country country) {
        setState(() {
          _countryCode = '+${country.phoneCode}';
          _countryFlag = country.flagEmoji;
        });
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final phone = '$_countryCode${_phoneController.text.trim()}';
    final name = _nameController.text.trim();
    final password = _passwordController.text;

    if (_isLogin) {
      final success = await ref.read(authProvider.notifier).login(
        identifier: phone,
        password: password,
      );
      if (success && mounted) {
        context.go('/home');
      }
    } else {
      final success = await ref.read(authProvider.notifier).register(
        phone: phone,
        name: name,
        password: password,
      );
      if (success && mounted) {
        // Show OTP screen
        context.push('/verify-otp?identifier=$phone');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF000000), // Deep black
              Color(0xFF0A0A0A), // Matte black
              Color(0xFF1C1C1C), // Smoky grey
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    
                    // 🔥 LOGO & TITLE
                    _buildHeader(),
                    
                    const SizedBox(height: 60),
                    
                    // Toggle Login/Register
                    _buildToggleButtons(),
                    
                    const SizedBox(height: 40),
                    
                    // Name field (Register only)
                    if (!_isLogin) ...[
                      _buildNameField(),
                      const SizedBox(height: 20),
                    ],
                    
                    // Phone field with country picker
                    _buildPhoneField(),
                    
                    const SizedBox(height: 20),
                    
                    // Password field
                    _buildPasswordField(),
                    
                    const SizedBox(height: 40),
                    
                    // Submit button
                    _buildSubmitButton(authState),
                    
                    const SizedBox(height: 20),
                    
                    // Error message
                    if (authState.error != null)
                      _buildErrorMessage(authState.error!),
                    
                    const SizedBox(height: 40),
                    
                    // Privacy text
                    _buildPrivacyText(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // App icon with glow effect
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF00FF88).withOpacity(0.1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00FF88).withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Icon(
            Icons.chat_bubble_rounded,
            color: Color(0xFF00FF88),
            size: 40,
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Title with underline
        Text(
          'ZINGO',
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 4,
            decoration: TextDecoration.underline,
            decorationColor: const Color(0xFF00FF88),
            decorationThickness: 3,
            shadows: [
              Shadow(
                color: const Color(0xFF00FF88).withOpacity(0.5),
                blurRadius: 20,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        Text(
          'Private. Secure. Encrypted.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.6),
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButtons() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFF00FF88).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildToggleButton('LOGIN', _isLogin, () {
              setState(() => _isLogin = true);
              _animController.forward(from: 0);
            }),
          ),
          Expanded(
            child: _buildToggleButton('REGISTER', !_isLogin, () {
              setState(() => _isLogin = false);
              _animController.forward(from: 0);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String text, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF00FF88) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isActive ? Colors.black : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return Container(
      decoration: _fieldDecoration(),
      child: TextFormField(
        controller: _nameController,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF00FF88)),
          hintText: 'Your Name',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        validator: (value) {
          if (value == null || value.trim().length < 2) {
            return 'Name must be at least 2 characters';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPhoneField() {
    return Container(
      decoration: _fieldDecoration(),
      child: Row(
        children: [
          // Country picker button
          InkWell(
            onTap: _showCountryPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _countryFlag,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _countryCode,
                    style: const TextStyle(
                      color: Color(0xFF00FF88),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Color(0xFF00FF88)),
                ],
              ),
            ),
          ),
          
          // Vertical divider
          Container(
            height: 40,
            width: 1,
            color: const Color(0xFF00FF88).withOpacity(0.3),
          ),
          
          // Phone input
          Expanded(
            child: TextFormField(
              controller: _phoneController,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: 'Phone Number',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              ),
              validator: (value) {
                if (value == null || value.trim().length < 10) {
                  return 'Invalid phone number';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      decoration: _fieldDecoration(),
      child: TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF00FF88)),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Color(0xFF00FF88),
            ),
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
          hintText: 'Password',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        validator: (value) {
          if (value == null || value.length < 6) {
            return 'Password must be at least 6 characters';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSubmitButton(authState) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00FF88), Color(0xFF00CC6A)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00FF88).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: authState.isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: authState.isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.black,
                  strokeWidth: 2,
                ),
              )
            : Text(
                _isLogin ? 'LOGIN' : 'REGISTER',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
      ),
    );
  }

  Widget _buildErrorMessage(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyText() {
    return Text(
      'By continuing, you agree to our Terms of Service\nand Privacy Policy',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Colors.white.withOpacity(0.4),
        fontSize: 12,
        height: 1.5,
      ),
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: const Color(0xFF1A1A1A),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: const Color(0xFF00FF88).withOpacity(0.3),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF00FF88).withOpacity(0.1),
          blurRadius: 10,
          spreadRadius: 1,
        ),
      ],
    );
  }
}
