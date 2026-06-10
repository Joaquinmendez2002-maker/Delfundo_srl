import 'package:flutter/material.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String _usuario = '';
  String _clave = '';
  bool _obscureText = true;
  bool _isLoading = false;

  // Controladores
  late AnimationController _bgFadeController;
  late AnimationController _logoController;
  late AnimationController _cardController;
  late AnimationController _pulseController;
  late AnimationController _shakeController;
  late AnimationController _bounceController;

  // Animaciones del logo (entra desde la izquierda)
  late Animation<Offset> _logoSlide;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _logoBounce;

  // Animaciones de la card
  late Animation<Offset> _cardSlide;
  late Animation<double> _cardFade;

  // Fondo
  late Animation<double> _bgFade;

  // Pulso botón
  late Animation<double> _pulseAnim;

  // Shake error
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();

    // --- Fondo ---
    _bgFadeController = AnimationController(
        vsync: this, duration: Duration(milliseconds: 1000));
    _bgFade = CurvedAnimation(
        parent: _bgFadeController, curve: Curves.easeIn);

    // --- Logo: entra desde la izquierda ---
    _logoController = AnimationController(
        vsync: this, duration: Duration(milliseconds: 900));

    _logoSlide = Tween<Offset>(
      begin: Offset(-2.5, 0), // empieza muy a la izquierda fuera de pantalla
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _logoController, curve: Curves.easeOutBack));

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Interval(0.0, 0.6)));

    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack));

    // --- Bounce suave del logo al llegar al centro ---
    _bounceController = AnimationController(
        vsync: this, duration: Duration(milliseconds: 600));
    _logoBounce = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.18)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 40),
      TweenSequenceItem(
          tween: Tween(begin: 1.18, end: 0.92)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 30),
      TweenSequenceItem(
          tween: Tween(begin: 0.92, end: 1.0)
              .chain(CurveTween(curve: Curves.elasticOut)),
          weight: 30),
    ]).animate(_bounceController);

    // --- Card: sube desde abajo ---
    _cardController = AnimationController(
        vsync: this, duration: Duration(milliseconds: 800));
    _cardSlide = Tween<Offset>(
      begin: Offset(0, 0.6),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic));
    _cardFade = CurvedAnimation(
        parent: _cardController, curve: Curves.easeIn);

    // --- Pulso botón ---
    _pulseController = AnimationController(
        vsync: this, duration: Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.04).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    // --- Shake error ---
    _shakeController = AnimationController(
        vsync: this, duration: Duration(milliseconds: 500));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn));

    // Secuencia de entrada
    _bgFadeController.forward();

    Future.delayed(Duration(milliseconds: 200), () {
      _logoController.forward().then((_) {
        // Al terminar de entrar, hace el bounce
        _bounceController.forward();
      });
    });

    Future.delayed(Duration(milliseconds: 700), () {
      if (mounted) _cardController.forward();
    });
  }

  @override
  void dispose() {
    _bgFadeController.dispose();
    _logoController.dispose();
    _cardController.dispose();
    _pulseController.dispose();
    _shakeController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(Duration(milliseconds: 1000));
      if (!mounted) return;
      setState(() => _isLoading = false);

      // Transición llamativa: scale + fade
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: Duration(milliseconds: 700),
          pageBuilder: (_, animation, __) => HomeScreen(),
          transitionsBuilder: (_, animation, __, child) {
            final scale = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            );
            final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                  parent: animation, curve: Interval(0.0, 0.8)),
            );
            return FadeTransition(
              opacity: fade,
              child: ScaleTransition(scale: scale, child: child),
            );
          },
        ),
      );
    } else {
      _shakeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo con fade in
          FadeTransition(
            opacity: _bgFade,
            child: Image.asset('assets/login.png', fit: BoxFit.cover),
          ),

          // Degradado
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.75),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Contenido
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  // ══════════════════════════════════
                  // LOGO: entra desde la izquierda
                  // ══════════════════════════════════
                  SlideTransition(
                    position: _logoSlide,
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: AnimatedBuilder(
                          animation: _logoBounce,
                          builder: (_, child) => Transform.scale(
                            scale: _logoBounce.value,
                            child: child,
                          ),
                          child: Image.asset(
                            'assets/login2.png',
                            height: 130,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 28),

                  // ══════════════════════════════════
                  // CARD: sube desde abajo
                  // ══════════════════════════════════
                  SlideTransition(
                    position: _cardSlide,
                    child: FadeTransition(
                      opacity: _cardFade,
                      child: AnimatedBuilder(
                        animation: _shakeAnim,
                        builder: (context, child) {
                          double shake = _shakeAnim.value *
                              12 *
                              (0.5 - (_shakeAnim.value - 0.5).abs());
                          return Transform.translate(
                            offset: Offset(shake, 0),
                            child: child,
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.35),
                                blurRadius: 28,
                                spreadRadius: 2,
                                offset: Offset(0, 10),
                              ),
                              BoxShadow(
                                color: Colors.green.withOpacity(0.2),
                                blurRadius: 35,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Card(
                            color: Colors.white.withOpacity(0.93),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            elevation: 0,
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(28, 30, 28, 28),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    // Título
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.eco,
                                            color: Colors.green[700],
                                            size: 22),
                                        SizedBox(width: 8),
                                        Text(
                                          'Iniciar Sesión',
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green[700],
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Divider(
                                        color: Colors.green[200],
                                        thickness: 1),
                                    SizedBox(height: 20),

                                    // Campo Usuario
                                    _AnimatedField(
                                      delay: 800,
                                      child: TextFormField(
                                        decoration: InputDecoration(
                                          labelText: 'Usuario',
                                          prefixIcon: Icon(
                                              Icons.person_outline,
                                              color: Colors.green[600]),
                                          labelStyle: TextStyle(
                                              color: Colors.grey[600]),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.grey[300]!),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.green[600]!,
                                                width: 2),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.red[400]!),
                                          ),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.red[400]!,
                                                width: 2),
                                          ),
                                          filled: true,
                                          fillColor: Colors.grey[50],
                                        ),
                                        validator: (v) =>
                                            v == null || v.isEmpty
                                                ? 'Ingrese su usuario'
                                                : null,
                                        onChanged: (v) => _usuario = v,
                                      ),
                                    ),
                                    SizedBox(height: 16),

                                    // Campo Contraseña
                                    _AnimatedField(
                                      delay: 1000,
                                      child: TextFormField(
                                        obscureText: _obscureText,
                                        decoration: InputDecoration(
                                          labelText: 'Contraseña',
                                          prefixIcon: Icon(Icons.lock_outline,
                                              color: Colors.green[600]),
                                          suffixIcon: IconButton(
                                            icon: AnimatedSwitcher(
                                              duration: Duration(
                                                  milliseconds: 250),
                                              child: Icon(
                                                _obscureText
                                                    ? Icons.visibility_off
                                                    : Icons.visibility,
                                                key: ValueKey(_obscureText),
                                                color: Colors.grey[500],
                                              ),
                                            ),
                                            onPressed: () => setState(() =>
                                                _obscureText = !_obscureText),
                                          ),
                                          labelStyle: TextStyle(
                                              color: Colors.grey[600]),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.grey[300]!),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.green[600]!,
                                                width: 2),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.red[400]!),
                                          ),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: Colors.red[400]!,
                                                width: 2),
                                          ),
                                          filled: true,
                                          fillColor: Colors.grey[50],
                                        ),
                                        validator: (v) =>
                                            v == null || v.isEmpty
                                                ? 'Ingrese su contraseña'
                                                : null,
                                        onChanged: (v) => _clave = v,
                                      ),
                                    ),
                                    SizedBox(height: 28),

                                    // Botón con pulso
                                    ScaleTransition(
                                      scale: _isLoading
                                          ? AlwaysStoppedAnimation(1.0)
                                          : _pulseAnim,
                                      child: SizedBox(
                                        width: double.infinity,
                                        height: 50,
                                        child: ElevatedButton(
                                          onPressed:
                                              _isLoading ? null : _login,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.green[700],
                                            disabledBackgroundColor:
                                                Colors.green[400],
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            elevation: 5,
                                            shadowColor: Colors.green
                                                .withOpacity(0.6),
                                          ),
                                          child: AnimatedSwitcher(
                                            duration:
                                                Duration(milliseconds: 300),
                                            child: _isLoading
                                                ? SizedBox(
                                                    key: ValueKey('load'),
                                                    width: 24,
                                                    height: 24,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2.5,
                                                    ),
                                                  )
                                                : Row(
                                                    key: ValueKey('btn'),
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(Icons.login,
                                                          color: Colors.white,
                                                          size: 20),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Ingresar',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.white,
                                                          letterSpacing: 0.8,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Footer
                  FadeTransition(
                    opacity: _bgFade,
                    child: Text(
                      '© Delfrutto SRL',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.65),
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Widget auxiliar: campo con entrada animada
// ─────────────────────────────────────────
class _AnimatedField extends StatefulWidget {
  final Widget child;
  final int delay;
  const _AnimatedField({required this.child, required this.delay});

  @override
  __AnimatedFieldState createState() => __AnimatedFieldState();
}

class __AnimatedFieldState extends State<_AnimatedField>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: Duration(milliseconds: 500));
    _slide = Tween<Offset>(begin: Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _fade =
        CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: FadeTransition(opacity: _fade, child: widget.child),
    );
  }
}