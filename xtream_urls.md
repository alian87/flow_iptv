# URLs dos Endpoints - Xtream Codes API

## Credenciais
- **Base URL:** `http://mwplay.top/player_api.php`
- **Username:** `733758722367`
- **Password:** `108500221232`

---

## Autenticação

```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232
```

---

## Categorias

### Categorias de Streams ao Vivo
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_live_categories
```

### Categorias de VOD
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_vod_categories
```

### Categorias de Séries
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_series_categories
```

---

## Streams ao Vivo

### Todos os Streams ao Vivo
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_live_streams
```

### Streams ao Vivo por Categoria
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_live_streams&category_id={CATEGORY_ID}
```

**Exemplo com category_id=1:**
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_live_streams&category_id=1
```

---

## VOD (Video on Demand)

### Todos os VODs
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_vod_streams
```

### VODs por Categoria
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_vod_streams&category_id={CATEGORY_ID}
```

**Exemplo com category_id=5:**
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_vod_streams&category_id=5
```

---

## Séries

### Todas as Séries
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_series
```

### Séries por Categoria
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_series&category_id={CATEGORY_ID}
```

**Exemplo com category_id=3:**
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_series&category_id=3
```

### Informações de uma Série Específica
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_series_info&series_id={SERIES_ID}
```

**Exemplo com series_id=100:**
```
http://mwplay.top/player_api.php?username=733758722367&password=108500221232&action=get_series_info&series_id=100
```

---

## URLs para Streaming

### Live Stream
```
http://mwplay.top/live/{username}/{password}/{stream_id}.{format}
```

**Exemplo:**
```
http://mwplay.top/live/733758722367/108500221232/12345.ts
```

### VOD Stream
```
http://mwplay.top/movie/{username}/{password}/{stream_id}.{format}
```

**Exemplo:**
```
http://mwplay.top/movie/733758722367/108500221232/67890.mp4
```

### Série/Episódio
```
http://mwplay.top/series/{username}/{password}/{stream_id}.{format}
```

**Exemplo:**
```
http://mwplay.top/series/733758722367/108500221232/54321.mp4
```

---

## Notas

- Substitua `{CATEGORY_ID}` pelo ID da categoria desejada
- Substitua `{SERIES_ID}` pelo ID da série desejada
- Substitua `{stream_id}` pelo ID do stream/vídeo/episódio
- Os formatos comuns são: `.ts`, `.m3u8`, `.mp4`, `.mkv`
- Todas as URLs podem ser testadas diretamente no navegador ou via ferramentas como Postman/cURL