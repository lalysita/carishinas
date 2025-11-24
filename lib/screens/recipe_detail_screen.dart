import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/recipe.dart';
import 'auth_screen.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';

// --- Pantalla de Detalle de Receta ---
// Convertido a StatefulWidget para que el botón de ❤️ se actualice al instante

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final Function(Recipe) onToggleFavorite;
  final bool isFavorite;
  final AuthService? authService;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.onToggleFavorite,
    required this.isFavorite,
    this.authService,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late bool _isFavoriteLocal;

  @override
  void initState() {
    super.initState();
    _isFavoriteLocal = widget.isFavorite;
  }

  // Función para abrir YouTube
  void _openYouTube(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo abrir el video'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  // Función local para manejar el 'tap' en el corazón
  void _handleToggleFavorite() {
    // 1. Llama a la función principal (del MainNavigator) para guardar el estado
    widget.onToggleFavorite(widget.recipe);

    // 2. Actualiza el estado local para redibujar el icono AHORA
    setState(() {
      _isFavoriteLocal = !_isFavoriteLocal;
    });

    // 3. (Opcional) Muestra un mensaje de confirmación
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavoriteLocal ? 'Guardado en favoritos.' : 'Quitado de favoritos.',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 300,
                floating: false,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    widget.recipe.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          color: Colors.black.withOpacity(0.8),
                        ),
                      ],
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        widget.recipe.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.yellow.withOpacity(0.4), AppColors.blue.withOpacity(0.4)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.restaurant,
                                size: 80,
                                color: AppColors.blue,
                              ),
                            ),
                          );
                        },
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.4),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      _isFavoriteLocal ? Icons.favorite : Icons.favorite_border,
                      color: _isFavoriteLocal ? AppColors.red : Colors.white,
                    ),
                    onPressed: _handleToggleFavorite,
                  ),
                ],
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabBarDelegate(
                  TabBar(
                    labelColor: AppColors.blue,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: AppColors.blue,
                    tabs: const [
                      Tab(icon: Icon(Icons.list_alt_rounded), text: 'Ingredientes'),
                      Tab(icon: Icon(Icons.format_list_numbered_rounded), text: 'Pasos'),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _buildIngredientsList(widget.recipe.ingredients),
              (widget.authService?.isLoggedIn ?? false) 
                  ? _buildStepsList(widget.recipe.steps) 
                  : _buildBlockedSteps(context),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets Internos (helpers) ---

  // Widget para la lista de ingredientes
  Widget _buildIngredientsList(List<String> ingredients) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ingredients.length,
      itemBuilder: (ctx, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.blue),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ingredients[index],
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget para el contenido bloqueado (Mockup)
  Widget _buildBlockedSteps(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'Contenido Bloqueado',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Necesitas iniciar sesión para ver los pasos completos de esta Carishina.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              child: const Text('Iniciar Sesión'),
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => AuthScreen(authService: widget.authService!),
                  ),
                );
                if (result == true) {
                  setState(() {});
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget para mostrar los pasos cuando está logueado
  Widget _buildStepsList(List<String> steps) {
    return Column(
      children: [
        // Botón de YouTube al inicio de los pasos
        if (widget.recipe.youtubeUrl != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => _openYouTube(widget.recipe.youtubeUrl!),
              icon: Icon(Icons.play_arrow, color: Colors.white),
              label: Text('Ver Video Tutorial'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        // Lista de pasos
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: steps.length,
            itemBuilder: (ctx, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        steps[index],
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverTabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
