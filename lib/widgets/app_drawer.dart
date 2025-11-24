import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';
import '../screens/auth_screen.dart';
import '../screens/profile_screen.dart';

class AppDrawer extends StatefulWidget {
  final AuthService authService;

  const AppDrawer({super.key, required this.authService});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.authService,
      builder: (context, child) {
        return Drawer(
      child: Column(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.yellow, AppColors.blue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.person,
                        size: 30,
                        color: AppColors.blue,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      widget.authService.isLoggedIn 
                          ? widget.authService.userName ?? 'Usuario'
                          : 'Invitado',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      widget.authService.isLoggedIn 
                          ? widget.authService.userEmail ?? ''
                          : 'Inicia sesión para más funciones',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (!widget.authService.isLoggedIn) ...[
                  ListTile(
                    leading: Icon(Icons.login, color: AppColors.blue),
                    title: Text('Iniciar Sesión'),
                    onTap: () async {
                      Navigator.pop(context);
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => AuthScreen(authService: widget.authService),
                        ),
                      );
                    },
                  ),
                ] else ...[
                  ListTile(
                    leading: Icon(Icons.edit, color: AppColors.blue),
                    title: Text('Editar Nombre'),
                    onTap: () {
                      Navigator.pop(context);
                      _showEditNameDialog(context, widget.authService);
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.dark_mode, color: AppColors.blue),
                    title: Text('Modo Oscuro'),
                    trailing: Switch(
                      value: false,
                      onChanged: (value) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Función disponible próximamente'),
                            backgroundColor: AppColors.blue,
                          ),
                        );
                      },
                      activeColor: AppColors.blue,
                    ),
                    onTap: () {},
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
          ),
        ],
      ),
        );
      },
    );
  }

  void _showEditNameDialog(BuildContext context, AuthService authService) {
    final nameController = TextEditingController(
      text: authService.userName ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Editar Nombre'),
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
                authService.updateUserName(nameController.text.trim());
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
}