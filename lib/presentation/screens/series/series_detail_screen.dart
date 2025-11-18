import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/content_providers.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SeriesDetailScreen extends ConsumerWidget {
  final int serverId;
  final String seriesId;
  final String seriesName;

  const SeriesDetailScreen({
    super.key,
    required this.serverId,
    required this.seriesId,
    required this.seriesName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesInfoAsync = ref.watch(
      seriesInfoProvider((
        serverId: serverId,
        seriesId: seriesId,
      )),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(seriesName),
      ),
      body: seriesInfoAsync.when(
        data: (info) {
          if (info == null) {
            return const Center(child: Text('Informações não disponíveis'));
          }

          // Tratar episodes como Map ou List
          dynamic episodesData = info['episodes'];
          Map<String, dynamic>? episodes;
          
          if (episodesData is Map) {
            episodes = Map<String, dynamic>.from(episodesData);
          } else if (episodesData is List) {
            // Converter lista para mapa organizado por temporada
            episodes = <String, Map<String, dynamic>>{};
            final episodesList = List<dynamic>.from(episodesData);
            for (int i = 0; i < episodesList.length; i++) {
              final episode = episodesList[i];
              if (episode is Map) {
                final episodeMap = Map<String, dynamic>.from(episode);
                final seasonNum = (episodeMap['season']?.toString() ?? 
                                 episodeMap['season_number']?.toString() ?? 
                                 '1');
                final episodeNum = (episodeMap['episode_num']?.toString() ?? 
                                  episodeMap['episode']?.toString() ?? 
                                  episodeMap['episode_number']?.toString() ??
                                  i.toString());
                
                if (!episodes.containsKey(seasonNum)) {
                  episodes[seasonNum] = <String, dynamic>{};
                }
                episodes[seasonNum]![episodeNum] = episodeMap;
              }
            }
          }

          if (episodes == null || episodes.isEmpty) {
            return const Center(child: Text('Nenhum episódio disponível'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (info['cover'] != null && info['cover'].toString().isNotEmpty)
                CachedNetworkImage(
                  imageUrl: info['cover'].toString(),
                  height: 300,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.tv, size: 100),
                ),
              const SizedBox(height: 16),
              if (info['plot'] != null && info['plot'].toString().isNotEmpty)
                Text(
                  info['plot'].toString(),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              const SizedBox(height: 24),
              Text(
                'Episódios',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ...episodes.entries.map((seasonEntry) {
                final seasonNum = seasonEntry.key;
                final seasonEpisodes = seasonEntry.value;
                
                if (seasonEpisodes is! Map) {
                  return const SizedBox.shrink();
                }
                
                final seasonEpisodesMap = Map<String, dynamic>.from(seasonEpisodes);
                
                return ExpansionTile(
                  title: Text('Temporada $seasonNum'),
                  children: seasonEpisodesMap.entries.map((episodeEntry) {
                    final episode = episodeEntry.value;
                    if (episode is! Map) {
                      return const SizedBox.shrink();
                    }
                    final episodeMap = Map<String, dynamic>.from(episode);
                    return ListTile(
                      title: Text(episodeMap['title']?.toString() ?? 
                                 episodeMap['name']?.toString() ?? 
                                 'Episódio ${episodeEntry.key}'),
                      subtitle: episodeMap['plot']?.toString() != null && 
                               episodeMap['plot'].toString().isNotEmpty
                          ? Text(
                              episodeMap['plot'].toString(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            )
                          : null,
                      trailing: episodeMap['container_extension']?.toString() != null
                          ? Text(episodeMap['container_extension'].toString())
                          : null,
                    );
                  }).toList(),
                );
              }),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Carregando detalhes...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(seriesInfoProvider);
          },
        ),
      ),
    );
  }
}

