import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../widgets/recipe_card.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';

// --- Pantalla de Favoritos (Fase 3) ---

class FavoritesScreen extends StatelessWidget {
  final List<Recipe> favoriteRecipes;
  final Function(Recipe) onToggleFavorite;
  final bool Function(Recipe) isFavorite;
  final AuthService? authService;

  // Constructor que recibe el estado desde MainNavigator
  const FavoritesScreen({
    super.key,
    required this.favoriteRecipes, // <-- ARREGLO DEL ERROR
    required this.onToggleFavorite,
    required this.isFavorite,
    this.authService,
  });

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.yellow, AppColors.blue],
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
                      (authService?.isLoggedIn ?? false) ? AuthService.avatars[authService!.avatarIndex] : '🍽️',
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
                            (authService?.isLoggedIn ?? false) ? authService!.userName ?? 'Usuario' : 'Invitado',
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
          if (!(authService?.isLoggedIn ?? false)) ...[
            ListTile(
              leading: Icon(Icons.login, color: AppColors.blue),
              title: Text('Iniciar Sesión'),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => AuthScreen(authService: authService!),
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
                authService!.logout();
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
                children: [
                  Text('Recetario de comida ecuatoriana'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context) {
    final nameController = TextEditingController(text: authService?.userName ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Cambiar Nombre'),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            hintText: 'Tu nombre',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                authService?.updateUserName(nameController.text.trim());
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
      builder: (ctx) => AlertDialog(
        title: Text('Seleccionar Avatar'),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(AuthService.avatars.length, (index) {
            return GestureDetector(
              onTap: () {
                authService?.updateAvatar(index);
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
                    color: (authService?.avatarIndex ?? 0) == index ? AppColors.blue : Colors.grey,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Recetas Favoritas')),
      drawer: _buildDrawer(context),
      // Comprueba si la lista de favoritos está vacía
      body:
          favoriteRecipes.isEmpty
              // --- Si está vacía, muestra un mensaje ---
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 80,
                        color: AppColors.red.withOpacity(0.5),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Aún no tienes favoritos',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Toca el corazón en una receta para guardarla aquí.',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
              // --- Si NO está vacía, muestra la lista ---
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favoriteRecipes.length,
                itemBuilder: (ctx, index) {
                  final recipe = favoriteRecipes[index];
                  // Pasa las funciones a cada tarjeta
                  return RecipeCard(
                    recipe: recipe,
                    onToggleFavorite: onToggleFavorite,
                    isFavorite: isFavorite(recipe), // Llama a la función
                  );
                },
              ),
    );
  }
}
