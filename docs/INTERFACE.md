# A interface do Muse (o aplicativo)

Este arquivo e GERADO: foi escrito para explicar a interface. Ele nao e um
arquivo original do sistema. Os arquivos reais sobre a interface estao em
`reais/docs/` (principalmente `client-surfaces.md`, `spaces.md`, `feed.md`,
`ideas.md`, `calls-texts-notifications.md`, `voice.md` e
`files-and-library.md`).

## As duas metades

O Muse tem duas metades separadas:

1. **O agente**, que roda numa maquina virtual Linux na nuvem da Meta.
   E o que este pacote documenta: alma, memoria, skills, conectores,
   subagentes, crons, modelo e especificacoes da maquina. Os arquivos dele
   estao em `reais/`.
2. **O aplicativo**, que e a tela que voce usa: app de iOS, app de Android,
   web em muse.ai e app de Mac. E por ele que voce conversa com o agente,
   ve os arquivos, aprova acoes e acompanha o navegador ao vivo.

## O que tem no aplicativo

- **Chat**: a conversa principal, persistente, com o agente.
- **Side chats**: conversas separadas por assunto.
- **Biblioteca (Library)**: onde ficam os artefatos, midias e arquivos.
- **Feed**: posts curtos escritos pelo agente numa agenda.
- **Ideias (Ideas)**: sugestoes do que construir ou fazer.
- **Metas (Goals)**: objetivos de longo prazo com plano e progresso.
- **Navegador ao vivo**: voce ve o que o agente esta fazendo no navegador
  e pode assumir o controle.
- **Aprovacoes**: fila de acoes que pedem sua autorizacao antes de executar.
- **Canais**: WhatsApp e outros canais de conversa com o agente.

## Espacos (Spaces)

Espacos sao paginas e aplicativos web que o agente constroi para voce. Eles
ficam na barra lateral ou na Biblioteca. Um espaco e conteudo GERADO pelo
agente (o exemplo que vem instalado e o tutorial animado de boas-vindas),
nao e codigo original do Muse.

## O limite honesto

O codigo-fonte do aplicativo Muse (o app de iOS, Android, web e Mac) NAO
esta nesta maquina virtual e NAO esta neste pacote: e codigo proprietario
da Meta. O que existe aqui e a documentacao sobre as telas e o comportamento
(`reais/docs/client-surfaces.md` e os demais), nao o codigo delas.

O mesmo vale para o codigo-fonte do servico do agente e para os parametros
internos do modelo: nao estao aqui e nao sao publicos.
