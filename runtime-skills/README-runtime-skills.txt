# Skills do runtime (/opt/hatch/skills) - versao limpa, para estudo

149 entradas. A maioria sao atalhos (symlinks) para dois lugares:
- 109 apontam para /opt/hatch/connectors/<nome> (a skill de cada conector)
- 30 apontam para /opt/muse/skills/<nome> (skills do sistema ja no zip limpo)
- 10 sao pastas reais (artifacts, audio, booking, connections e outras)

24 atalhos estao quebrados (o conector de destino nao esta instalado nesta
maquina) e nao puderam ser incluidos. O conteudo incluido aqui e o que foi
possivel resolver.

O QUE FICOU DE FORA: pastas node_modules/ e dist/ (dependencias compiladas e
bibliotecas de terceiros, como o compilador TypeScript e modulos nativos -
nao sao conteudo de estudo, so peso).

Nao ha dados pessoais aqui: sao arquivos do sistema, iguais para todo usuario.
