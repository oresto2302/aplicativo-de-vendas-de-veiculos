import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/favorites_provider.dart';
import '../core/veiculo_model.dart';

class CardItem extends StatelessWidget {
  final Vehicle vehicle;

  const CardItem({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => context.go('/details', extra: vehicle),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 10),
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        clipBehavior: Clip.antiAlias,
        // Removido qualquer uso de vehicle.cardColor para seguir o tema do app
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: vehicle.id,
              child: vehicle.imageUrl.startsWith('assets/')
                  ? Image.asset( // Mantém suporte aos assets iniciais
                vehicle.imageUrl,
                height: 200,
                fit: BoxFit.cover,
              )
                  : Image.network( // Usa rede para fotos do Firebase/ImgBB
                vehicle.imageUrl,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => const SizedBox(
                  height: 200,
                  child: Icon(Icons.broken_image, size: 50),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${vehicle.brand} ${vehicle.model}', // Adicionado a marca para ficar completo
                    style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ano: ${vehicle.year}',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'R\$ ${vehicle.price.toStringAsFixed(2)}',
                    style: textTheme.titleLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Consumer<FavoritesProvider>(
                builder: (context, favoritesProvider, child) {
                  final isFavorite = favoritesProvider.isFavorite(vehicle);
                  return Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red.shade400 : colorScheme.onSurface,
                      ),
                      onPressed: () => favoritesProvider.toggleFavorite(vehicle),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}