# Saleor Production Deployment

Este guia descreve como rodar o Saleor em produção nesta máquina com backend supervisionado, reverse proxy e múltiplos serviços.

## Arquitetura

```
Client
  ↓
Nginx (reverse proxy on port 80/443)
  ├─ /graphql/ → Backend ASGI (uvicorn on 8000)
  ├─ /admin/ → Dashboard (nginx on 9001)
  └─ / → Storefront (nginx on 3000)
```

## Pré-requisitos

- PostgreSQL 16 running on `localhost:5433`
- Redis running on `localhost:6379`
- Python 3.12 virtual environment configured in `.venv/`
- Docker (para dashboard e storefront containers)

## Passos de Deploy

### 1. Backend ASGI (systemd)

```bash
# Instalar o serviço systemd
sudo cp deployment/systemd/saleor-backend.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable saleor-backend

# Editar variáveis de ambiente
nano .env.prod

# Iniciar o serviço
sudo systemctl start saleor-backend

# Verificar status
sudo systemctl status saleor-backend

# Healthcheck
curl http://127.0.0.1:8000/health/
```

### 2. Dashboard (Docker)

```bash
docker-compose -f docker-compose.prod.yml up -d dashboard
```

O dashboard roda em `http://localhost:9001` com `API_URL=http://host.docker.internal:8000/graphql/`.

### 3. Storefront (Docker)

```bash
docker-compose -f docker-compose.prod.yml up -d storefront
```

O storefront (placeholder) roda em `http://localhost:3000`. Substitua pelo seu app real.

### 4. Nginx Reverse Proxy (Docker)

```bash
docker-compose -f docker-compose.prod.yml up -d proxy
```

O proxy roda em `localhost:80` e roteia todas as requisições. Veja [deployment/nginx/prod.conf](deployment/nginx/prod.conf).

### 5. Teste completo

```bash
# Frontend (storefront)
curl http://localhost/

# Dashboard
curl http://localhost/admin/

# GraphQL API
curl http://localhost/graphql/ -X POST -H "Content-Type: application/json" \
  -d '{"query": "{ __typename }"}'

# Healthcheck
curl http://localhost/health/
```

## Configuração para HTTPS (Let's Encrypt)

Edite o domínio em `deployment/nginx/prod.conf` (seção comentada) e rode:

```bash
sudo apt-get install certbot python3-certbot-nginx
sudo certbot certonly --nginx -d your-domain.example
```

Descomente a seção HTTPS em `deployment/nginx/prod.conf` e faça reload do nginx.

## Variáveis de Ambiente Críticas

Edite `.env.prod` com valores reais:

```bash
SECRET_KEY=<gere uma chave segura>
DEBUG=False
ALLOWED_HOSTS=<seus domínios>
ALLOWED_GRAPHQL_ORIGINS=<origens permitidas para GraphQL>
STOREFRONT_URL=<URL pública da loja>
DASHBOARD_URL=<URL pública do admin>
DATABASE_URL=<postgres connection>
CACHE_URL=<redis connection>
```

## Monitoramento

O serviço systemd reinicia automaticamente em falhas:

```bash
# Ver logs
journalctl -u saleor-backend -f

# Ver status
systemctl status saleor-backend
```

## Media Storage (Produção)

Para armazenamento de arquivos em produção, configure S3 em `saleor/settings.py`:

```python
STORAGES = {
    'default': {
        'BACKEND': 'storages.backends.s3boto3.S3Boto3Storage',
        'OPTIONS': {
            'ACCESS_KEY_ID': os.environ.get('AWS_ACCESS_KEY_ID'),
            'SECRET_ACCESS_KEY': os.environ.get('AWS_SECRET_ACCESS_KEY'),
            'STORAGE_BUCKET_NAME': os.environ.get('AWS_STORAGE_BUCKET_NAME'),
            'REGION_NAME': 'us-east-1',
        }
    },
    'staticfiles': {
        'BACKEND': 'django.contrib.staticfiles.storage.ManifestStaticFilesStorage',
    }
}
```

## Troubleshooting

### CORS errors no dashboard

Verifique `ALLOWED_GRAPHQL_ORIGINS` em `.env.prod`:
```bash
curl -i -X OPTIONS http://localhost/graphql/ -H "Origin: http://localhost:9001" -H "Access-Control-Request-Method: POST"
```

### Backend não inicia

```bash
sudo journalctl -u saleor-backend -n 50
```

### Proxy não roteia corretamente

```bash
docker logs saleor-marketplace_proxy_1
# ou verifique se backend/dashboard/storefront estão rodando
docker ps
```

## Checklist de Produção

- [ ] Secret key alterada
- [ ] DEBUG=False
- [ ] Database com backup regular
- [ ] Redis com persistência
- [ ] HTTPS configurado (Let's Encrypt)
- [ ] Backups de media (S3) configurados
- [ ] Logs centralizados
- [ ] Monitoramento de uptime (Sentry, Datadog, etc)
- [ ] Limite de rate de GraphQL
