# Como funciona a voz (ditado e notas de voz)

Arquivo GERADO: resume a documentacao real, que esta em `reais/docs/voice.md`,
`reais/docs/calls-texts-notifications.md` (secao "Voice and audio"),
`reais/docs/media.md`, `reais/docs/client-surfaces.md` (Dictation) e nas
skills `reais/skills/spoken-audio/SKILL.md` e
`reais/skills/transcribe-recordings/SKILL.md`.

## O que acontece quando voce fala

- **Ditado (microfone do compositor):** falar vira mensagem de texto.
- **Nota de voz:** voce grava o audio, envia, e ele e transcrito como qualquer
  outra mensagem. A transcricao acontece DEPOIS de voce falar, nao enquanto
  voce fala: primeiro o audio e gravado e enviado, depois ele vira texto.
- **O que chega ao agente:** so o texto. O agente nunca recebe o audio.
- **Conversa de voz ao vivo** (falar e ouvir na hora, como uma ligacao): nao
  esta disponivel nesta conta.
- **Sem escuta ambiente:** a entrada de voz e sempre iniciada pelo usuario.
  O agente nao liga o microfone sozinho e nao escuta em segundo plano.
- **Limite:** o caminho automatico de notas de voz cobre ate cerca de 8 MB;
  gravacoes maiores precisam ser divididas.

## O que a documentacao NAO diz

Qual motor ou modelo faz a transcricao e se ela roda no celular ou nos
servidores. Isso nao esta especificado nos documentos disponiveis, entao nao
foi afirmado aqui.

## A voz do agente (o caminho inverso)

O agente pode gerar audio falado a partir de texto (text-to-speech), inclusive
podcast com varias vozes. Isso e a skill `spoken-audio`, diferente da
transcricao da sua voz.
