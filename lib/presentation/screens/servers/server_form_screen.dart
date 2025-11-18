import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/m3u_parser.dart';
import '../../../domain/entities/server_entity.dart';
import '../../providers/server_providers.dart';

class ServerFormScreen extends ConsumerStatefulWidget {
  final ServerEntity? server;

  const ServerFormScreen({super.key, this.server});

  @override
  ConsumerState<ServerFormScreen> createState() => _ServerFormScreenState();
}

class _ServerFormScreenState extends ConsumerState<ServerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _m3uUrlController = TextEditingController();
  final _observationsController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.server != null) {
      _nameController.text = widget.server!.name;
      _m3uUrlController.text = widget.server!.m3uUrl;
      _observationsController.text = widget.server!.observations ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _m3uUrlController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _saveServer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final m3uInfo = M3UParser.parseUrl(_m3uUrlController.text);
      if (m3uInfo == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('URL M3U inválida. Verifique o formato.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final repository = ref.read(serverRepositoryProvider);
      final server = ServerEntity(
        id: widget.server?.id,
        name: _nameController.text,
        m3uUrl: _m3uUrlController.text,
        baseUrl: m3uInfo.baseUrl,
        username: m3uInfo.username,
        password: m3uInfo.password,
        observations: _observationsController.text.isEmpty
            ? null
            : _observationsController.text,
        createdAt: widget.server?.createdAt ?? DateTime.now(),
      );

      if (widget.server == null) {
        await repository.insertServer(server);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Servidor cadastrado com sucesso!')),
          );
        }
      } else {
        await repository.updateServer(server);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Servidor atualizado com sucesso!')),
          );
        }
      }

      ref.invalidate(serverListProvider);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.server == null ? 'Novo Servidor' : 'Editar Servidor'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nome do Servidor',
                hintText: 'Ex: Meu Servidor IPTV',
                prefixIcon: Icon(Icons.label),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor, insira um nome';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _m3uUrlController,
              decoration: const InputDecoration(
                labelText: 'URL da Lista M3U',
                hintText: 'http://servidor.com/get.php?username=USER&password=PASS',
                prefixIcon: Icon(Icons.link),
                helperText: 'URL completa da lista M3U ou M3U Plus',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor, insira a URL M3U';
                }
                if (!M3UParser.isValidM3UUrl(value)) {
                  return 'URL inválida';
                }
                final m3uInfo = M3UParser.parseUrl(value);
                if (m3uInfo == null) {
                  return 'Não foi possível extrair credenciais da URL';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _observationsController,
              decoration: const InputDecoration(
                labelText: 'Observações (opcional)',
                hintText: 'Notas sobre este servidor',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveServer,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}

