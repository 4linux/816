
# Backup, automação e agendamento

**Competências da aula**

* Criar e executar scripts Bash voltados à administração Linux;
* Usar variáveis, parâmetros, códigos de retorno, testes e validações simples;
* Validar scripts com `bash -n` e conhecer o uso complementar do `shellcheck`;
* Gerar, listar, validar e restaurar backups com `tar`;
* Validar integridade de arquivos com `sha256sum`;
* Criar uma rotina real de backup para `/etc`, `/srv/703/app` e `/srv/703/shared`;
* Proteger o script contra execuções simultâneas com `flock`;
* Enviar backups da **instância de aplicações** para a **instância de operações**;
* Automatizar execução com `cron` e conhecer alternativas como `at` e `systemd timer`;
* Investigar falhas comuns de backup, restauração, `scp`, `rsync` e agendamento;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar scripts, logs e hipóteses de troubleshooting.

## Projeto da aula

Nesta aula, você vai transformar tarefas manuais em uma rotina automatizada de administração.

O objetivo será criar um processo real de backup para o ambiente do curso, usando Shell Script, `tar`, checksum, restauração de teste, envio remoto e agendamento com `cron`.

A **instância de aplicações (`sysadmin-app-server`)** será a origem dos dados e dos backups.

A **instância de operações (`sysadmin-ops-server`)** será o destino remoto das cópias de segurança e o local correto para uso do **Goose** nos checkpoints.

Ao final da aula, você terá:

* uma estrutura local de backup;
* um script `backup703.sh`;
* backups com hostname, data e compressão;
* checksum com `sha256sum`;
* restauração validada em diretório seguro;
* envio remoto para a instância de operações;
* execução agendada com `cron`;
* troubleshooting básico de falhas comuns.

#### Estrutura usada na aula

Na **instância de aplicações**:

```text
/srv/703/app
/srv/703/shared
/srv/703/backup/local
/srv/703/restore-test
```

Na **instância de operações**:

```text
/srv/703/backup-remote
```

> Nesta aula, será considerado que o usuário `admin703`, o grupo `projeto703` e o acesso SSH entre as instâncias já foram preparados nas aulas anteriores.

## Automação

Automação, para um administrador Linux, não significa criar scripts enormes. Significa transformar tarefas repetitivas em procedimentos mais consistentes, reutilizáveis e menos sujeitos a erro manual.

Nesta aula, o Shell Script será usado com um objetivo prático: criar uma rotina de backup.

Um bom script administrativo deve ter:

* interpretador definido;
* variáveis claras;
* caminhos absolutos;
* validação de entradas;
* tratamento básico de erro;
* saída legível;
* log simples;
* impacto controlado;
* proteção contra execução simultânea.

Estrutura inicial recomendada:

```bash
#!/usr/bin/env bash
set -euo pipefail
```

Explicação rápida:

* `#!/usr/bin/env bash`: executa o script com Bash;
* `set -e`: encerra se um comando falhar;
* `set -u`: trata variável não definida como erro;
* `set -o pipefail`: detecta falhas dentro de pipelines.

## Fundamentos de Shell Script

Um script Bash é um arquivo de texto com comandos executados em sequência.

Exemplo:

```bash
#!/usr/bin/env bash
echo "Curso 703"
date
hostname
```

Tornar executável:

```bash
chmod +x script.sh
```

Executar:

```bash
./script.sh
```

Ou:

```bash
bash script.sh
```

Validar sintaxe:

```bash
bash -n script.sh
echo $?
```

Se o retorno for `0`, a sintaxe básica foi aceita pelo Bash.

### Variáveis

```bash
CURSO="703"
HOST_ATUAL="$(hostname)"
DATA_ATUAL="$(date +%F)"
```

### Parâmetros e variáveis especiais

| Variável | Função                                    |
| -------- | ----------------------------------------- |
| `$0`     | nome do script                            |
| `$1`     | primeiro parâmetro                        |
| `$2`     | segundo parâmetro                         |
| `$#`     | quantidade de parâmetros                  |
| `"$@"`   | todos os parâmetros preservando separação |
| `$?`     | código de retorno do último comando       |

### Testes simples

```bash
[[ -d /etc ]]
echo $?

[[ -f /etc/passwd ]]
echo $?
```

Esses testes serão usados para validar caminhos antes de executar o backup.

### LAB 12.1 - Criar scripts simples e validar Bash

Neste **laboratório**, você vai revisar fundamentos usados no script principal da aula.

1. Para começar, logue em sua conta na GCP.

![Acessar a instância na GCP - ETAPA 1](images/login-gcp1.png)

2. Abra o **Cloud Shell**.

![Acessar a instância na GCP - ETAPA 2](images/login-gcp2.png)

> Se você ficou muito tempo sem acessar o Cloud Shell, clique no link **Autorizar**.

3. Maximize o terminal do Cloud Shell.

![Acessar a instância na GCP - ETAPA 3](images/login-gcp3.png)

4. Inicie as duas instâncias:

```bash
gcloud compute instances start sysadmin-app-server sysadmin-ops-server --zone=us-central1-c
```

5. Acesse a **instância de aplicações**:

```bash
gcloud compute ssh sysadmin-app-server --zone=us-central1-c
```

6. Abra uma nova guia no Cloud Shell, através do ícone **+**.

![Acessar a instância na GCP - ETAPA 4](images/login-gcp4.png)

7. Na nova guia, acesse a **instância de operações**:

```bash
gcloud compute ssh sysadmin-ops-server --zone=us-central1-c
```

8. Na **instância de aplicações**, crie a estrutura de scripts:

```bash
mkdir -p ~/curso703/scripts
```

9. Crie o primeiro script:

```bash
nano ~/curso703/scripts/info-sistema.sh
```

10. Adicione:

```bash
#!/usr/bin/env bash
echo "Usuário: $USER"
echo "Hostname: $(hostname)"
echo "Diretório atual: $(pwd)"
echo "Data: $(date)"
```

> Salve com CTRL + o e ENTER, e saia com CTRL + x.

11. Torne executável e execute:

```bash
chmod +x ~/curso703/scripts/info-sistema.sh
~/curso703/scripts/info-sistema.sh
bash ~/curso703/scripts/info-sistema.sh
```

12. Valide a sintaxe:

```bash
bash -n ~/curso703/scripts/info-sistema.sh
echo $?
```

13. Crie um script com parâmetros:

```bash
nano ~/curso703/scripts/parametros.sh
```

14. Adicione:

```bash
#!/usr/bin/env bash
echo "Nome do script: $0"
echo "Parâmetro 1: $1"
echo "Parâmetro 2: $2"
echo "Quantidade de parâmetros: $#"
echo "Todos os parâmetros: $*"
```

> Salve com CTRL + o e ENTER, e saia com CTRL + x.

15. Execute:

```bash
chmod +x ~/curso703/scripts/parametros.sh
~/curso703/scripts/parametros.sh Curso Linux
```

16. Crie um script de validação:

```bash
nano ~/curso703/scripts/testa-caminhos.sh
```

17. Adicione:

```bash
#!/usr/bin/env bash

[[ -d /etc ]]
echo "Retorno para /etc: $?"

[[ -d /diretorio-inexistente ]]
echo "Retorno para /diretorio-inexistente: $?"

[[ -f /etc/passwd ]]
echo "Retorno para /etc/passwd: $?"
```

> Salve com CTRL + o e ENTER, e saia com CTRL + x.

18. Execute:

```bash
chmod +x ~/curso703/scripts/testa-caminhos.sh
~/curso703/scripts/testa-caminhos.sh
```

19. Instale o `shellcheck` para análise estática de scripts de shell:

```bash
sudo apt update
sudo apt install -y shellcheck
```

20. Vamos identificar erros que fariam o script falhar ou se comportar de forma estranha:

```bash
shellcheck ~/curso703/scripts/info-sistema.sh
shellcheck ~/curso703/scripts/parametros.sh
shellcheck ~/curso703/scripts/testa-caminhos.sh
```

Objetivo:

* criar scripts Bash simples;
* usar variáveis, parâmetros e códigos de retorno;
* validar sintaxe com `bash -n`;
* preparar a base para o script real de backup.

## Backup com `tar` e validação com `sha256sum`

Empacotar e compactar são operações diferentes.

* **Empacotar**: juntar arquivos e diretórios em um único arquivo;
* **Compactar**: reduzir o tamanho do arquivo.

Nesta aula, o padrão será `.tar.gz`.

Comandos principais:

```bash
tar -cvzf arquivo.tar.gz diretorio/
tar -tvf arquivo.tar.gz
tar -xvzf arquivo.tar.gz
```

Validação de integridade:

```bash
sha256sum arquivo.tar.gz > arquivo.tar.gz.sha256
sha256sum -c arquivo.tar.gz.sha256
```

Backup confiável precisa ser:

* criado;
* listado;
* validado;
* restaurado;
* monitorado.

### LAB 12.2 - Preparar estrutura e gerar backup manual

Neste **laboratório**, você vai aprender como preparar estrutura e gerar backup manual.

1. Na **instância de aplicações**, crie a estrutura:

```bash
sudo mkdir -p /srv/703/app
sudo mkdir -p /srv/703/shared
sudo mkdir -p /srv/703/backup/local
sudo mkdir -p /srv/703/restore-test
sudo chown -R admin703:projeto703 /srv/703
```

2. Crie dados de teste:

```bash
echo "dado de teste 1" | sudo tee /srv/703/shared/dados.txt
sudo echo "config local do laboratorio" | sudo tee /srv/703/shared/ambiente.conf
sudo echo "app exemplo do curso 703" | sudo tee /srv/703/app/index.html
sudo ls -l /srv/703/shared
sudo ls -l /srv/703/app
```

3. Gere um backup manual:

```bash
sudo tar -cvzf /srv/703/backup/local/bkp_manual.tar.gz /srv/703/app /srv/703/shared
```

4. Valide:

```bash
sudo ls -lh /srv/703/backup/local
sudo tar -tvf /srv/703/backup/local/bkp_manual.tar.gz
```

5. Gere e valide checksum:

```bash
sudo sha256sum /srv/703/backup/local/bkp_manual.tar.gz | sudo tee /srv/703/backup/local/bkp_manual.tar.gz.sha256
sudo sha256sum -c /srv/703/backup/local/bkp_manual.tar.gz.sha256
```

7. Ainda na **instância de operações**, crie o destino remoto:

```bash
sudo mkdir -p /srv/703/backup-remote
sudo chown -R admin703:projeto703 /srv/703/backup-remote
ls -ld /srv/703/backup-remote
```

Objetivo:

* preparar origem e destino;
* gerar backup manual;
* validar conteúdo;
* validar integridade.

## Uso simples de `sed` na automação

O `sed` será usado de forma simples como ferramenta de alteração de configuração.

1. Na **instância de aplicações**, crie um arquivo de configuração:

```bash
sudo su - admin703
cat > /home/admin703/backup703.conf <<'EOF'
RETENTION=5
REMOTE_ENABLED=yes
EOF
```

2. Leia:

```bash
cat /home/admin703/backup703.conf
```

3. Altere a retenção:

```bash
sed -i 's/^RETENTION=.*/RETENTION=3/' /home/admin703/backup703.conf
cat /home/admin703/backup703.conf
```

4. Faça logout do usuário **admin703**.

```bash
exit
```

Objetivo:

* entender como alterar uma configuração simples;
* conectar `sed` com automação administrativa;
* preparar a ideia de parâmetros editáveis.

## Script `backup703.sh`

Agora vamos transformar o backup manual em script.

O script fará:

* criação do diretório local;
* nome com hostname e timestamp;
* backup de `/etc`, `/srv/703/app` e `/srv/703/shared`;
* geração de `.tar.gz`;
* checksum;
* log simples;
* retenção local;
* proteção com `flock`;
* envio para a **instância de operações**, se a chave SSH estiver disponível.

### Por que usar `flock`

Quando um backup passa a ser agendado, uma nova execução pode começar antes da anterior terminar.

O `flock` impede duas execuções simultâneas do mesmo script.

### LAB 12.3 - Criar e executar o script de backup

Neste **laboratório**, você vai aprender como criar e executar o script de backup.

1. Na **instância de aplicações**, crie o script:

```bash
sudo tee /opt/backup703.sh > /dev/null <<'EOF'
#!/usr/bin/env bash

LOCK_FILE="/var/lock/backup703.lock"
exec 9>"$LOCK_FILE"
if ! flock -n 9; then
  echo "[$(date +%F' '%T)] AVISO: backup703 ja esta em execucao." >&2
  exit 1
fi

HOST_SHORT="$(hostname -s)"
TS="$(date +%F_%H-%M-%S)"
BACKUP_ROOT="/srv/703/backup/local"
LOG_FILE="/var/log/backup703.log"
ARCHIVE="${BACKUP_ROOT}/backup703_${HOST_SHORT}_${TS}.tar.gz"
CHECKSUM_FILE="${ARCHIVE}.sha256"
RETENTION=5

REMOTE_USER="admin703"
REMOTE_HOST="IP_PRIVADO_OPS"
REMOTE_DIR="/srv/703/backup-remote"
SSH_KEY="/home/admin703/.ssh/703-admin"

SOURCES=(
  /etc
  /srv/703/app
  /srv/703/shared
)

mkdir -p "$BACKUP_ROOT"
echo "[$(date +%F' '%T)] Iniciando backup: $ARCHIVE" | tee -a "$LOG_FILE"

# Validação de origens
for SRC in "${SOURCES[@]}"; do
  if [[ ! -e "$SRC" ]]; then
    echo "[$(date +%F' '%T)] ERRO: origem inexistente: $SRC" | tee -a "$LOG_FILE"
    exit 1
  fi
done

# Compactação (adicionado ignore de alertas de arquivos alterados)
tar --warning=no-file-changed \
  --exclude='/srv/703/backup/local' \
  --exclude='/srv/703/restore-test' \
  -czpf "$ARCHIVE" "${SOURCES[@]}" || [ $? -eq 1 ]

sha256sum "$ARCHIVE" > "$CHECKSUM_FILE"

echo "[$(date +%F' '%T)] Backup criado com sucesso." | tee -a "$LOG_FILE"
echo "[$(date +%F' '%T)] Checksum gerado: $CHECKSUM_FILE" | tee -a "$LOG_FILE"

# Listagem curta para o log
tar -tzf "$ARCHIVE" | head -n 10 | tee -a "$LOG_FILE"

# Retenção
OLD_FILES=$(ls -1t "${BACKUP_ROOT}"/backup703_"${HOST_SHORT}"_*.tar.gz 2>/dev/null | tail -n +$((RETENTION + 1)) || true)
if [[ -n "$OLD_FILES" ]]; then
  echo "[$(date +%F' '%T)] Aplicando retencao local." | tee -a "$LOG_FILE"
  echo "$OLD_FILES" | xargs -r rm -f
fi

# Envio Remoto
if [[ -f "$SSH_KEY" ]]; then
  echo "[$(date +%F' '%T)] Enviando backup para ${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_DIR}" | tee -a "$LOG_FILE"
  scp -i "$SSH_KEY" -o StrictHostKeyChecking=no "$ARCHIVE" "$CHECKSUM_FILE" "${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_DIR}/"
  if [ $? -eq 0 ]; then
    echo "[$(date +%F' '%T)] Envio remoto concluido." | tee -a "$LOG_FILE"
  else
    echo "[$(date +%F' '%T)] ERRO no envio via SCP." | tee -a "$LOG_FILE"
  fi
else
  echo "[$(date +%F' '%T)] AVISO: chave SSH nao encontrada em $SSH_KEY." | tee -a "$LOG_FILE"
fi

echo "[$(date +%F' '%T)] Processo finalizado." | tee -a "$LOG_FILE"
EOF

sudo cat /opt/backup703.sh
sudo less /opt/backup703.sh
```

2. Na **instância de operações**, descubra o IP privado.

```bash
hostname -I
```

3. Retorne a **instância de aplicações**, e atualize o script:

```bash
export IP_PRIVADO_OPS="IP privado da instância de operações"
echo $IP_PRIVADO_OPS
sudo sed -i "s/IP_PRIVADO_OPS/$IP_PRIVADO_OPS/" /opt/backup703.sh
grep REMOTE_HOST /opt/backup703.sh
```

4. Ajuste a permissão:

```bash
sudo chmod 755 /opt/backup703.sh
```

5. Valide sintaxe:

```bash
sudo bash -n /opt/backup703.sh
echo $?
```

6. Execute:

```bash
sudo /opt/backup703.sh
```

7. Valide arquivos e log:

```bash
sudo ls -lh /srv/703/backup/local
tail -n 30 /var/log/backup703.log
```

8. Valide conteúdo:

```bash
sudo bash -c 'tar -tzf /srv/703/backup/local/backup703_$(hostname -s)_*.tar.gz' | head -n 30
```

9. Valide checksum do backup mais recente:

```bash
ARQ=$(sudo bash -c 'ls -1t /srv/703/backup/local/backup703_$(hostname -s)_*.tar.gz' | head -n 1)
sudo sha256sum -c "${ARQ}.sha256"
```

10. Verifique se o backup remoto foi gravado.

```bash
sudo su - admin703
ssh -i .ssh/703-admin admin703@IP_PUBLICO_DA_INSTANCIA_DE_OPERACOES ls /srv/703/backup-remote/
```

Objetivo:

* criar um script real de backup;
* usar variáveis, validações, log, checksum, retenção e `flock`;
* validar sintaxe, conteúdo e integridade.

#### Checkpoint com Goose - script de backup

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Inicie o Goose:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique em poucas linhas o que fazem estas linhas em um script Bash:

#!/usr/bin/env bash
set -euo pipefail
```

**Opção 2**

```text
Não execute comandos.

Explique por que um script de backup usa variáveis como BACKUP_ROOT, ARCHIVE, CHECKSUM_FILE e RETENTION.
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta por que usamos flock em um script de backup agendado.
```

Exemplo de resposta para a **opção 1**:

```text
Aqui está a explicação:

*   **`#!/usr/bin/env bash`**: É o *shebang*. Ele indica que o script deve ser executado pelo interpretador Bash. O uso do `/usr/bin/env` torna o script mais portátil, pois ele busca o caminho do executável do Bash no `PATH` do sistema, em vez de assumir que ele está em um local fixo (como `/bin/bash`).

*   **`set -euo pipefail`**: Ativa o "modo estrito" do Bash para tornar o script mais seguro e evitar erros silenciosos:
    *   **`-e`**: Faz o script encerrar imediatamente se qualquer comando retornar um erro (status diferente de zero).
    *   **`-u`**: Faz o script encerrar se você tentar usar uma variável que não foi definida.
    *   **`-o pipefail`**: Garante que, em sequências de comandos ligados por pipes (`|`), o erro de qualquer comando da corrente seja detectado, e não apenas o do último comando.
```

3. Para sair do Goose:

```bash
exit
```

## Restauração em diretório de teste

Backup confiável precisa ser restaurável.

A restauração será feita em uma área segura:

```text
/srv/703/restore-test
```

Assim, os arquivos reais do sistema não serão sobrescritos.

### LAB 12.4 - Restaurar backup em área segura

Neste **laboratório**, você vai aprender como restaurar backup em área segura.

1. Na **instância de aplicações**, limpe a área de teste:

```bash
sudo rm -rf /srv/703/restore-test/*
```

2. Localize o backup mais recente:

```bash
ULTIMO_BACKUP=$(sudo bash -c 'ls -1t /srv/703/backup/local/backup703_$(hostname -s)_*.tar.gz' | head -n 1)
echo "$ULTIMO_BACKUP"
```

3. Extraia em área segura:

```bash
sudo tar -xvzf "$ULTIMO_BACKUP" -C /srv/703/restore-test/
```

4. Valide:

```bash
sudo find /srv/703/restore-test | head -n 40
sudo ls -l /srv/703/restore-test/srv/703
```

5. Teste restauração seletiva:

```bash
sudo rm -rf /srv/703/restore-test/*
sudo tar -xvzf "$ULTIMO_BACKUP" -C /srv/703/restore-test srv/703/shared/dados.txt
sudo cat /srv/703/restore-test/srv/703/shared/dados.txt
```

Objetivo:

* comprovar que o backup é restaurável;
* praticar restauração segura;
* testar recuperação seletiva;
* reforçar que backup sem teste de restauração não é confiável.

## Envio remoto com `scp` e `rsync`

A cópia local ajuda, mas a cópia remota aumenta a segurança operacional.

Nesta aula:

* a **instância de aplicações** gera o backup;
* a **instância de operações** recebe uma cópia.

Envio com `scp`:

```bash
scp -i /home/admin703/.ssh/703-admin arquivo.tar.gz admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES:/srv/703/backup-remote/
```

O `rsync` entra como complemento útil para sincronizações recorrentes:

```bash
rsync -av /srv/703/shared/ /srv/703/restore-test/shared-copy/
```

Exemplo remoto:

```bash
rsync -av -e "ssh -i /home/admin703/.ssh/703-admin" /srv/703/backup/local/ admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES:/srv/703/backup-remote/
```

### LAB 12.5 - Validar envio remoto e integridade no destino

Neste **laboratório**, você vai aprender como restaurar backup em área segura.

1. Na **instância de aplicações**, localize o backup mais recente:

```bash
ULTIMO_BACKUP=$(sudo bash -c 'ls -1t /srv/703/backup/local/backup703_$(hostname -s)_*.tar.gz' | head -n 1)
echo "$ULTIMO_BACKUP"
```

2. Envie manualmente:

```bash
sudo -u admin703 scp -i /home/admin703/.ssh/703-admin \
 "$ULTIMO_BACKUP" admin703@$IP_PRIVADO_OPS:/srv/703/backup-remote/

sudo -u admin703 scp -i /home/admin703/.ssh/703-admin \
 "${ULTIMO_BACKUP}.sha256" admin703@$IP_PRIVADO_OPS:/srv/703/backup-remote/
```

3. Teste `rsync` localmente:

```bash
sudo mkdir -p /srv/703/restore-test/shared-copy
sudo rsync -av /srv/703/shared/ /srv/703/restore-test/shared-copy/
sudo find /srv/703/restore-test/shared-copy -maxdepth 2 -type f
```

4. Sincronize backups com `rsync`:

```bash
sudo -u admin703 rsync -av -e "ssh -i /home/admin703/.ssh/703-admin" \
  /srv/703/backup/local/ admin703@$IP_PRIVADO_OPS:/srv/703/backup-remote/
```

5. Na **instância de operações**, verifique os arquivos recebidos:

```bash
ls -lh /srv/703/backup-remote
```

Objetivo:

* confirmar envio remoto;
* validar integridade no destino;
* conhecer `rsync` como complemento ao `scp`.

## Agendamento com `cron`

O `cron` será o agendador principal desta aula.

Formato da crontab:

```text
minuto hora dia mês dia-da-semana comando
```

Exemplo:

```text
*/10 * * * * /opt/backup703.sh
```

## Ambiente do cron

Uma falha comum: o script funciona manualmente, mas falha no `cron`.

Isso acontece porque o `cron` tem ambiente mais limitado que o shell interativo.

Por isso:

* use caminhos absolutos;
* defina `PATH`;
* registre saída em log;
* valide se a chave SSH está acessível;
* confirme execução por evidências.

Cabeçalho útil:

```text
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
MAILTO=""
```

### LAB 12.6 - Agendar backup com `cron`

Neste **laboratório**, você vai aprender como agendar backup com `cron`.

1. Na **instância de aplicações**, como `admin703`, edite a crontab:

```bash
sudo su - admin703
crontab -e
```

2. Selecione a opção 1 para a escolha do editor Nano e tecle **ENTER**.

```text
Select an editor.  To change later, run 'select-editor'.
  1. /bin/nano        <---- easiest
  2. /usr/bin/vim.basic
  3. /usr/bin/vim.tiny
  4. /bin/ed

Choose 1-4 [1]: 1
```

3. No final do arquivo, adicione:

```text
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
MAILTO=""

*/10 * * * * /opt/backup703.sh
```

> Salve com CTRL + o e ENTER, e saia com CTRL + x.

4. Confira:

```bash
crontab -l | tail -5
```

5. Aguarde uma execução e valide:

```bash
ls -lh /srv/703/backup/local
tail -n 50 /var/log/backup703.log
```

6. Faça logout do usuário **admin703**.

```bash
exit
```

7. Revise logs do cron.

Em distribuições baseadas no **Debian**:

```bash
sudo grep -i CRON /var/log/syslog | tail -n 20
```

Em distribuições**Red Hat-like**:

```bash
sudo grep -i CRON /var/log/cron 2>/dev/null | tail -n 20
sudo journalctl -u crond.service -n 20 --no-pager 2>/dev/null
```

Objetivo:

* automatizar a rotina de backup;
* validar por arquivos e logs;
* entender diferença entre shell interativo e `cron`;
* reforçar uso de caminhos absolutos.

#### Checkpoint com Goose - cron e troubleshooting

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, copie uma das saídas abaixo:

```bash
crontab -l
tail -n 50 /var/log/backup703.log
grep -i CRON /var/log/syslog | tail -n 20
ls -lh /srv/703/backup/local
sha256sum -c /srv/703/backup/local/*.sha256
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta esta saída relacionada ao backup.

Diga:
1. o que ela indica;
2. se o backup parece ter executado;
3. quais evidências confirmam isso;
4. quais comandos eu deveria usar para validar.

Saída:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Meu script roda manualmente, mas não pelo cron.

Monte um checklist curto de causas prováveis e próximos testes.

Inclua:
PATH
caminhos absolutos
permissões
logs
chave SSH
crontab
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta como validar se um backup é confiável.

Inclua:
tar -t
sha256sum -c
restauração em diretório seguro
envio remoto
logs
```
Exemplo de resposta para a **opção 3**:

```text
Para validar se um backup é confiável, você deve realizar as seguintes verificações:

*   **`tar -t`**: Use para listar o conteúdo do arquivo sem extraí-lo. Isso valida se o arquivo não está corrompido a ponto de ser ilegível e se os arquivos esperados estão lá.
*   **`sha256sum -c`**: Compara o *hash* (assinatura digital) do arquivo de backup com um arquivo de soma gerado no momento da criação. Isso garante a **integridade bit a bit**, detectando qualquer alteração ou corrupção nos dados.
*   **Restauração em diretório seguro**: É o teste definitivo. Extraia o backup em uma pasta temporária ou máquina isolada para verificar se os arquivos estão realmente funcionais e se as permissões foram mantidas.
*   **Envio remoto**: Um backup local não é seguro contra falhas de hardware total ou desastres físicos. Enviar a cópia para outro servidor ou nuvem garante a **disponibilidade** dos dados.
*   **Logs**: Verifique os logs de execução do script de backup para confirmar que o processo foi concluído com sucesso, sem erros omitidos e dentro do cronograma previsto.
```

4. Para sair do Goose:

```bash
exit
```

## Alternativas: `at` e `systemd timer`

O foco da aula é `cron`, mas vale conhecer alternativas.

### `at`

Use `at` para executar uma tarefa uma única vez.

```bash
at now + 2 minutes
```

No prompt do `at`:

```text
/opt/backup703.sh
Ctrl + D
```

Ver fila:

```bash
atq
```

Remover job:

```bash
atrm NUMERO_DO_JOB
```

### `systemd timer`

Um `systemd timer` é uma alternativa moderna ao `cron`.

Exemplo de `.service`:

```ini
[Unit]
Description=Executa backup703

[Service]
Type=oneshot
ExecStart=/opt/backup703.sh
```

Exemplo de `.timer`:

```ini
[Unit]
Description=Executa backup703 a cada 15 minutos

[Timer]
OnCalendar=*:0/15
Persistent=true

[Install]
WantedBy=timers.target
```

Validar expressão:

```bash
systemd-analyze calendar "*:0/15"
```

> Nesta aula, `at` e `systemd timer` são apenas alternativas. O agendamento principal será com `cron`.

#### Troubleshooting comum

#### "O backup foi criado, mas não consigo extrair"

Possíveis causas:

* arquivo corrompido;
* parâmetro incorreto no `tar`;
* arquivo incompleto;
* compressão diferente do esperado.

Comandos úteis:

```bash
file arquivo.tar.gz
tar -tzf arquivo.tar.gz
sha256sum -c arquivo.tar.gz.sha256
```

#### "O script roda manualmente, mas não pelo cron"

Possíveis causas:

* ambiente do `cron` diferente;
* `PATH` incompleto;
* permissões insuficientes;
* chave SSH inacessível;
* caminho relativo;
* ausência de log claro.

Comandos úteis:

```bash
crontab -l
tail -n 50 /var/log/backup703.log
grep -i CRON /var/log/syslog | tail
```

#### "O scp falha"

Possíveis causas:

* chave SSH incorreta;
* host remoto indisponível;
* diretório remoto inexistente;
* permissão no destino;
* primeiro acesso travado por fingerprint.

Comandos úteis:

```bash
ssh -v -i /home/admin703/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES
ls -ld /srv/703/backup-remote
```

#### "Duas execuções se atropelaram"

Possíveis causas:

* agendamento muito frequente;
* execução manual junto com o `cron`;
* ausência de lock.

O `flock` no script reduz esse risco.

#### "A retenção apagou mais do que deveria"

Possíveis causas:

* padrão de arquivos amplo demais;
* diretório misturado com outros arquivos;
* falta de teste antes de remover.

Verifique sempre o padrão usado pelo `ls`, `find` ou `xargs`.

#### Boas práticas

* Valide o conteúdo do backup com `tar -t`;
* Gere e valide checksum com `sha256sum`;
* Restaure em diretório de teste antes de confiar no backup;
* Use caminhos absolutos em scripts agendados;
* Mantenha logs simples e legíveis;
* Use hostname e timestamp no nome do arquivo;
* Evite depender de variáveis implícitas no `cron`;
* Teste retenção com cuidado;
* Faça cópia remota sempre que possível;
* Use `flock` quando houver risco de execução simultânea;
* Use o Goose para revisar hipóteses, não para substituir validação manual.

##### Checkpoint com Goose - revisão final da automação

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, colete um dos cenários abaixo:

```bash
sudo sed -n '1,220p' /opt/backup703.sh
tar -tzf "$ULTIMO_BACKUP" | head -n 30
sha256sum -c "${ULTIMO_BACKUP}.sha256"
crontab -l
tail -n 50 /var/log/backup703.log
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Use o prompt:

```text
Não execute comandos.

Analise este trecho e me diga:

1. O que ele indica.
2. Qual é a hipótese mais provável.
3. Quais comandos eu deveria executar para validar.

Trecho:

[2026-05-02 15:03:48] Iniciando backup: /srv/703/backup/local/backup703_sysadmin-app-server_2026-05-02_15-03-48.tar.gz
[2026-05-02 15:03:48] Backup criado com sucesso.
[2026-05-02 15:03:48] Checksum gerado: /srv/703/backup/local/backup703_sysadmin-app-server_2026-05-02_15-03-48.tar.gz.sha256
etc/
etc/rpc
etc/sudo_logsrvd.conf
etc/profile
etc/locale.gen
etc/crypttab
etc/environment
etc/sensors.d/
etc/sensors.d/.placeholder
etc/sensors3.conf
[2026-05-02 15:03:48] Enviando backup para admin703@10.128.0.3:/srv/703/backup-remote
[2026-05-02 15:03:49] Envio remoto concluido.
[2026-05-02 15:03:49] Processo finalizado.
```

Exemplo de resposta com base no resultado do comando `tail -n 50 /var/log/backup703.log`:

```text
Aqui está a análise detalhada do novo trecho:

### 1. O que ele indica
Este trecho indica a execução de um **fluxo completo de backup e redundância**. Diferente do trecho anterior, aqui vemos as etapas intermediárias:
*   **Criação Local:** O arquivo `.tar.gz` foi gerado.
*   **Garantia de Integridade:** Foi gerado um arquivo de checksum (`.sha256`), utilizado para verificar se o arquivo não foi corrompido ou alterado.
*   **Listagem de Conteúdo:** O trecho mostra a listagem de arquivos (especificamente do diretório `/etc`), sugerindo que o backup incluiu configurações críticas do sistema.
*   **Replicação Remota:** O arquivo foi enviado via rede (provavelmente via `scp` ou `rsync`) para um servidor remoto (`10.128.0.3`) no diretório `/srv/703/backup-remote`.
*   **Temporalidade:** Todo o processo foi extremamente rápido, levando apenas 1 segundo (das 15:03:48 às 15:03:49).

### 2. Qual é a hipótese mais provável
A hipótese mais provável é que se trate de um **script de backup de configurações (Config Backup)** e não de um backup de dados massivos.

O fato de o processo ter levado apenas 1 segundo e de a listagem mostrar apenas arquivos do `/etc` sugere que o script foi configurado para salvar apenas arquivos de configuração do sistema, e não o conteúdo completo do servidor web (como bancos de dados ou uploads de usuários), que levaria muito mais tempo para comprimir e transferir.

### 3. Quais comandos você deveria executar para validar
Para validar a totalidade desse fluxo, você precisaria de verificações locais e remotas:

**Validação Local (Integridade):**
*   **Verificar se o checksum coincide com o arquivo:**
    `sha256sum -c /srv/703/backup/local/backup703_sysadmin-app-server_2026-05-02_15-03-48.tar.gz.sha256`
    *(Isso confirma se o arquivo local está íntegro).*

**Validação Remota (Existência e Sincronia):**
*   **Verificar se o arquivo chegou ao destino (executar no servidor 10.128.0.3):**
    `ls -lh /srv/703/backup-remote/backup703_sysadmin-app-server_2026-05-02_15-03-48.tar.gz`
*   **Comparar o tamanho do arquivo local com o remoto:**
    `du -b /srv/703/backup/local/backup703_sysadmin-app-server_2026-05-02_15-03-48.tar.gz`
    *(E comparar o resultado com o comando `du` no servidor remoto).*

**Validação de Conteúdo:**
*   **Listar todos os arquivos dentro do backup para ver o que mais foi salvo além do /etc:**
    `tar -tf /srv/703/backup/local/backup703_sysadmin-app-server_2026-05-02_15-03-48.tar.gz`
```

4. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o comportamento real do ambiente. A IA ajuda a revisar, mas backup só é confiável quando foi validado no terminal.

#### Encerramento do laboratório

1. Se não quiser que o backup continue rodando a cada 10 minutos, remova a entrada do crontab na **instância de aplicações**:

```bash
sudo -u admin703 crontab -l
sudo -u admin703 crontab -r
```

2. Confira:

```bash
sudo -u admin703 crontab -l
```

3. Saia da **instância de aplicações**:

```bash
exit
```

4. Saia da **instância de operações**:

```bash
exit
```

5. No **Cloud Shell**, desligue as duas instâncias:

```bash
gcloud compute instances stop sysadmin-app-server sysadmin-ops-server --zone=us-central1-c
```

#### Resumo da aula

* Nesta aula, você transformou tarefas manuais em rotinas automatizadas de administração;
* Criou scripts Bash simples e revisou variáveis, parâmetros, códigos de retorno e validações;
* Validou scripts com `bash -n` e conheceu o uso complementar do `shellcheck`;
* Preparou backup local na **instância de aplicações** e destino remoto na **instância de operações**;
* Usou `tar` para gerar, listar, extrair e restaurar backups;
* Validou integridade com `sha256sum`;
* Criou o script `backup703.sh` com log, retenção, checksum, validação de origem e `flock`;
* Testou restauração em diretório seguro e recuperação seletiva de arquivo;
* Enviou backups com `scp` e conheceu o uso complementar do `rsync`;
* Automatizou a execução com `cron` e conheceu alternativas como `at` e `systemd timer`;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar scripts, logs, agendamento e hipóteses de troubleshooting.
