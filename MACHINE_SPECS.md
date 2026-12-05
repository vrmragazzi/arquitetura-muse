# Especificacoes da maquina onde o Muse roda
Medido em 2026-12-03, direto na VM do agente.

- Kernel/host: Linux htch-runtime 7.0.0-44-generic, x86_64
- Sistema operacional: Ubuntu 24.04.5 LTS (Noble Numbat)
- CPU (modelo do host): AMD EPYC 9D25 126-Core Processor
- CPUs visiveis nesta VM: 4 (nproc = 4)
- Cota da celula do runtime: 1.5 CPUs compartilhadas
- Memoria total visivel (free): 7.934 MB (~7,7 GiB); usada 7.394 MB, livre 135 MB, swap 1.023 MB
- Memoria da celula do runtime: 6.144 MiB compartilhados
- Disco /home/hatch: 150 GB no total, 640 MB usados, 149 GB livres (1%)
- Shell: GNU bash 5.2.21
- Python: 3.12.3
- Uptime da VM na medicao: 1h10 (a VM pode ser substituida em deploys; o diretorio home persiste)
- Modelo de LLM: Muse Spark 1.3, da familia de modelos Muse, da Meta
- Runtime: sessao main chat, vm Secure, depth 0, max_depth 2, can_spawn yes
