# Configuração da Logo - FlowIPTV

## ✅ Alterações Realizadas

O nome do aplicativo foi alterado para **FlowIPTV** nos seguintes arquivos:
- ✅ `android/app/src/main/AndroidManifest.xml` - Nome exibido no Android
- ✅ `ios/Runner/Info.plist` - Nome exibido no iOS
- ✅ `lib/main.dart` - Título do app
- ✅ `lib/presentation/screens/about/about_screen.dart` - Tela Sobre
- ✅ `lib/presentation/screens/dashboard/dashboard_screen.dart` - Menu drawer

## 📁 Onde Colocar a Logo

### 1. Logo Principal (para uso no app)
Coloque sua logo em:
```
assets/images/logo.png
```

**Especificações recomendadas:**
- Formato: PNG
- Tamanho: 512x512 pixels (ou maior, formato quadrado)
- Fundo: Transparente (preferencial)
- Qualidade: Alta resolução

### 2. Ícones do Aplicativo (Android)

Substitua os arquivos em:
```
android/app/src/main/res/mipmap-*/ic_launcher.png
```

**Tamanhos necessários:**
- `mipmap-mdpi/ic_launcher.png` → 48x48 pixels
- `mipmap-hdpi/ic_launcher.png` → 72x72 pixels
- `mipmap-xhdpi/ic_launcher.png` → 96x96 pixels
- `mipmap-xxhdpi/ic_launcher.png` → 144x144 pixels
- `mipmap-xxxhdpi/ic_launcher.png` → 192x192 pixels

### 3. Ícones do Aplicativo (iOS)

Substitua os arquivos em:
```
ios/Runner/Assets.xcassets/AppIcon.appiconset/
```

**Tamanhos necessários:**
- `Icon-App-20x20@1x.png` → 20x20
- `Icon-App-20x20@2x.png` → 40x40
- `Icon-App-20x20@3x.png` → 60x60
- `Icon-App-29x29@1x.png` → 29x29
- `Icon-App-29x29@2x.png` → 58x58
- `Icon-App-29x29@3x.png` → 87x87
- `Icon-App-40x40@1x.png` → 40x40
- `Icon-App-40x40@2x.png` → 80x80
- `Icon-App-40x40@3x.png` → 120x120
- `Icon-App-60x60@2x.png` → 120x120
- `Icon-App-60x60@3x.png` → 180x180
- `Icon-App-76x76@1x.png` → 76x76
- `Icon-App-76x76@2x.png` → 152x152
- `Icon-App-83.5x83.5@2x.png` → 167x167
- `Icon-App-1024x1024@1x.png` → 1024x1024

## 🛠️ Ferramentas Recomendadas

### ⭐ Opção 1: Geradores Online (Mais Fácil e Rápido)

#### **appicon.co** (Recomendado)
- **URL**: https://appicon.co/
- **Como usar**:
  1. Acesse o site
  2. Faça upload da sua logo (1024x1024 pixels recomendado)
  3. Escolha "Android" e/ou "iOS"
  4. Clique em "Generate"
  5. Baixe o arquivo ZIP gerado
  6. Extraia e substitua os arquivos nas pastas correspondentes

#### **icon.kitchen** (Alternativa)
- **URL**: https://icon.kitchen/
- **Como usar**:
  1. Acesse o site
  2. Faça upload da sua logo
  3. Configure as opções (Android/iOS)
  4. Baixe o pacote gerado
  5. Extraia e substitua os arquivos

#### **makeappicon.com**
- **URL**: https://makeappicon.com/
- **Como usar**: Similar aos anteriores, interface simples

### ⚡ Opção 2: Flutter Package (Automático - RECOMENDADO)

Esta é a forma mais fácil e automática! O Flutter gera todos os tamanhos automaticamente.

**Passo 1**: Adicione ao `pubspec.yaml` na seção `dev_dependencies`:
```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1
```

**Passo 2**: Adicione a configuração no final do `pubspec.yaml`:
```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/logo.png"
  adaptive_icon_background: "#000000"  # Cor de fundo preta (opcional)
  adaptive_icon_foreground: "assets/images/logo.png"
```

**Passo 3**: Execute os comandos:
```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

**Pronto!** Todos os ícones serão gerados automaticamente nos tamanhos corretos! 🎉

## 📝 Próximos Passos

1. **Coloque sua logo** em `assets/images/logo.png`
2. **Gere os ícones** usando uma das ferramentas acima
3. **Substitua os ícones** nas pastas do Android e iOS
4. **Execute** `flutter pub get` para atualizar os assets
5. **Teste** o aplicativo para verificar se tudo está funcionando

## ⚠️ Importante

- Após adicionar a logo em `assets/images/logo.png`, execute `flutter pub get`
- A logo aparecerá na tela "Sobre" automaticamente
- Os ícones do aplicativo precisam ser substituídos manualmente ou gerados com as ferramentas acima

