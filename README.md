# FlowIPTV - Gerenciador de Servidores IPTV

Aplicativo Flutter multiplataforma para gerenciamento de servidores IPTV com sincronização via Xtream Codes API.

## 📱 Sobre o Projeto

FlowIPTV é um aplicativo moderno e intuitivo para gerenciar múltiplos servidores IPTV. Com ele, você pode sincronizar e organizar seus canais, filmes e séries de forma centralizada, com interface limpa e fácil de usar.

## ✨ Funcionalidades

- ✅ **Gerenciamento de múltiplos servidores IPTV**
- ✅ **Sincronização de conteúdos** (canais, filmes, séries) via API Xtream Codes
- ✅ **Dashboard** com estatísticas dos servidores
- ✅ **Visualização de canais ao vivo** com busca e filtros
- ✅ **Visualização de filmes (VOD)** com busca e filtros
- ✅ **Visualização de séries** com temporadas e episódios
- ✅ **Busca e filtros** por servidor/categoria
- ✅ **Visualização em lista ou grid** para canais, filmes e séries
- ✅ **Interface moderna** com Material Design 3
- ✅ **Suporte a tema claro/escuro**
- ✅ **Trabalho offline** após sincronização
- ✅ **Cópia rápida** de categorias para área de transferência

## 🏗️ Arquitetura

O projeto utiliza **Clean Architecture** com separação clara de responsabilidades:

- **Data Layer**: Fontes de dados (banco local, API remota) e implementação dos repositórios
- **Domain Layer**: Entidades e interfaces dos repositórios (regras de negócio)
- **Presentation Layer**: UI, widgets e providers (Riverpod)

### Tecnologias Utilizadas

- **Flutter** - Framework multiplataforma
- **Riverpod** - Gerenciamento de estado
- **Drift** - ORM para SQLite
- **GetIt** - Injeção de dependências
- **Dio** - Cliente HTTP
- **Material Design 3** - Design system

## 📋 Requisitos

- Flutter SDK 3.8.1 ou superior
- Dart 3.8.1 ou superior
- Android SDK (para builds Android)
- Android Studio ou VS Code com extensões Flutter/Dart

## 🚀 Instalação e Configuração

### 1. Clone o repositório

```bash
git clone https://github.com/seu-usuario/flow_iptv.git
cd flow_iptv
```

### 2. Instale as dependências

```bash
flutter pub get
```

### 3. Gere o código do banco de dados (Drift)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Execute o aplicativo

```bash
flutter run
```

## 📦 Geração de APK para Android

### Pré-requisitos

Certifique-se de que o Flutter está configurado corretamente:

```bash
flutter doctor
```

### Opções de Build

#### 1. APK Debug (para testes)

Gera um APK não otimizado para testes e desenvolvimento:

```bash
flutter build apk --debug
```

**Localização:** `build/app/outputs/flutter-apk/app-debug.apk`

**Características:**
- Não otimizado
- Tamanho maior
- Inclui símbolos de debug
- Ideal para desenvolvimento

#### 2. APK Release (Universal)

Gera um APK otimizado que funciona em todas as arquiteturas:

```bash
flutter build apk --release
```

**Localização:** `build/app/outputs/flutter-apk/app-release.apk`

**Características:**
- Otimizado com ProGuard/R8
- Minificado e ofuscado
- Tamanho: ~27 MB
- Compatível com todas as arquiteturas (ARM 32/64, x86_64)

#### 3. APKs Separados por Arquitetura (Recomendado) ⭐

Gera APKs separados para cada arquitetura, reduzindo significativamente o tamanho:

```bash
flutter build apk --release --split-per-abi
```

**Localização:** `build/app/outputs/flutter-apk/`

**APKs gerados:**
- `app-armeabi-v7a-release.apk` (~10.6 MB) - Celulares ARM 32-bit
- `app-arm64-v8a-release.apk` (~11.0 MB) - Celulares ARM 64-bit (maioria dos celulares modernos) ⭐
- `app-x86_64-release.apk` (~11.2 MB) - Emuladores e tablets x86

**Vantagens:**
- Redução de ~60% no tamanho do APK
- Instalação mais rápida
- Menor uso de espaço no dispositivo

**Qual APK usar?**
- **Para a maioria dos celulares modernos:** `app-arm64-v8a-release.apk`
- **Para celulares mais antigos:** `app-armeabi-v7a-release.apk`
- **Para emuladores:** `app-x86_64-release.apk`

### Processo Completo de Build

```bash
# 1. Limpar build anterior (opcional, mas recomendado)
flutter clean

# 2. Atualizar dependências
flutter pub get

# 3. Gerar APK release otimizado
flutter build apk --release --split-per-abi

# 4. (Opcional) Instalar diretamente no dispositivo conectado
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

### Instalação no Dispositivo

#### Via USB (ADB)

1. Conecte o dispositivo via USB
2. Ative "Depuração USB" nas opções de desenvolvedor
3. Execute:

```bash
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

#### Instalação Manual

1. Copie o arquivo APK para o dispositivo
2. Abra o arquivo no dispositivo
3. Permita instalação de fontes desconhecidas (se solicitado)
4. Instale o aplicativo

### Verificar Tamanho dos APKs

**Windows PowerShell:**
```powershell
Get-Item build\app\outputs\flutter-apk\*.apk | Select-Object Name, @{Name="Size(MB)";Expression={[math]::Round($_.Length/1MB, 2)}}
```

**Linux/Mac:**
```bash
ls -lh build/app/outputs/flutter-apk/*.apk
```

## 📁 Estrutura do Projeto

```
lib/
├── core/                    # Configurações e utilitários
│   ├── constants/          # Constantes do app
│   ├── di/                 # Injeção de dependências
│   ├── theme/              # Temas (claro/escuro)
│   ├── utils/              # Utilitários
│   └── widgets/            # Widgets reutilizáveis
├── data/                    # Camada de dados
│   ├── datasources/        # Fontes de dados (local/remoto)
│   ├── models/             # Modelos de dados
│   └── repositories/       # Implementação dos repositórios
├── domain/                  # Camada de domínio
│   ├── entities/           # Entidades de negócio
│   ├── repositories/       # Interfaces dos repositórios
│   └── usecases/           # Casos de uso
└── presentation/            # Camada de apresentação
    ├── providers/          # Providers Riverpod
    ├── screens/            # Telas do app
    └── widgets/            # Widgets específicos da UI
```

## 🎯 Como Usar

1. **Adicionar Servidor**
   - Acesse a tela "Servidores"
   - Clique em "Adicionar Servidor"
   - Cole a URL M3U do seu servidor IPTV
   - O app extrairá automaticamente as credenciais

2. **Sincronizar Conteúdos**
   - No Dashboard, clique no card do servidor
   - Selecione "Sincronizar"
   - Aguarde o processo de sincronização
   - Todos os canais, filmes e séries serão baixados

3. **Explorar Conteúdos**
   - Use as abas inferiores para navegar entre Canais, Filmes e Séries
   - Use a barra de busca para encontrar conteúdo específico
   - Filtre por servidor usando o dropdown
   - Alterne entre visualização em lista ou grid usando o ícone no AppBar

4. **Copiar Categorias**
   - Toque em qualquer item para copiar o nome da categoria
   - Útil para usar em players IPTV externos

## 🔧 Otimizações Implementadas

- **Minificação e ofuscação** com ProGuard/R8
- **Remoção de recursos não utilizados**
- **Split APKs** por arquitetura
- **Tree-shaking** de ícones Material
- **Lazy loading** de telas e dados

## 🐛 Troubleshooting

### Erro ao gerar APK Release

Se encontrar erros relacionados ao ProGuard/R8, verifique se o arquivo `android/app/proguard-rules.pro` contém todas as regras necessárias.

### App não abre no dispositivo

1. Verifique se o dispositivo tem permissões de instalação de apps desconhecidos
2. Certifique-se de usar o APK correto para a arquitetura do dispositivo
3. Verifique os logs com: `adb logcat | grep flutter`

### Erro de permissões

O app requer as seguintes permissões:
- `INTERNET` - Para comunicação com servidores IPTV
- `ACCESS_NETWORK_STATE` - Para verificar conectividade

## 📝 Licença

Este projeto está sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

## 🤝 Contribuindo

Contribuições são bem-vindas! Sinta-se à vontade para:

1. Fazer um Fork do projeto
2. Criar uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abrir um Pull Request

## 📧 Contato

Para dúvidas ou sugestões, abra uma issue no repositório.

---

**Desenvolvido com ❤️ usando Flutter**
