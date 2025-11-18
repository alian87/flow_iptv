import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/server_entity.dart';
import '../../providers/server_providers.dart';
import '../../providers/content_providers.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/bar_chart_widget.dart';
import '../servers/server_form_screen.dart';
import '../about/about_screen.dart';
import '../about/system_info_screen.dart';
import '../verify/verify_list_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serversAsync = ref.watch(serverListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      drawer: _buildDrawer(context),
      body: serversAsync.when(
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
              // Invalidar stats de todos os servidores
              for (var server in servers) {
                if (server.id != null) {
                  ref.invalidate(serverStatsProvider(server.id!));
                }
              }
            },
            child: _DashboardContent(servers: servers),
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
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                  Text(
                    'FlowIPTV',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                SizedBox(height: 4),
                Text(
                  'Versão 1.0',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Sobre'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Sobre o Sistema'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SystemInfoScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.verified_user),
            title: const Text('Verificar Lista'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const VerifyListScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  final List<ServerEntity> servers;

  const _DashboardContent({required this.servers});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Buscar stats de todos os servidores
    final statsFutures = servers
        .where((s) => s.id != null)
        .map((server) {
          final serverId = server.id;
          if (serverId == null) return null;
          return ref.watch(serverStatsProvider(serverId));
        })
        .whereType<AsyncValue<Map<String, int>>>()
        .toList();

    // Verificar se todas as stats foram carregadas
    final allStatsLoaded = statsFutures.every((async) => async.hasValue);

    if (!allStatsLoaded) {
      return const LoadingWidget(message: 'Carregando estatísticas...');
    }

    // Coletar dados para os gráficos
    final channelsData = <BarChartData>[];
    final moviesData = <BarChartData>[];
    final seriesData = <BarChartData>[];
    int totalChannels = 0;
    int totalMovies = 0;
    int totalSeries = 0;
    int onlineServers = 0;

    for (var server in servers) {
      if (server.id == null) continue;

      final statsAsync = ref.watch(serverStatsProvider(server.id!));
      if (statsAsync.hasValue) {
        final stats = statsAsync.value!;
        final channels = stats['liveStreams'] ?? 0;
        final movies = stats['vodStreams'] ?? 0;
        final series = stats['series'] ?? 0;

        totalChannels += channels;
        totalMovies += movies;
        totalSeries += series;

        if (server.status == 'online') {
          onlineServers++;
        }

        channelsData.add(BarChartData(
          label: server.name,
          value: channels,
          color: Colors.red,
        ));

        moviesData.add(BarChartData(
          label: server.name,
          value: movies,
          color: Colors.blue,
        ));

        seriesData.add(BarChartData(
          label: server.name,
          value: series,
          color: Colors.green,
        ));
      }
    }

    // Ordenar por valor (maior primeiro)
    channelsData.sort((a, b) => b.value.compareTo(a.value));
    moviesData.sort((a, b) => b.value.compareTo(a.value));
    seriesData.sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Cards de estatísticas gerais
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.dns,
                label: 'Servidores',
                value: servers.length.toString(),
                subtitle: '$onlineServers online',
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.live_tv,
                label: 'Canais',
                value: totalChannels.toString(),
                color: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.movie,
                label: 'Filmes',
                value: totalMovies.toString(),
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.tv,
                label: 'Séries',
                value: totalSeries.toString(),
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Gráficos
        if (channelsData.isNotEmpty && channelsData.any((d) => d.value > 0))
          BarChartWidget(
            title: 'Canais por Servidor',
            data: channelsData,
            barColor: Colors.red,
          ),
        if (moviesData.isNotEmpty && moviesData.any((d) => d.value > 0))
          BarChartWidget(
            title: 'Filmes por Servidor',
            data: moviesData,
            barColor: Colors.blue,
          ),
        if (seriesData.isNotEmpty && seriesData.any((d) => d.value > 0))
          BarChartWidget(
            title: 'Séries por Servidor',
            data: seriesData,
            barColor: Colors.green,
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            SizedBox(
              height: subtitle != null ? 4 : 0,
            ),
            SizedBox(
              height: subtitle != null ? null : 20,
              child: subtitle != null
                  ? Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

