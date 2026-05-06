# Dashboard - Elementos em Inglês Não Traduzidos

## Status do Dashboard
✅ **LOCALE_CODE**: Alterado para `PT_BR`

## Elementos Ainda em Inglês

### 1. **Título da Página de Login**
- **Atualmente**: "Sign in to the Saleor Dashboard"
- **Deveria ser**: "Entrar no Dashboard Saleor"
- **Arquivo**: Tradução não mapeada no arquivo `pt-BR-BvGHcxFp.js`

### 2. **Meta Description**
- **Atualmente**: "Sign in to the Saleor Dashboard to manage your orders, payments, products and more."
- **Deveria ser**: Tradução para português

### 3. **Elementos sem mapeamento encontrado**:
- `"Play with GraphQL API"` - deveria ser "Brinque com GraphQL API"
- `"See DEMO STOREFRONT"` - deveria ser "Ver Loja Demo"
- Botão "Approve" - encontrado mas não traduzido em algumas contextos
- "Tax group" - aparece em inglês mesmo com arquivo PT-BR

### 4. **Possíveis Elementos Faltando Tradução**:
- Tabelas de gestão de estoque (colunas em inglês)
- Labels de relatórios avançados
- Nomes de webhooks específicos
- Alguns campos de configuração técnica

## Ações Realizadas

### ✅ Mudança do LOCALE_CODE
```bash
# Dentro do container dashboard:
docker exec saleor-dashboard sed -i 's/LOCALE_CODE: "EN"/LOCALE_CODE: "PT_BR"/' /app/dashboard/index.html

# Reiniciar:
docker restart saleor-dashboard
```

### 📦 Dockerfile Criado
- **Arquivo**: `deployment/docker/dashboard.Dockerfile`
- **Função**: Build customizado com LOCALE_CODE permanentemente em PT_BR
- **Comando**: `docker build -f deployment/docker/dashboard.Dockerfile -t saleor-dashboard-pt:latest .`

## Como Verificar as Traduções em Falta

Para encontrar strings em inglês no dashboard:

```bash
# 1. Comparar arquivo PT-BR com EN-US:
docker exec saleor-dashboard diff -u /app/dashboard/en-CjWReHR2.js /app/dashboard/pt-BR-BvGHcxFp.js

# 2. Procurar strings em inglês que não foram traduzidas:
docker exec saleor-dashboard grep -o '"string":"[A-Z][^"]*"' /app/dashboard/pt-BR-BvGHcxFp.js | head -30

# 3. Ver todas as chaves de tradução:
docker exec saleor-dashboard grep -oE '"[A-Za-z0-9/+]+":' /app/dashboard/pt-BR-BvGHcxFp.js | sort | uniq | wc -l
```

## Próximas Etapas

1. **Adicionar strings faltando tradução** no arquivo `pt-BR-BvGHcxFp.js`
2. **Criar PR** no repositório `saleor-dashboard` com as traduções
3. **Verificar se há** variáveis de ambiente para configurar idioma dinamicamente
4. **Testar** em todos os módulos (Produtos, Pedidos, Clientes, etc.)

## Referência: Arquivo de Tradução
- **Localização no container**: `/app/dashboard/pt-BR-BvGHcxFp.js`
- **Tamanho**: ~2MB (~100k linhas comprimidas)
- **Formato**: JavaScript ES6 com exports de objetos de tradução
- **Chaves**: Hash-based (ex: `"QooeI/"`, `"PLCwT/"`)

---

**Nota**: O dashboard oficial do Saleor 3.22 vem com suporte a múltiplas línguas, mas nem todas as strings foram traduzidas para Português Brasileiro. Para uma tradução completa, seria necessário:
- Contribuir para o repositório `saleor/saleor-dashboard`
- Usar ferramentas como Crowdin para gerenciar traduções coletivas
- Criar um fork customizado com tradução completa
