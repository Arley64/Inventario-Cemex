import 'package:flutter/material.dart';

class CemexAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? additionalActions;

  const CemexAppBar({
    super.key,
    required this.title,
    this.additionalActions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        // Logo de CEMEX en la esquina superior derecha
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: Image.asset(
            'lib/img/cemex-logo-2023-removebg-preview.png',
            height: 40,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const SizedBox(
                height: 40,
                width: 40,
                child: Icon(Icons.image_not_supported, color: Colors.grey),
              );
            },
          ),
        ),
        // Acciones adicionales si se proporcionan
        if (additionalActions != null) ...additionalActions!,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

