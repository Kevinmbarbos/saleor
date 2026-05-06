# Brief padrão para pedir trabalho ao agente

Use este formato para acelerar respostas e reduzir retrabalho.

## Objetivo
- O que precisa ficar pronto.

## Escopo
- O que pode ser alterado.
- O que não pode ser mexido.

## Restrições
- Portas, serviços, stack, compatibilidade, prazo, linguagem.

## Erro / evidência
- Logs, screenshot, URL, endpoint, stacktrace, comportamento atual.

## Critério de pronto
- Como saber que terminou certo.
- O que precisa ser validado.

## Exemplo curto
Objetivo: corrigir login do admin.
Escopo: frontend do dashboard e proxy nginx.
Restrições: manter backend atual e não quebrar storefront.
Erro: MIME type text/html para arquivos JS.
Pronto quando: /admin abrir sem erro e assets carregarem com 200.
