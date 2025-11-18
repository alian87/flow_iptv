# Logo do Aplicativo

## Como adicionar a logo:

1. **Coloque sua logo aqui**:
   - Nome do arquivo: `logo.png`
   - Tamanho recomendado: 512x512 pixels (ou maior, em formato quadrado)
   - Formato: PNG com fundo transparente (preferencial)

2. **Após adicionar a logo**, você precisará gerar os ícones para Android e iOS:

### Para Android:
   - Substitua os arquivos em `android/app/src/main/res/mipmap-*/ic_launcher.png`
   - Tamanhos necessários:
     - mipmap-mdpi: 48x48
     - mipmap-hdpi: 72x72
     - mipmap-xhdpi: 96x96
     - mipmap-xxhdpi: 144x144
     - mipmap-xxxhdpi: 192x192

### Para iOS:
   - Substitua os arquivos em `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
   - Tamanhos necessários (veja o Contents.json para referência):
     - 20x20 (@1x, @2x, @3x)
     - 29x29 (@1x, @2x, @3x)
     - 40x40 (@1x, @2x, @3x)
     - 60x60 (@2x, @3x)
     - 76x76 (@1x, @2x)
     - 83.5x83.5 (@2x)
     - 1024x1024 (@1x)

### Ferramentas úteis:
   - Use ferramentas online como https://appicon.co/ ou https://icon.kitchen/ para gerar todos os tamanhos automaticamente
   - Ou use o Flutter package `flutter_launcher_icons` para gerar automaticamente

