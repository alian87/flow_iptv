import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/server_providers.dart';
import '../../providers/content_providers.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/server_card.dart';
import 'server_form_screen.dart';

class ServersListScreen extends ConsumerStatefulWidget {
  const ServersListScreen({super.key});

  @override
  ConsumerState<ServersListScreen> createState() => _ServersListScreenState();
}

class _ServersListScreenState extends ConsumerState<ServersListScreen> {
  @override
  Widget build(BuildContext context) {
    final serversAsync = ref.watch(serverListProvider);
    final testAllState = ref.watch(testAllServersProvider);
    final syncAllState = ref.watch(syncAllServersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Servidores'),
        actions: [
          // Botão para testar todos os servidores
          if (serversAsync.hasValue && serversAsync.value!.isNotEmpty)
            IconButton(
              icon: testAllState.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.network_check),
              tooltip: 'Testar todos os servidores',
              onPressed: testAllState.isLoading
                  ? null
                  : () async {
                      final servers = serversAsync.value!;
                      if (servers.isEmpty) return;

                      // Confirmar ação
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Testar todos os servidores'),
                          content: Text(
                            'Deseja testar ${servers.length} servidor(es)?\n\n'
                            'Os servidores serão testados um por vez.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancelar'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Testar'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        final notifier = ref.read(testAllServersProvider.notifier);
                        await notifier.testAllServers(servers);

                        // Coletar IDs dos servidores testados
                        final serverIds = servers
                            .where((s) => s.id != null)
                            .map((s) => s.id!)
                            .toList();

                        // Atualizar lista de servidores
                        ref.invalidate(serverListProvider);
                        
                        // Invalidar stats de todos os servidores testados
                        for (final serverId in serverIds) {
                          ref.invalidate(serverStatsProvider(serverId));
                        }

                        // Mostrar resultado
                        if (mounted) {
                          final result = ref.read(testAllServersProvider);
                          if (result.hasValue) {
                            final results = result.value!;
                            final successCount =
                                results.values.where((v) => v == true).length;
                            final totalCount = results.length;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Teste concluído: $successCount de $totalCount servidor(es) online',
                                ),
                                backgroundColor: successCount == totalCount
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            );
                          }
                        }
                      }
                    },
            ),
          // Botão para sincronizar todos os servidores
          if (serversAsync.hasValue && serversAsync.value!.isNotEmpty)
            IconButton(
              icon: syncAllState.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              tooltip: 'Sincronizar todos os servidores',
              onPressed: syncAllState.isLoading
                  ? null
                  : () async {
                      final servers = serversAsync.value!;
                      if (servers.isEmpty) return;

                      // Confirmar ação
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Sincronizar todos os servidores'),
                          content: Text(
                            'Deseja sincronizar ${servers.length} servidor(es)?\n\n'
                            'Esta operação pode demorar. Os servidores serão sincronizados um por vez.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancelar'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Sincronizar'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        final notifier = ref.read(syncAllServersProvider.notifier);
                        await notifier.syncAllServers(servers);

                        // Coletar IDs dos servidores sincronizados
                        final serverIds = servers
                            .where((s) => s.id != null)
                            .map((s) => s.id!)
                            .toList();

                        // A sincronização já invalida os providers automaticamente
                        // Mas vamos garantir que tudo seja atualizado
                        
                        // Invalidar stats de todos os servidores sincronizados novamente
                        // para garantir que o dashboard e os cards sejam atualizados
                        for (final serverId in serverIds) {
                          ref.invalidate(serverStatsProvider(serverId));
                        }
                        
                        // Invalidar lista de servidores para atualizar lastSync
                        ref.invalidate(serverListProvider);

                        // Mostrar resultado
                        if (mounted) {
                          final result = ref.read(syncAllServersProvider);
                          if (result.hasValue) {
                            final results = result.value!;
                            final successCount =
                                results.values.where((v) => v == true).length;
                            final totalCount = results.length;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Sincronização concluída: $successCount de $totalCount servidor(es) sincronizado(s) com sucesso',
                                ),
                                backgroundColor: successCount == totalCount
                                    ? Colors.green
                                    : Colors.orange,
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          } else if (result.hasError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Erro na sincronização: ${result.error}',
                                ),
                                backgroundColor: Colors.red,
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          }
                        }
                      }
                    },
            ),
        ],
      ),
      body: Stack(
        children: [
          serversAsync.when(
            data: (servers) {
              if (servers.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.dns_outlined,
                  title: 'Nenhum servidor cadastrado',
                  message: 'Adicione um servidor para começar',
                  action: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ServerFormScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar Servidor'),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(serverListProvider);
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: servers.length,
                  itemBuilder: (context, index) {
                    final server = servers[index];
                    return ServerCard(server: server);
                  },
                ),
              );
            },
            loading: () => const LoadingWidget(message: 'Carregando servidores...'),
            error: (error, stack) => ErrorDisplayWidget(
              message: error.toString(),
              onRetry: () {
                ref.invalidate(serverListProvider);
              },
            ),
          ),
          // Indicador de progresso quando testando/sincronizando todos
          if (testAllState.isLoading || syncAllState.isLoading)
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        testAllState.isLoading
                            ? 'Testando servidores...'
                            : 'Sincronizando servidores...',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ServerFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

