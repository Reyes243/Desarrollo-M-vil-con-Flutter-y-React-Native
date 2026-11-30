import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../data/game_data.dart';

class AuthScreen extends StatefulWidget {
  final Function(UserProfile) onLoginSuccess;
  final VoidCallback onExploreAsGuest;
  final Function(String) onShowSnackBar;

  const AuthScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onExploreAsGuest,
    required this.onShowSnackBar,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _gamertagController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _gamertagController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final email = _usernameController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      widget.onShowSnackBar('Escribe tu correo y contraseña.');
      return;
    }

    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final profile = getInitialUser();
      final name = email.split('@').first;
      profile.name = name.isNotEmpty ? name : 'Alex Rider';
      profile.gamertag = '@$name';
      widget.onShowSnackBar('¡Bienvenido de nuevo, ${profile.name}!');
      widget.onLoginSuccess(profile);
    });
  }

  void _handleRegister() {
    final tag = _gamertagController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (tag.isEmpty || email.isEmpty || password.isEmpty) {
      widget.onShowSnackBar('Completa tu gamertag, correo y contraseña.');
      return;
    }

    if (password.length < 6) {
      widget.onShowSnackBar('La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final profile = getInitialUser();
      profile.name = tag;
      profile.gamertag = tag.startsWith('@') ? tag : '@$tag';
      widget.onShowSnackBar('¡Cuenta creada correctamente! +500 XP desbloqueados.');
      widget.onLoginSuccess(profile);
    });
  }

  void _handleSocialLogin(String provider) {
    widget.onShowSnackBar('Conectando con $provider...');
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final profile = getInitialUser();
      profile.name = 'Gamer $provider';
      profile.gamertag = '@gamer_${provider.toLowerCase()}';
      widget.onShowSnackBar('¡Sesión iniciada con $provider!');
      widget.onLoginSuccess(profile);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameZoneColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: _isLogin ? _buildLoginView() : _buildRegisterView(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginView() {
    return Column(
      children: [
        // Brand logo
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: GameZoneColors.surfaceContainer,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: GameZoneColors.primaryContainer.withOpacity(0.4),
            ),
            boxShadow: [
              BoxShadow(
                color: GameZoneColors.primaryContainer.withOpacity(0.3),
                blurRadius: 20,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.videogame_asset,
                size: 40,
                color: GameZoneColors.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: GameZoneColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.sports_esports,
                color: GameZoneColors.primary,
                size: 16,
              ),
              SizedBox(width: 4),
              Text(
                'NEXT-GEN GAMING',
                style: TextStyle(
                  color: GameZoneColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text('GameZone', style: Theme.of(context).textTheme.headlineLarge),
        const Text(
          'Tu tienda de videojuegos definitiva y biblioteca digital',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: GameZoneColors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 24),

        // Form Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: GameZoneColors.surfaceContainer,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: GameZoneColors.surfaceContainerHigh),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Correo electrónico',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _usernameController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.alternate_email,
                    color: GameZoneColors.outline,
                    size: 20,
                  ),
                  hintText: 'alex@gamezone.com',
                  filled: true,
                  fillColor: GameZoneColors.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              const Text(
                'Contraseña',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.lock,
                    color: GameZoneColors.outline,
                    size: 20,
                  ),
                  hintText: '••••••••',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: GameZoneColors.outline,
                      size: 20,
                    ),
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                  ),
                  filled: true,
                  fillColor: GameZoneColors.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Switch(
                        value: _rememberMe,
                        activeColor: Colors.white,
                        activeTrackColor: GameZoneColors.primaryContainer,
                        onChanged: (val) => setState(() => _rememberMe = val),
                      ),
                      const Text(
                        'Recordar sesión',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  const Text(
                    '256-bit SSL',
                    style: TextStyle(
                      color: GameZoneColors.outline,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GameZoneColors.primaryContainer,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _handleLogin,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text(
                    'Iniciar sesión',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              const SizedBox(height: 16),

              const Center(
                child: Text(
                  'O CONTINÚA CON',
                  style: TextStyle(
                    color: GameZoneColors.outline,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: _isLoading
                          ? null
                          : () => _handleSocialLogin('Google'),
                      child: const Text(
                        'Google',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: _isLoading
                          ? null
                          : () => _handleSocialLogin('Facebook'),
                      child: const Text(
                        'Facebook',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: _isLoading
                          ? null
                          : () => _handleSocialLogin('GitHub'),
                      child: const Text(
                        'GitHub',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Explorer mode
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onExploreAsGuest,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: GameZoneColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.rocket_launch, color: GameZoneColors.tertiary),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Modo Explorador',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Accede como invitado sin registrarte',
                        style: TextStyle(
                          color: GameZoneColors.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: GameZoneColors.outline),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        TextButton(
          onPressed: () => setState(() => _isLogin = false),
          child: const Text(
            '¿No tienes cuenta? Registrarse',
            style: TextStyle(color: GameZoneColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterView() {
    return Column(
      children: [
        const Icon(
          Icons.sports_esports,
          color: GameZoneColors.primary,
          size: 48,
        ),
        const SizedBox(height: 8),
        Text('Crear Cuenta', style: Theme.of(context).textTheme.headlineLarge),
        const Text(
          'Únete a la comunidad definitiva de gamers en GameZone',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: GameZoneColors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: GameZoneColors.secondaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            '+500 XP INICIALES GRATIS',
            style: TextStyle(
              color: GameZoneColors.secondary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),

        TextField(
          controller: _gamertagController,
          decoration: InputDecoration(
            labelText: 'Gamertag',
            prefixIcon: const Icon(Icons.badge, color: GameZoneColors.outline),
            filled: true,
            fillColor: GameZoneColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Correo electrónico',
            prefixIcon: const Icon(Icons.mail, color: GameZoneColors.outline),
            filled: true,
            fillColor: GameZoneColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Contraseña',
            prefixIcon: const Icon(Icons.lock, color: GameZoneColors.outline),
            filled: true,
            fillColor: GameZoneColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),

        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: GameZoneColors.primaryContainer,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: _handleRegister,
            child: const Text(
              'Crear cuenta gratis',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        const SizedBox(height: 16),

        TextButton(
          onPressed: () => setState(() => _isLogin = true),
          child: const Text(
            '¿Ya tienes cuenta? Iniciar sesión',
            style: TextStyle(color: GameZoneColors.primary),
          ),
        ),
      ],
    );
  }
}
