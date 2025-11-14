## Script de Restauração de Backup em servidores Linux
##
## Descrição:
##
## Script simples para restaurar backups gerados pelo script principal de backup.
## Suporta restauração de arquivos `.tar.gz` completos ou incrementais, para um diretório especificado.
##
## Instruções rápidas:
## - Salve o script em: /usr/local/bin/restore_backup.sh
## - Dê permissão de execução com o comando: sudo chmod +x /usr/local/bin/restore_backup.sh
##
## Uso:
## sudo ./restore_backup.sh /caminho/para/backup.tar.gz /diretório/de/restauração
## 
## Como usar:
## sudo ./restore_backup.sh /backups/full-2025-06-15.tar.gz /restauracao
##
## | Parâmetro                     | Descrição                                              |
## | ----------------------------- | ------------------------------------------------------ |
## | `/caminho/para/backup.tar.gz` | Caminho completo do arquivo de backup a restaurar      |
## | `/diretório/de/restauração`   | Diretório onde os arquivos serão extraídos/restaurados |
##===========================================================================================
##
## Comportamento esperado:
## - Verifica se o arquivo de backup existe.
## - Cria o diretório de restauração caso não exista.
## - Descompacta o backup no diretório informado, preservando permissões e estrutura.
## - Exibe mensagem de sucesso ou erro.

#!/bin/bash

if [ $# -ne 2 ]; then
  echo "Uso: $0 /caminho/para/backup.tar.gz /diretório/de/restauração"
  exit 1
fi

BACKUP_ARQUIVO="$1"
DIR_RESTAURO="$2"

if [ ! -f "$BACKUP_ARQUIVO" ]; then
  echo "Arquivo de backup não encontrado: $BACKUP_ARQUIVO"
  exit 2
fi

if [ ! -d "$DIR_RESTAURO" ]; then
  echo "Diretório de restauração não existe. Criando: $DIR_RESTAURO"
  mkdir -p "$DIR_RESTAURO"
fi

echo "Restaurando backup $BACKUP_ARQUIVO para $DIR_RESTAURO ..."
tar -xzpf "$BACKUP_ARQUIVO" -C "$DIR_RESTAURO"
RET=$?

if [ $RET -eq 0 ]; then
  echo "Restauração concluída com sucesso."
else
  echo "Erro durante a restauração."
fi

exit $RET
