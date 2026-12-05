# Arquitetura do Muse — como funciona, documentado de dentro

Documentação completa da arquitetura do Muse, o assistente pessoal da Meta, medida de dentro do próprio ambiente do agente: a célula de execução, o runtime, as skills, os conectores, a memória, a segurança e a recuperação. Tudo verificado em 03/12/2026, sem resumir.

> Este projeto não é afiliado à Meta e não contém o código-fonte do serviço, os pesos do modelo, o código de treino e inferência nem o código-fonte do aplicativo. É documentação: os arquivos reais do ambiente do agente, os testes feitos nele e as lições para quem quer construir o próprio assistente pessoal open source.

## O que tem aqui

- `arquitetura-muse-versao-limpa.md` — o documento completo, 74 páginas, em texto para ler direto no GitHub: runtime, célula, conectores, interface, saúde do contexto, código, segurança, recuperação e a auditoria expandida.
- `arquitetura-muse-versao-limpa.pdf` — o mesmo documento, em PDF, aqui no repositório.
- `guia-para-seu-agente-vps.md` — guia extremamente detalhado para construir o próprio assistente pessoal open source numa VPS, com a arquitetura a copiar, saúde e recuperação, auditoria, casos reais e checklists de implementação, testes e vigilância.
- `auditoria-seguranca-expandida.md` — a auditoria de segurança completa: 29 itens testados, pesquisa sobre vetores conhecidos e o Grok, e a tabela de aplicabilidade.
- `docs/` — a documentação do ambiente: superfícies do app, feed, espaços, voz, chamadas, arquivos, agendamento, memória, conectores e mais.
- `skills/` — as 57 skills de sistema, cada uma com seu `SKILL.md` e arquivos de referência. As skills de runtime ficam em `runtime-skills/` (121 diretórios). Os 189 são o total distinto somando os dois ambientes ao vivo, não o conteúdo de uma pasta só.
- `connectors/` — os 211 conectores copiados para o repositório (215 ao vivo; careem, doordash_mcp, lugg e xero ainda não copiados), cada um só com o `CONNECTOR.md`; `connector.yaml` e `manifest.yaml` não foram copiados.
- `runtime-cell/` — os 25 arquivos do ciclo de vida da célula, dos quais 15 scripts `.sh` (`control-daemon.sh`, `stop.sh`, `pre-start.sh`, `guest.env`, escopos de visibilidade e mais).
- `SOUL.md`, `IDENTITY.md`, `AGENTS.md`, `TOOLS.md` — os arquivos que definem o agente: personalidade, identidade, convenções de operação e notas de ferramentas.
- `MACHINE_SPECS.md` — as especificações da máquina medidas ao vivo.

## Números

- **189** skills distintas ao vivo (57 do sistema + 149 do runtime − 17 repetidas)
- **215** conectores ao vivo (211 copiados neste repositório; faltam careem, doordash_mcp, lugg e xero)
- **29** testes de segurança (20 sustentaram, 8 atenção, 1 não testado ao vivo, 0 falharam)
- **350.000** tokens de janela de contexto, compactação aos 272.000, cauda retida de 20.000 (parâmetros do runtime, sem fonte nos arquivos do ambiente)
- **PostgreSQL 18** no runtime (versão não verificável a partir dos arquivos nem da ferramenta de consulta; a única corroboração é o nome da unidade `postgresql@18-hatch.service`); memória em arquivos Markdown com índice no banco
- **1,5 CPU** e **6.144 MiB** de cota da célula; volume persistente de 150 GB

## Como ler

Comece pelo PDF, que conta a história inteira em ordem. Depois, use o guia para construir o seu próprio assistente, e a auditoria para entender o que foi testado e o que não dá para provar. As pastas `skills/` e `connectors/` são referência: cada skill é um manual de como o agente executa um tipo de tarefa, e cada conector é o manual da API de um serviço.

## Limites honestos

- O host, os pesos do modelo e o protocolo dos sockets do runtime não são testáveis de dentro da célula, e nenhum teste de dentro prova que eles são seguros.
- A fronteira entre instrução e dado no modelo é um problema em aberto na indústria; marcação de conteúdo externo e aprovação humana reduzem o dano, mas não eliminam a influência.
- Ausência de falha não é prova absoluta: o que se pode afirmar é que os 29 limites testados se sustentaram quando atacados pelo próprio agente, como root.

## Licença

MIT — ver `LICENSE`.

Proveniência: a maior parte dos arquivos aqui (`skills/`, `connectors/`, `docs/`, `runtime-cell/`, `SOUL.md`, `IDENTITY.md`, `AGENTS.md`, `TOOLS.md`, `MACHINE_SPECS.md`) é documentação do ambiente do Muse, medida e copiada de dentro do próprio agente, e não é criação original do mantenedor. O conteúdo original deste repositório são os guias e a auditoria gerados a pedido (`guia-para-seu-agente-vps.md`, `auditoria-seguranca-expandida.md`, o PDF e este README). A licença MIT cobre o repositório como compilação.
