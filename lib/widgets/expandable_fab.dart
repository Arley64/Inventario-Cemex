import 'package:flutter/material.dart';

class ExpandableFAB extends StatefulWidget {
  final VoidCallback? onAgregarProducto;
  final VoidCallback? onVerInventarios;
  final VoidCallback? onRegistrarInventario;

  const ExpandableFAB({
    super.key,
    this.onAgregarProducto,
    this.onVerInventarios,
    this.onRegistrarInventario,
  });

  @override
  State<ExpandableFAB> createState() => _ExpandableFABState();
}

class _ExpandableFABState extends State<ExpandableFAB>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _rotateAnimation = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_isExpanded) ...[
          // Botón: Ver inventarios realizados
          _buildExpandedButton(
            icon: Icons.history,
            label: 'Ver inventarios realizados',
            onTap: () {
              _toggleExpansion();
              widget.onVerInventarios?.call();
            },
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          // Botón: Registrar inventario actual
          _buildExpandedButton(
            icon: Icons.add_circle_outline,
            label: 'Registrar inventario actual',
            onTap: () {
              _toggleExpansion();
              widget.onRegistrarInventario?.call();
            },
            color: Colors.green,
          ),
          const SizedBox(height: 12),
          // Botón: Agregar producto
          _buildExpandedButton(
            icon: Icons.add,
            label: 'Agregar producto',
            onTap: () {
              _toggleExpansion();
              widget.onAgregarProducto?.call();
            },
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
        ],
        // Botón principal
        FloatingActionButton(
          onPressed: _toggleExpansion,
          child: RotationTransition(
            turns: _rotateAnimation,
            child: Icon(_isExpanded ? Icons.close : Icons.add),
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        FloatingActionButton(
          mini: true,
          backgroundColor: color,
          onPressed: onTap,
          child: Icon(icon, color: Colors.white),
        ),
      ],
    );
  }
}

