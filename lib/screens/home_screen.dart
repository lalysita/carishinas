import 'package:flutter/material.dart';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import '../models/recipe.dart';
import '../data/dummy_data.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';

// --- Pantalla de Inicio (Home) ---
// Esta es la versión de Fase 3, que recibe el estado de favoritos

class HomeScreen extends StatefulWidget {
  final Function(Recipe) onToggleFavorite;
  final bool Function(Recipe) isFavorite;
  final AuthService authService;

  const HomeScreen({
    super.key,
    required this.onToggleFavorite,
    required this.isFavorite,
    required this.authService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;
  bool _isRolling = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 4).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Lógica de "Receta al Azar" (Fase 2)
  void _goToRandomRecipe(BuildContext context) async {
    if (_isRolling) return;

    setState(() {
      _isRolling = true;
    });

    _animationController.forward().then((_) {
      _animationController.reset();
      setState(() {
        _isRolling = false;
      });

      final random = Random();
      final randomRecipe = DUMMY_RECIPES[random.nextInt(DUMMY_RECIPES.length)];

      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (ctx) => RecipeDetailScreen(
                recipe: randomRecipe,
                onToggleFavorite: widget.onToggleFavorite,
                isFavorite: widget.isFavorite(randomRecipe),
                authService: widget.authService,
              ),
        ),
      );
    });
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.yellow,
                  AppColors.blue,
                  const Color.fromARGB(255, 228, 21, 45),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.authService.isLoggedIn
                          ? AuthService.avatars[widget.authService.avatarIndex]
                          : '🍽️',
                      style: TextStyle(fontSize: 40),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Carishinas',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.authService.isLoggedIn
                                ? widget.authService.userName ?? 'Usuario'
                                : 'Invitado',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!widget.authService.isLoggedIn) ...[
            ListTile(
              leading: Icon(Icons.login, color: AppColors.blue),
              title: Text('Iniciar Sesión'),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (ctx) => AuthScreen(authService: widget.authService),
                  ),
                );
              },
            ),
          ] else ...[
            ListTile(
              leading: Icon(Icons.edit, color: AppColors.blue),
              title: Text('Cambiar Nombre'),
              onTap: () {
                Navigator.pop(context);
                _showEditNameDialog(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.face, color: AppColors.blue),
              title: Text('Cambiar Avatar'),
              onTap: () {
                Navigator.pop(context);
                _showAvatarDialog(context);
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: AppColors.red),
              title: Text('Cerrar Sesión'),
              onTap: () {
                Navigator.pop(context);
                widget.authService.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Sesión cerrada'),
                    backgroundColor: AppColors.red,
                  ),
                );
              },
            ),
          ],
          Divider(),
          ListTile(
            leading: Icon(Icons.info, color: AppColors.blue),
            title: Text('Acerca de'),
            onTap: () {
              Navigator.pop(context);
              showAboutDialog(
                context: context,
                applicationName: 'Carishinas',
                applicationVersion: '1.0.0',
                applicationIcon: Icon(Icons.restaurant, color: AppColors.blue),
                children: [Text('Recetario de comida ecuatoriana')],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context) {
    final nameController = TextEditingController(
      text: widget.authService.userName ?? '',
    );
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Cambiar Nombre'),
            content: TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: 'Tu nombre',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  if (nameController.text.trim().isNotEmpty) {
                    widget.authService.updateUserName(
                      nameController.text.trim(),
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Nombre actualizado'),
                        backgroundColor: AppColors.blue,
                      ),
                    );
                  }
                },
                child: Text('Guardar', style: TextStyle(color: AppColors.blue)),
              ),
            ],
          ),
    );
  }

  void _showAvatarDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Seleccionar Avatar'),
            content: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(AuthService.avatars.length, (index) {
                return GestureDetector(
                  onTap: () {
                    widget.authService.updateAvatar(index);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Avatar actualizado'),
                        backgroundColor: AppColors.blue,
                      ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            widget.authService.avatarIndex == index
                                ? AppColors.blue
                                : Colors.grey,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      AuthService.avatars[index],
                      style: TextStyle(fontSize: 40),
                    ),
                  ),
                );
              }),
            ),
          ),
    );
  }

  Widget _buildFeature(String emoji, String region) {
    return Column(
      children: [
        Text(emoji, style: TextStyle(fontSize: 24)),
        SizedBox(height: 4),
        Text(
          region,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.blue,
          ),
        ),
      ],
    );
  }



  Widget _buildClickableMapPin(String emoji, String city, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: TextStyle(fontSize: 16)),
            SizedBox(width: 4),
            Text(
              city,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCityMap(String cityName) async {
    final url = 'https://www.google.com/maps/place/$cityName';
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo abrir el mapa de $cityName'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // El título tomará el estilo del AppBarTheme en main.dart
        title: const Text('Carishinas'),
      ),
      drawer: _buildDrawer(context),
      // Usamos SingleChildScrollView para evitar errores de layout (overflow)
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- INICIO DE WIDGET PERSONALIZADO (BASADO EN TU IMAGEN) ---
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.yellow, AppColors.blue, AppColors.red],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24.0),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.yellow.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Icono del Dado
                  AnimatedBuilder(
                    animation: _rotationAnimation,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _rotationAnimation.value * 2 * 3.14159,
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('🎲', style: TextStyle(fontSize: 32)),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // 2. Título
                  Text(
                    '¡Descubre Sabores!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // 3. Subtítulo
                  Text(
                    'Explora la gastronomía ecuatoriana',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // 4. Botón "Receta al Azar"
                  Container(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => _goToRandomRecipe(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shuffle, size: 20),
                          SizedBox(width: 8),
                          Text(
                            '¿Probamos Algo Nuevo?',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // --- FIN DE WIDGET PERSONALIZADO ---
            const SizedBox(height: 24),

            // Sección informativa sobre la gastronomía ecuatoriana
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text('🇪🇨', style: TextStyle(fontSize: 32)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Gastronomía Ecuatoriana',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Ecuador es un paraíso gastronómico donde se fusionan sabores ancestrales con ingredientes únicos de sus cuatro regiones. Desde el ceviche costeño hasta el cuy serrano, cada plato cuenta la historia de una cultura rica y diversa que ha conquistado paladares en todo el mundo.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.grey[700],
                    ),
                    textAlign: TextAlign.justify,
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildFeature('🌊', 'Costa'),
                      _buildFeature('🏔️', 'Sierra'),
                      _buildFeature('🌿', 'Oriente'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Sección del mapa de Ecuador
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.blue.withOpacity(0.1), AppColors.yellow.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.blue.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: AppColors.red, size: 28),
                      SizedBox(width: 8),
                      Text(
                        'Descubre Ecuador',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.blue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _openCityMap('Ecuador'),
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.blue.withOpacity(0.3), AppColors.yellow.withOpacity(0.3)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('🗺️', style: TextStyle(fontSize: 48)),
                                    SizedBox(height: 8),
                                    Text(
                                      'ECUADOR',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.blue,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                    Text(
                                      'Toca para explorar',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 30,
                              left: 40,
                              child: _buildClickableMapPin('🌊', 'Guayaquil', () => _openCityMap('Guayaquil, Ecuador')),
                            ),
                            Positioned(
                              top: 40,
                              right: 50,
                              child: _buildClickableMapPin('🏔️', 'Quito', () => _openCityMap('Quito, Ecuador')),
                            ),
                            Positioned(
                              bottom: 60,
                              right: 40,
                              child: _buildClickableMapPin('🌿', 'Puyo', () => _openCityMap('Puyo, Ecuador')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Explora las regiones gastronómicas de Ecuador',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sección de Recetas Populares
            Text(
              'Lo Mejor del Ecuador',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Lista de recetas populares (1 de cada región)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3, // Solo 3 recetas: 1 de cada región
              itemBuilder: (ctx, index) {
                // Seleccionar 1 receta representativa de cada región
                final popularRecipes = [
                  DUMMY_RECIPES[0], // Costa: Encebollado
                  DUMMY_RECIPES[4], // Sierra: Llapingachos
                  DUMMY_RECIPES[9], // Oriente: Maito de Pescado
                ];
                final recipe = popularRecipes[index];

                return RecipeCard(
                  recipe: recipe,
                  onToggleFavorite: widget.onToggleFavorite,
                  isFavorite: widget.isFavorite(recipe),
                  authService: widget.authService,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
