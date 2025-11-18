import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/server_entity.dart';
import '../providers/server_providers.dart';
import '../providers/content_providers.dart';
import '../screens/servers/server_form_screen.dart';

class ServerCard extends ConsumerWidget {
  final ServerEntity server;

  const ServerCard({super.key, required this.server});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(serverStatsProvider(server.id!));

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        server.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: server.status == 'online'
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            server.status == 'online' ? 'Online' : 'Offline',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'test',
                      child: Row(
                        children: [
                          Icon(Icons.network_check, size: 20),
                          SizedBox(width: 8),
                          Text('Testar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'sync',
                      child: Row(
                        children: [
                          Icon(Icons.sync, size: 20),
                          SizedBox(width: 8),
                          Text('Sincronizar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Excluir', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) async {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ServerFormScreen(server: server),
                        ),
                      );
                    } else if (value == 'test') {
                      final testNotifier = ref.read(testServerProvider.notifier);
                      await testNotifier.testServer(server);
                      ref.invalidate(serverListProvider);
                      if (context.mounted) {
                        final testState = ref.read(testServerProvider);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              testState.value == true
                                  ? 'Servidor online!'
                                  : 'Servidor offline ou credenciais inválidas',
                            ),
                          ),
                        );
                      }
                    } else if (value == 'sync') {
                      if (server.id != null) {
                        final syncNotifier = ref.read(syncServerProvider.notifier);
                        await syncNotifier.syncServer(server.id!);
                        ref.invalidate(serverListProvider);
                        ref.invalidate(serverStatsProvider(server.id!));
                        if (context.mounted) {
                          final syncState = ref.read(syncServerProvider);
                          if (syncState.hasError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erro ao sincronizar: ${syncState.error}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sincronização concluída!'),
                              ),
                            );
                          }
                        }
                      }
                    } else if (value == 'delete') {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Confirmar exclusão'),
                          content: Text('Deseja realmente excluir o servidor "${server.name}"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text('Excluir'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true && server.id != null) {
                        final repository = ref.read(serverRepositoryProvider);
                        await repository.deleteServer(server.id!);
                        ref.invalidate(serverListProvider);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Servidor excluído')),
                          );
                        }
                      }
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            statsAsync.when(
              data: (stats) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(
                    icon: Icons.live_tv,
                    label: 'Canais',
                    value: stats['liveStreams'] ?? 0,
                  ),
                  _StatItem(
                    icon: Icons.movie,
                    label: 'Filmes',
                    value: stats['vodStreams'] ?? 0,
                  ),
                  _StatItem(
                    icon: Icons.tv,
                    label: 'Séries',
                    value: stats['series'] ?? 0,
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 8),
            if (server.lastSync != null || server.lastCheck != null) ...[
              if (server.lastSync != null)
                Text(
                  'Última sincronização: ${DateFormat('dd/MM/yyyy HH:mm').format(server.lastSync!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (server.lastCheck != null) ...[
                if (server.lastSync != null) const SizedBox(height: 4),
                Text(
                  'Última verificação: ${DateFormat('dd/MM/yyyy HH:mm').format(server.lastCheck!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 4),
        Text(
          value.toString(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

