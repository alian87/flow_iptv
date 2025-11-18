import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/content_providers.dart';
import '../../providers/server_providers.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/search_bar_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ChannelsScreen extends ConsumerStatefulWidget {
  const ChannelsScreen({super.key});

  @override
  ConsumerState<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends ConsumerState<ChannelsScreen> {
  String _searchQuery = '';
  int? _selectedServerId;
  int? _selectedCategoryId;
  bool _isGridView = false;

  @override
  Widget build(BuildContext context) {
    final serversAsync = ref.watch(serverListProvider);
    final streamsAsync = ref.watch(
      liveStreamsProvider((
        serverId: _selectedServerId,
        categoryId: _selectedCategoryId,
        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
      )),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Canais'),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBarWidget(
              hintText: 'Buscar canais...',
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          serversAsync.when(
            data: (servers) {
              if (servers.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        value: _selectedServerId,
                        decoration: const InputDecoration(
                          labelText: 'Servidor',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Todos'),
                          ),
                          ...servers.map((server) => DropdownMenuItem<int?>(
                                value: server.id,
                                child: Text(server.name),
                              )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedServerId = value;
                            _selectedCategoryId = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: streamsAsync.when(
              data: (streams) {
                if (streams.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.live_tv_outlined,
                    title: 'Nenhum canal encontrado',
                    message: _searchQuery.isNotEmpty
                        ? 'Tente buscar com outros termos'
                        : 'Sincronize um servidor para ver os canais',
                  );
                }

                // Buscar categorias para todos os servidores únicos dos streams
                final uniqueServerIds = streams.map((s) => s.serverId).toSet();
                final categoryAsyncValues = uniqueServerIds.map((serverId) =>
                  ref.watch(categoriesProvider((serverId: serverId, type: 'live')))
                ).toList();

                // Verificar se todas as categorias foram carregadas
                final allCategoriesLoaded = categoryAsyncValues.every((async) => async.hasValue);
                
                if (!allCategoriesLoaded) {
                  return const LoadingWidget(message: 'Carregando categorias...');
                }

                // Criar mapa unificado de categoryId -> categoryName
                final categoryMap = <int, String>{};
                for (var asyncValue in categoryAsyncValues) {
                  if (asyncValue.hasValue) {
                    final categories = asyncValue.value!;
                    for (var cat in categories) {
                      if (cat.id != null) {
                        categoryMap[cat.id!] = cat.categoryName;
                      }
                    }
                  }
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(liveStreamsProvider);
                    // Invalidar também os providers de categorias
                    for (var serverId in uniqueServerIds) {
                      ref.invalidate(categoriesProvider((serverId: serverId, type: 'live')));
                    }
                  },
                  child: _isGridView
                      ? GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.7,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: streams.length,
                          itemBuilder: (context, index) {
                            final stream = streams[index];
                            final categoryName = categoryMap[stream.categoryId] ?? 'Sem categoria';
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () async {
                                  await Clipboard.setData(ClipboardData(text: categoryName));
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Categoria "$categoryName" copiada!'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: stream.streamIcon != null &&
                                              stream.streamIcon!.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: stream.streamIcon!,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) =>
                                                  const Center(
                                                child: CircularProgressIndicator(),
                                              ),
                                              errorWidget: (context, url, error) =>
                                                  const Icon(Icons.live_tv, size: 64),
                                            )
                                          : const Icon(Icons.live_tv, size: 64),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            stream.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall,
                                          ),
                                          Text(
                                            categoryName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: streams.length,
                          itemBuilder: (context, index) {
                            final stream = streams[index];
                            final categoryName = categoryMap[stream.categoryId] ?? 'Sem categoria';
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: stream.streamIcon != null &&
                                        stream.streamIcon!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: stream.streamIcon!,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const Icon(Icons.live_tv),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.live_tv),
                                      )
                                    : const Icon(Icons.live_tv, size: 40),
                                title: Text(stream.name),
                                subtitle: Text(categoryName),
                                onTap: () async {
                                  await Clipboard.setData(ClipboardData(text: categoryName));
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Categoria "$categoryName" copiada!'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
                );
              },
              loading: () => const LoadingWidget(message: 'Carregando canais...'),
              error: (error, stack) => ErrorDisplayWidget(
                message: error.toString(),
                onRetry: () {
                  ref.invalidate(liveStreamsProvider);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

