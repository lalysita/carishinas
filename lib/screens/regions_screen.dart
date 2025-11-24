import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../data/dummy_data.dart';
import '../widgets/recipe_card.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';

class RegionsScreen extends StatefulWidget {
  final Function(Recipe) onToggleFavorite;
  final bool Function(Recipe) isFavorite;
  final AuthService authService;

  const RegionsScreen({
    super.key,
    required this.onToggleFavorite,
    required this.isFavorite,
    required this.authService,
  });

  @override
  State<RegionsScreen> createState() => _RegionsScreenState();
}

class _RegionsScreenState extends State<RegionsScreen> {

  List<Recipe> get costaRecipes => DUMMY_RECIPES.take(4).toList();
  List<Recipe> get sierraRecipes => DUMMY_RECIPES.skip(4).take(5).toList();
  List<Recipe> get amazoniaRecipes => DUMMY_RECIPES.skip(9).take(4).toList();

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
                      widget.authService.isLoggedIn ? AuthService.avatars[widget.authService.avatarIndex] : '🍽️',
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
                            widget.authService.isLoggedIn ? widget.authService.userName ?? 'Usuario' : 'Invitado',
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
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => AuthScreen(authService: widget.authService),
                  ),
                );
                if (result == true) {
                  setState(() {});
                }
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
    final nameController = TextEditingController(text: widget.authService.userName ?? '');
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
                widget.authService.updateUserName(nameController.text.trim());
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
                    color: widget.authService.avatarIndex == index ? AppColors.blue : Colors.grey,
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
      appBar: AppBar(
        title: const Text('Regiones del Ecuador'),
      ),
      drawer: _buildDrawer(context),
      body: widget.authService.isLoggedIn ? _buildRegionsContent() : _buildLockedContent(),
    );
  }

  Widget _buildLockedContent() {
    return Container(
      padding: const EdgeInsets.all(32.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 80, color: AppColors.red.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              'Contenido Bloqueado',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.blue,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Inicia sesión para explorar las recetas por regiones del Ecuador.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              child: const Text('Iniciar Sesión'),
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => AuthScreen(authService: widget.authService),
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

  Widget _buildRegionsContent() {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: AppColors.surface,
            child: TabBar(
              labelColor: AppColors.blue,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.blue,
              tabs: const [
                Tab(icon: Icon(Icons.waves), text: 'Costa'),
                Tab(icon: Icon(Icons.landscape), text: 'Sierra'),
                Tab(icon: Icon(Icons.forest), text: 'Amazonía'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildRecipesList(costaRecipes, 'Costa'),
                _buildRecipesList(sierraRecipes, 'Sierra'),
                _buildRecipesList(amazoniaRecipes, 'Amazonía'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipesList(List<Recipe> recipes, String region) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: recipes.length,
      itemBuilder: (ctx, index) {
        final recipe = recipes[index];
        return RecipeCard(
          recipe: recipe,
          onToggleFavorite: widget.onToggleFavorite,
          isFavorite: widget.isFavorite(recipe),
          authService: widget.authService,
        );
      },
    );
  }
}