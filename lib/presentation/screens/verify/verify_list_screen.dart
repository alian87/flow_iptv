import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/m3u_parser.dart';
import '../../../core/di/injection.dart';
import '../../../data/datasources/remote/xtream_api_service.dart';

class VerifyListScreen extends StatefulWidget {
  const VerifyListScreen({super.key});

  @override
  State<VerifyListScreen> createState() => _VerifyListScreenState();
}

class _VerifyListScreenState extends State<VerifyListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _m3uUrlController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _authData;
  String? _errorMessage;

  @override
  void dispose() {
    _m3uUrlController.dispose();
    super.dispose();
  }

  Future<void> _verifyList() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _authData = null;
    });

    try {
      // Extrair credenciais da URL M3U
      final m3uInfo = M3UParser.parseUrl(_m3uUrlController.text.trim());
      
      if (m3uInfo == null) {
        setState(() {
          _errorMessage = 'Não foi possível extrair as credenciais da URL M3U. Verifique o formato da URL.';
          _isLoading = false;
        });
        return;
      }

      // Fazer autenticação
      final apiService = getIt<XtreamApiService>();
      final response = await apiService.authenticate(
        m3uInfo.baseUrl,
        m3uInfo.username,
        m3uInfo.password,
      );

      if (response == null) {
        setState(() {
          _errorMessage = 'Erro ao conectar com o servidor. Verifique a URL e tente novamente.';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _authData = response;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  String _formatTimestamp(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return 'N/A';
    try {
      final timestampInt = int.tryParse(timestamp);
      if (timestampInt == null) return timestamp;
      final date = DateTime.fromMillisecondsSinceEpoch(timestampInt * 1000);
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (e) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar Lista'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'URL da Lista M3U8',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _m3uUrlController,
                        decoration: const InputDecoration(
                          hintText: 'Cole a URL da lista M3U8 aqui',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.link),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Por favor, insira a URL da lista M3U8';
                          }
                          if (!M3UParser.isValidM3UUrl(value.trim())) {
                            return 'URL inválida';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _verifyList,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.verified),
                          label: Text(_isLoading ? 'Verificando...' : 'Verificar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_authData != null) ...[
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
                              Icons.check_circle,
                              color: Colors.green,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Informações da Conta',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _InfoRow(
                          label: 'Login',
                          value: _authData!['user_info']?['username']?.toString() ?? 'N/A',
                          icon: Icons.person,
                        ),
                        const Divider(height: 24),
                        _InfoRow(
                          label: 'Senha',
                          value: _authData!['user_info']?['password']?.toString() ?? 'N/A',
                          icon: Icons.lock,
                          isPassword: true,
                        ),
                        const Divider(height: 24),
                        _InfoRow(
                          label: 'Status',
                          value: _authData!['user_info']?['status']?.toString() ?? 'N/A',
                          icon: Icons.info,
                          valueColor: _authData!['user_info']?['status']?.toString() == 'Active'
                              ? Colors.green
                              : Colors.red,
                        ),
                        const Divider(height: 24),
                        _InfoRow(
                          label: 'Vencimento',
                          value: _formatTimestamp(
                            _authData!['user_info']?['exp_date']?.toString(),
                          ),
                          icon: Icons.calendar_today,
                        ),
                        const Divider(height: 24),
                        _InfoRow(
                          label: 'Data de Criação',
                          value: _formatTimestamp(
                            _authData!['user_info']?['created_at']?.toString(),
                          ),
                          icon: Icons.date_range,
                        ),
                        const Divider(height: 24),
                        _InfoRow(
                          label: 'Máximo de Conexões',
                          value: _authData!['user_info']?['max_connections']?.toString() ?? 'N/A',
                          icon: Icons.devices,
                        ),
                        const Divider(height: 24),
                        _InfoRow(
                          label: 'Conexões Ativas',
                          value: _authData!['user_info']?['active_cons']?.toString() ?? '0',
                          icon: Icons.wifi,
                        ),
                        const Divider(height: 24),
                        _InfoRow(
                          label: 'URL do Servidor',
                          value: _authData!['server_info']?['url']?.toString() ?? 'N/A',
                          icon: Icons.dns,
                        ),
                        if ((_authData!['user_info']?['message']?.toString() ?? '').isNotEmpty) ...[
                          const Divider(height: 24),
                          _InfoRow(
                            label: 'Mensagem',
                            value: _authData!['user_info']?['message']?.toString() ?? '',
                            icon: Icons.message,
                            valueColor: Colors.orange,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isPassword;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isPassword = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: valueColor,
                          ),
                    ),
                  ),
                  if (isPassword)
                    IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: value));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Senha copiada!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      tooltip: 'Copiar senha',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

