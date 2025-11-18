# Como Capturar Logs do App para Debug

## Passo 1: Conectar o Dispositivo

1. Conecte o celular via USB ao computador
2. Ative o "Modo Desenvolvedor" no celular (se ainda não estiver ativo)
3. Ative a "Depuração USB" nas opções de desenvolvedor

## Passo 2: Verificar se o dispositivo está conectado

Execute no terminal:
```bash
adb devices
```

Você deve ver seu dispositivo listado.

## Passo 3: Capturar Logs

### Opção A: Logs em tempo real (recomendado)

Execute no terminal:
```bash
adb logcat | findstr /i "flutter flowiptv error exception"
```

Ou para ver TODOS os logs do Flutter:
```bash
adb logcat | findstr /i "flutter"
```

### Opção B: Salvar logs em arquivo

```bash
adb logcat > app_logs.txt
```

Depois, abra o arquivo `app_logs.txt` e procure por:
- "ERRO"
- "Erro"
- "Exception"
- "Error"
- "Crash"
- "FATAL"

## Passo 4: Executar o App

1. Abra o app no celular
2. Observe os logs no terminal
3. Quando o app crashar, você verá o erro exato nos logs

## O que procurar nos logs:

Procure por mensagens que começam com:
- `=== ERRO CRÍTICO`
- `ERRO ao inicializar banco de dados`
- `ERRO ao criar AppDatabase`
- `Erro Flutter:`
- `Erro não capturado:`

## Enviar os logs

Copie as últimas 50-100 linhas dos logs que aparecem quando o app crasha e envie para análise.

