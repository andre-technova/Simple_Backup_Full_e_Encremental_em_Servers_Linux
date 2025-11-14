# Backup Full e Incremental em Servers Linux
_by André Rodrigues – Technova STI_

Este projetinho reúne três scripts em Bash para implementar uma rotina simples e eficiente de backup em servidores Linux:

- **backup.sh** – faz backup full e incremental com logs e compactação.
- **monitor_backup_logs.sh** – varre os logs em busca de erros/avisos.
- **restore_backup.sh** – restaura um backup `.tar.gz` para um diretório informado.

A ideia é ter algo fácil de entender, adaptar e agendar no `cron` sem depender de ferramentas gigantes.

---

## Visão geral da solução

- **Backup completo (full)** sempre aos **domingos**.
- **Backup incremental** nos demais dias da semana.
- Geração de **logs separados por execução**, ex.:  
  `backup-202506111930.log`
- Logs com mais de **14 dias são compactados** automaticamente em `.gz`.
- Script de **monitoramento de logs** para identificar rapidamente problemas.
- Script de **restore** simples para restaurar qualquer backup gerado.

### Layout padrão utilizado

- Backups:  
  `/backups/`
  - `full-YYYY-MM-DD.tar.gz`
  - `incremental-YYYY-MM-DD.tar.gz`

- Logs:  
  `/var/log/backup-logs/`
  - `backup-YYYYMMDDHHMM.log`
  - Após 14 dias: `backup-YYYYMMDDHHMM.log.gz`

Esses caminhos podem ser alterados editando as variáveis no topo dos scripts.

---

## Scripts

### 1. `backup.sh`

Script principal de backup.

**Objetivos:**

- Detectar o dia da semana:
  - Domingo → backup **full**
  - Outros dias → backup **incremental**
- Gerar log dedicado por execução em `/var/log/backup-logs/`.
- Compactar logs mais antigos que 14 dias (`.gz`).

**Comportamento esperado:**

- Cria o diretório de backup (`/backups`) se não existir.
- Cria o diretório de logs (`/var/log/backup-logs`) se não existir.
- Executa `tar` com as opções configuradas (full ou incremental).
- Cria o arquivo:
  - `full-YYYY-MM-DD.tar.gz` ou
  - `incremental-YYYY-MM-DD.tar.gz`
- Registra tudo em um log com timestamp.
- Ao final, compacta logs mais velhos que 14 dias.

> O script foi pensado para funcionar na maioria das distros Linux com `bash`, `tar`, `find` e `gzip` (Ubuntu, Debian, Rocky, RHEL, Fedora, etc.).

---

### 2. `monitor_backup_logs.sh`

Script para acompanhar o que está acontecendo com os backups via logs.

**Funcionalidades:**

- Procura logs do **dia atual** em `/var/log/backup-logs/` com prefixo `backup-YYYYMMDD`.
- Busca por ocorrências de:
  - \"error\"
  - \"warning\"
  (case insensitive).
- Checa se há **permissão de leitura** antes de processar cada log.
- Usa filtro por data (`-newermt`) para garantir que está pegando logs recentes.
- Exibe **timestamp da execução**.
- Mostra **1 linha de contexto** em volta dos erros/avisos via `grep -C1`.
- Para cada log:
  - Informa se encontrou erros/avisos (e mostra as linhas).
  - Ou indica que não há problemas.

**Configurações principais (dentro do script):**

- `LOG_DIR` – diretório dos logs (padrão: `/var/log/backup-logs`).
- `PADRAO_ERRO` – padrão buscado para erros (`error`).
- `PADRAO_WARN` – padrão buscado para avisos (`warning`).

---

### 3. `restore_backup.sh`

Script para restaurar um backup `.tar.gz` gerado pelo `backup.sh`.

**Descrição:**

- Recebe 2 parâmetros:
  1. Caminho do arquivo de backup (`.tar.gz`).
  2. Diretório destino onde o conteúdo será restaurado.
- Suporta tanto backups **full** quanto **incrementais** (o conteúdo é restaurado conforme foi compactado).

**Uso básico:**

```bash
sudo ./restore_backup.sh /caminho/para/backup.tar.gz /diretorio/de/restauracao
```

**Exemplo:**

```bash
sudo ./restore_backup.sh /backups/full-2025-06-15.tar.gz /restauracao
```

**Comportamento esperado:**

- Verifica se o arquivo de backup existe.
- Cria o diretório de restauração se ainda não existir.
- Executa `tar -xzpf` para descompactar o conteúdo preservando permissões/estrutura.
- Exibe mensagem de sucesso ou erro ao final.

---

## Pré-requisitos

- Sistema Linux com:
  - `bash`
  - `tar`
  - `gzip`
  - `find`
  - `grep`
- Acesso `root` ou via `sudo` para:
  - criar diretórios em `/backups` e `/var/log/backup-logs`
  - agendar no `crontab` do root (opcional, mas recomendado).

---

## Instalação

1. Copie os scripts para um diretório de sua preferência, por exemplo:

```bash
sudo mkdir -p /usr/local/bin
sudo cp backup.sh monitor_backup_logs.sh restore_backup.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/backup.sh /usr/local/bin/monitor_backup_logs.sh /usr/local/bin/restore_backup.sh
```

2. Garanta que os diretórios de backup e logs existem:

```bash
sudo mkdir -p /backups
sudo mkdir -p /var/log/backup-logs
```

3. Ajuste, se necessário, as variáveis no topo dos scripts (diretórios, retenção de logs, etc.).

---

## Agendando o backup (cron)

Para rodar o backup todos os dias às 2h da manhã (full no domingo, incremental nos outros dias):

```bash
sudo crontab -e
```

Adicione a linha:

```bash
0 2 * * * /usr/local/bin/backup.sh >> /var/log/backup-logs/cron-backup-$(date +\%Y\%m\%d).log 2>&1
```

> Ajuste o caminho do script se necessário.

Se quiser, você pode também agendar o monitoramento dos logs, por exemplo às 08h:

```bash
0 8 * * * /usr/local/bin/monitor_backup_logs.sh >> /var/log/backup-logs/monitor-$(date +\%Y\%m\%d).log 2>&1
```

---

## Uso rápido

### Rodar backup manualmente

```bash
sudo /usr/local/bin/backup.sh
```

### Monitorar os logs de backup do dia

```bash
sudo /usr/local/bin/monitor_backup_logs.sh
```

### Restaurar um backup

```bash
sudo /usr/local/bin/restore_backup.sh /backups/full-2025-06-15.tar.gz /restauracao
```

---

## Créditos

- **Autor / Manutenção:**  
  **André Rodrigues – Technova STI**  
  Automação de backup full e incremental em servidores Linux, com monitoramento de logs e rotina simples de restauração.  
  📧 E-mail: [andre.lr@outlook.com](mailto:andre.lr@outlook.com) / [technova.sti@outlook.com](mailto:technova.sti@outlook.com)  
  🔗 LinkedIn: [linkedin.com/in/andrerodrigues1979](https://www.linkedin.com/in/andrerodrigues1979/)

Sugestões, issues e melhorias são bem-vindos. A ideia é que este projeto sirva como base para rotinas de backup simples, auditáveis e fáceis de adaptar para ambientes reais.
