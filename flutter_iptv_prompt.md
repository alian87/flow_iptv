# Prompt para Criação de App Flutter - IPTV Manager

## Contexto
Criar um aplicativo Flutter multiplataforma (Android/iOS) para gerenciamento de servidores IPTV com listas M3U, permitindo cadastro, sincronização e consulta de conteúdos.

---

## Requisitos Técnicos

### Plataformas
- Android
- iOS

### Banco de Dados
- Usar **Drift** (antigo Moor) ou **Sqflite** para SQLite local
- Estrutura de dados otimizada para grandes volumes de conteúdo

### Arquitetura
- Clean Architecture ou MVVM
- Gerenciamento de estado: **Riverpod** ou **Bloc**
- Injeção de dependência: **GetIt** ou **Provider**

---

## Funcionalidades Principais

### 1. Gestão de Servidores

#### Cadastro de Servidor
Formulário com os seguintes campos:
- **Nome**: TextField para identificação do servidor
- **Lista M3U**: TextField/TextArea para URL da lista M3U/M3U Plus
- **Observações**: TextField multilinha (opcional)
- Botão **Salvar**

#### Ações sobre Servidores
- **Sincronizar**: Baixar todo o conteúdo da lista M3U (categorias e streams)
- **Editar**: Modificar nome, URL da lista ou observações
- **Testar Servidor**: Verificar status online através do endpoint de autenticação
  - Endpoint: `player_api.php?username=X&password=X`
  - Extrair credenciais da URL M3U
- **Excluir**: Remover servidor e seus dados associados

### 2. Sincronização de Dados

#### Processo de Sincronização
Ao clicar em "Sincronizar", o sistema deve:

1. **Parsear a URL M3U** para extrair:
   - Base URL do servidor
   - Username
   - Password

2. **Buscar dados da API Xtream Codes**:
   - Categorias de Live Streams: `action=get_live_categories`
   - Categorias de VOD: `action=get_vod_categories`
   - Categorias de Séries: `action=get_series_categories`
   - Todos os Live Streams: `action=get_live_streams`
   - Todos os VODs: `action=get_vod_streams`
   - Todas as Séries: `action=get_series`

3. **Armazenar localmente**:
   - Salvar no banco SQLite todas as categorias e conteúdos
   - Manter relacionamento servidor → categorias → conteúdos

4. **Feedback visual**:
   - Progress indicator durante sincronização
   - Mensagens de sucesso/erro
   - Contagem de itens sincronizados

### 3. Dashboard

Tela inicial exibindo:
- **Cards de Servidores**: Lista de todos os servidores cadastrados
- **Estatísticas por servidor**:
  - Nome do servidor
  - Status (Online/Offline)
  - Total de canais ao vivo
  - Total de filmes (VOD)
  - Total de séries
  - Data da última sincronização
- **Ações rápidas**: Botões para sincronizar, editar ou testar

### 4. Consulta de Conteúdos

#### Tela de Canais (Live Streams)
- Lista de canais organizados por categoria
- Campo de busca para filtrar por nome
- Exibir informações:
  - Nome do canal
  - Categoria
  - Servidor de origem
  - Logo/ícone (se disponível)

#### Tela de Filmes (VOD)
- Lista de filmes organizados por categoria
- Campo de busca para filtrar por nome
- Exibir informações:
  - Título do filme
  - Categoria
  - Servidor de origem
  - Capa/poster (se disponível)
  - Ano, duração, classificação (se disponível)

#### Tela de Séries
- Lista de séries organizadas por categoria
- Campo de busca para filtrar por nome
- Exibir informações:
  - Título da série
  - Categoria
  - Servidor de origem
  - Capa/poster (se disponível)
- Ao clicar, mostrar detalhes com temporadas e episódios

---

## Estrutura de Banco de Dados

### Tabelas Necessárias

#### 1. servers
```sql
- id (INTEGER PRIMARY KEY)
- name (TEXT)
- m3u_url (TEXT)
- base_url (TEXT) -- extraído da URL M3U
- username (TEXT) -- extraído da URL M3U
- password (TEXT) -- extraído da URL M3U
- observations (TEXT)
- status (TEXT) -- online/offline
- last_sync (DATETIME)
- created_at (DATETIME)
```

#### 2. categories
```sql
- id (INTEGER PRIMARY KEY)
- server_id (INTEGER FOREIGN KEY)
- category_id (TEXT) -- ID da categoria na API
- category_name (TEXT)
- type (TEXT) -- live/vod/series
```

#### 3. live_streams
```sql
- id (INTEGER PRIMARY KEY)
- server_id (INTEGER FOREIGN KEY)
- category_id (INTEGER FOREIGN KEY)
- stream_id (TEXT)
- name (TEXT)
- stream_icon (TEXT)
- epg_channel_id (TEXT)
- added (TEXT)
```

#### 4. vod_streams
```sql
- id (INTEGER PRIMARY KEY)
- server_id (INTEGER FOREIGN KEY)
- category_id (INTEGER FOREIGN KEY)
- stream_id (TEXT)
- name (TEXT)
- stream_icon (TEXT)
- container_extension (TEXT)
- rating (TEXT)
- year (TEXT)
- duration (TEXT)
```

#### 5. series
```sql
- id (INTEGER PRIMARY KEY)
- server_id (INTEGER FOREIGN KEY)
- category_id (INTEGER FOREIGN KEY)
- series_id (TEXT)
- name (TEXT)
- cover (TEXT)
- plot (TEXT)
- cast (TEXT)
- release_date (TEXT)
- rating (TEXT)
```

---

## Interface do Usuário

### Navegação
- **Bottom Navigation Bar** ou **Drawer** com:
  - Dashboard (ícone: home)
  - Servidores (ícone: dns/server)
  - Canais (ícone: live_tv)
  - Filmes (ícone: movie)
  - Séries (ícone: tv)

### Design
- Material Design 3
- Tema claro e escuro
- Cores personalizáveis
- Animações suaves nas transições

### Componentes Importantes
- **Cards** para servidores no dashboard
- **ListTiles** para listas de conteúdo
- **SearchBar** nas telas de consulta
- **FloatingActionButton** para adicionar servidor
- **BottomSheet** ou **Dialog** para formulários
- **SnackBar** para feedback de ações
- **CircularProgressIndicator** durante sincronização

---

## Pacotes Flutter Recomendados

```yaml
dependencies:
  # Banco de dados
  drift: ^2.14.0
  sqlite3_flutter_libs: ^0.5.0
  path_provider: ^2.1.0
  path: ^1.8.3
  
  # HTTP
  dio: ^5.4.0
  http: ^1.1.0
  
  # Gerenciamento de Estado
  flutter_riverpod: ^2.4.9
  # ou
  flutter_bloc: ^8.1.3
  
  # UI
  flutter_slidable: ^3.0.0
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  
  # Utilitários
  intl: ^0.18.1
  connectivity_plus: ^5.0.2
  share_plus: ^7.2.1

dev_dependencies:
  drift_dev: ^2.14.0
  build_runner: ^2.4.0
```

---

## Fluxo de Implementação Sugerido

### Fase 1: Estrutura Base
1. Configurar arquitetura do projeto (pastas e estrutura)
2. Implementar banco de dados SQLite com Drift
3. Criar modelos de dados (Server, Category, Stream)
4. Implementar repository pattern

### Fase 2: CRUD de Servidores
1. Tela de listagem de servidores
2. Formulário de cadastro/edição
3. Funcionalidade de exclusão
4. Parser de URL M3U para extrair credenciais

### Fase 3: Integração com API
1. Service para comunicação com Xtream Codes API
2. Método de teste de servidor (autenticação)
3. Método de busca de categorias
4. Método de busca de streams (live, VOD, séries)

### Fase 4: Sincronização
1. Implementar lógica de sincronização
2. Progressbar e feedback visual
3. Tratamento de erros de rede
4. Armazenamento em banco local

### Fase 5: Dashboard
1. Cards de servidores com estatísticas
2. Cálculo de totais de conteúdo
3. Verificação de status
4. Ações rápidas

### Fase 6: Consulta de Conteúdos
1. Tela de canais com busca e filtros
2. Tela de filmes com busca e filtros
3. Tela de séries com busca e filtros
4. Detalhes de cada tipo de conteúdo

### Fase 7: Polimento
1. Implementar tema claro/escuro
2. Adicionar animações
3. Otimizar performance
4. Testes e correções de bugs

---

## Considerações Importantes

### Performance
- Usar paginação para listas grandes
- Implementar lazy loading
- Cachear imagens de logos/capas
- Indexar campos de busca no banco

### Segurança
- Criptografar credenciais no banco (opcional)
- Validar URLs antes de sincronizar
- Sanitizar inputs do usuário

### UX
- Confirmar exclusões com dialog
- Mostrar loading states
- Feedback claro de ações
- Mensagens de erro amigáveis
- Empty states quando não houver dados

### Tratamento de Erros
- Timeout de requisições
- Erro de conexão
- URL inválida
- Credenciais incorretas
- Lista M3U vazia ou inválida

---

## Exemplo de Estrutura de Pastas

```
lib/
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── data/
│   ├── datasources/
│   │   ├── local/
│   │   └── remote/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── providers/
    ├── screens/
    │   ├── dashboard/
    │   ├── servers/
    │   ├── channels/
    │   ├── movies/
    │   └── series/
    └── widgets/
```

---

## Resultado Esperado

Um aplicativo Flutter completo e funcional que permite:
- ✅ Gerenciar múltiplos servidores IPTV
- ✅ Sincronizar conteúdos de listas M3U
- ✅ Visualizar estatísticas no dashboard
- ✅ Buscar e consultar canais, filmes e séries
- ✅ Trabalhar offline após sincronização
- ✅ Interface moderna e responsiva
- ✅ Excelente experiência do usuário