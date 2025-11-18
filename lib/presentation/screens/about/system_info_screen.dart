import 'package:flutter/material.dart';

class SystemInfoScreen extends StatelessWidget {
  const SystemInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre o Sistema'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.storage,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Banco de Dados',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'O aplicativo utiliza banco de dados local (SQLite) para armazenar todas as informações dos servidores IPTV e seus conteúdos.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Todos os dados são salvos localmente no dispositivo, permitindo acesso offline aos conteúdos sincronizados.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.settings,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Funcionalidades',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _FeatureItem(
                    icon: Icons.dns,
                    title: 'Cadastrar Servidor',
                    description: 'Adicione servidores IPTV informando a URL da lista M3U. O sistema extrai automaticamente as credenciais necessárias.',
                  ),
                  const Divider(height: 24),
                  _FeatureItem(
                    icon: Icons.sync,
                    title: 'Sincronizar Conteúdo',
                    description: 'Sincronize todos os conteúdos do servidor (canais, filmes e séries) para acesso offline. Os dados são salvos localmente no banco de dados.',
                  ),
                  const Divider(height: 24),
                  _FeatureItem(
                    icon: Icons.network_check,
                    title: 'Testar Servidor',
                    description: 'Verifique se o servidor está online e se as credenciais estão corretas antes de sincronizar.',
                  ),
                  const Divider(height: 24),
                  _FeatureItem(
                    icon: Icons.live_tv,
                    title: 'Consultar Canais',
                    description: 'Visualize todos os canais sincronizados, organizados por categoria. Busque e filtre por servidor.',
                  ),
                  const Divider(height: 24),
                  _FeatureItem(
                    icon: Icons.movie,
                    title: 'Consultar Filmes',
                    description: 'Acesse o catálogo completo de filmes (VOD) sincronizados, com busca e filtros por servidor e categoria.',
                  ),
                  const Divider(height: 24),
                  _FeatureItem(
                    icon: Icons.tv,
                    title: 'Consultar Séries',
                    description: 'Explore todas as séries disponíveis, organizadas por categoria, com informações detalhadas de cada título.',
                  ),
                  const Divider(height: 24),
                  _FeatureItem(
                    icon: Icons.dashboard,
                    title: 'Dashboard',
                    description: 'Visualize estatísticas gerais e gráficos comparativos de conteúdo entre os servidores cadastrados.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Informações Técnicas',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• Banco de dados: SQLite (Drift)',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• API: Xtream Codes',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Armazenamento: Local (offline)',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Sincronização: Manual por servidor',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          // Espaçamento extra no final para evitar sobreposição com barra de navegação
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

