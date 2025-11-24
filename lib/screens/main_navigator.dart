import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';
import '../data/dummy_data.dart';
import '../services/auth_service.dart';
import '../widgets/app_drawer.dart';
import 'home_screen.dart';
import 'favorites_screen.dart';
import 'regions_screen.dart';

// --- Widget Principal de Navegación (Fase 3) ---
// Este widget ahora es 'Stateful' para manejar la lista de favoritos

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;
  List<Recipe> _favoriteRecipes = [];
  bool _isLoading = true;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadFavorites(); // Carga los favoritos guardados al iniciar la app
  }

  // Carga los IDs de favoritos desde el dispositivo
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    // Lee la lista de IDs guardada (o una lista vacía si no hay nada)
    final favoriteIds = prefs.getStringList('favoriteRecipeIds') ?? [];

    // Convierte los IDs de vuelta a objetos Recipe completos
    final loadedFavorites =
        DUMMY_RECIPES.where((recipe) {
          return favoriteIds.contains(recipe.id);
        }).toList();

    // Actualiza el estado y quita el 'spinner' de carga
    setState(() {
      _favoriteRecipes = loadedFavorites;
      _isLoading = false;
    });
  }

  // Guarda la lista de favoritos actual en el dispositivo
  Future<void> _saveFavorites(List<Recipe> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    // Convierte la lista de Recetas a una lista de solo IDs (String)
    final favoriteIds = favorites.map((recipe) => recipe.id).toList();
    await prefs.setStringList('favoriteRecipeIds', favoriteIds);
  }

  // Función que se llamará desde HomeScreen, FavoritesScreen y RecipeDetailScreen
  void _toggleFavorite(Recipe recipe) {
    final isExisting = _favoriteRecipes.any((r) => r.id == recipe.id);

    setState(() {
      if (isExisting) {
        // Si ya es favorito, lo quita
        _favoriteRecipes.removeWhere((r) => r.id == recipe.id);
      } else {
        // Si no es favorito, lo añade
        _favoriteRecipes.add(recipe);
      }
    });
    // Guarda la nueva lista en el dispositivo CADA VEZ que se cambia
    _saveFavorites(_favoriteRecipes);
  }

  // Función para saber si una receta es favorita (para el icono del corazón)
  bool _isFavorite(Recipe recipe) {
    return _favoriteRecipes.any((r) => r.id == recipe.id);
  }

  // --- Fin de la Lógica de Estado ---

  //
  // !!!!!!!!!! ESTA ES LA CORRECCIÓN DE TUS ERRORES DE COMPILACIÓN !!!!!!!!!!
  //
  // Tu `_screens` de Fase 1 causaba los errores.
  // Esta versión "cablea" (pasa) todos los parámetros requeridos.
  //
  List<Widget> get _screens => [
    HomeScreen(
      onToggleFavorite: _toggleFavorite,
      isFavorite: _isFavorite,
      authService: _authService,
    ),
    FavoritesScreen(
      favoriteRecipes: _favoriteRecipes,
      onToggleFavorite: _toggleFavorite,
      isFavorite: _isFavorite,
      authService: _authService,
    ),
    RegionsScreen(
      onToggleFavorite: _toggleFavorite,
      isFavorite: _isFavorite,
      authService: _authService,
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(authService: _authService),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).primaryColor,
              ),
            )
          : AnimatedBuilder(
              animation: _authService,
              builder: (context, child) {
                return _screens[_selectedIndex];
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favoritos'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Regiones'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
