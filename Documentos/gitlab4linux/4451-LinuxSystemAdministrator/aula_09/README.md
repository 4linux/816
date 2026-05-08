
# Logs e diagnóstico avançado

**Competências da aula**

* Entender o papel dos logs na operação e no troubleshooting de servidores Linux;
* Localizar e ler logs em `/var/log`, considerando diferenças entre distribuições;
* Usar `tail`, `grep`, `less`, `zgrep`, `zless` e `zcat` para investigar arquivos de log;
* Consultar histórico de login e sessões com `last`, `lastlog` e `w`;
* Investigar eventos do kernel com `dmesg` e `journalctl -k`;
* Usar `journalctl` para filtrar logs por boot, tempo, prioridade, unit, PID e conteúdo;
* Acompanhar logs em tempo real com `journalctl -f`;
* Ajustar a aplicação `app703` para gerar logs visíveis no journal;
* Criar eventos controlados com `logger`;
* Conhecer o papel do `rsyslog` e validar regras simples de roteamento de logs;
* Entender retenção, persistência e uso em disco do journal;
* Inspecionar e testar uma política simples de rotação com `logrotate`;
* Montar uma linha do tempo simples de incidente usando múltiplas fontes de log;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar logs, resumir evidências e organizar hipóteses.

## Projeto da aula

Nesta aula, você vai aprender a investigar o servidor pelos rastros que ele deixa.

Até aqui, o laboratório já possui ambiente cloud, duas instâncias, usuários, permissões, serviço gerenciado e backend simples em execução. Agora, o foco passa a ser descobrir:

* o que aconteceu;
* quando aconteceu;
* qual serviço registrou o evento;
* qual evidência sustenta a investigação;
* qual hipótese pode ser validada no terminal.

A **instância de aplicações (`sysadmin-app-server`)** será o principal alvo de análise, pois nela roda o serviço `app703`.

A **instância de operações (`sysadmin-ops-server`)** continuará sendo usada como ponto de apoio administrativo e será o local correto para uso do **Goose** nos checkpoints.

## Introdução aos logs no Linux

Logs são registros de eventos do sistema, dos serviços e das aplicações.

Eles servem para:

* investigar falhas;
* acompanhar autenticação e acesso;
* entender comportamento de serviços;
* auditar eventos;
* montar linha do tempo de incidentes;
* confirmar ou refutar hipóteses técnicas.

Logs não são apenas arquivos de erro. Muitas mensagens são informativas e ajudam a entender o contexto de operação.

### Tipos de logs importantes no curso

No contexto do curso 703, você vai lidar principalmente com:

* logs de sistema;
* logs de autenticação;
* logs de kernel;
* logs de serviços;
* logs de aplicação;
* logs web, quando o NGINX estiver presente.

## Estrutura de `/var/log`

O diretório `/var/log` concentra muitos logs tradicionais do sistema.

Exemplos comuns no Ubuntu:

* `/var/log/auth.log`;
* `/var/log/syslog`;
* `/var/log/kern.log`;
* `/var/log/nginx/access.log`;
* `/var/log/nginx/error.log`.

Exemplos comuns em distribuições Red Hat-like:

* `/var/log/secure`;
* `/var/log/messages`;
* `/var/log/cron`.

A estrutura muda conforme a distribuição. Por isso, o Sysadmin deve aprender a investigar o ambiente real, e não apenas decorar caminhos.

## Leitura de logs de texto

Arquivos de log em texto podem ser lidos com ferramentas já conhecidas:

```bash
head /var/log/auth.log
tail -n 20 /var/log/auth.log
less /var/log/syslog
grep -i ssh /var/log/auth.log
grep -i error /var/log/syslog
tail -f /var/log/syslog
```

Logs rotacionados podem estar comprimidos. Para isso, use:

```bash
zgrep -i ssh /var/log/auth.log.1.gz
zgrep -i error /var/log/syslog.2.gz
zless /var/log/syslog.1.gz
zcat /var/log/auth.log.1.gz | head -n 20
```

Esses comandos evitam extrair arquivos apenas para investigar logs antigos.

### LAB 9.1 - Iniciar o ambiente e explorar `/var/log`

Neste **laboratório**, você vai iniciar as instâncias e reconhecer a estrutura de logs disponível.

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

8. Na **instância de aplicações**, execute:

```bash
hostname
ls -lh /var/log
find /var/log -maxdepth 2 -type f | sort | head -n 50
```

9. Procure arquivos comuns:

```bash
ls -lh /var/log/auth.log* 2>/dev/null
ls -lh /var/log/syslog* 2>/dev/null
ls -lh /var/log/kern.log* 2>/dev/null
ls -lh /var/log/nginx/* 2>/dev/null
```

10. Leia alguns logs:

```bash
head -n 20 /var/log/auth.log 2>/dev/null
tail -n 20 /var/log/auth.log 2>/dev/null
grep -i ssh /var/log/auth.log 2>/dev/null | tail -n 10
tail -n 20 /var/log/syslog 2>/dev/null
```

11. Na **instância de operações**, observe a estrutura equivalente:

```bash
hostname
ls -lh /var/log/secure* 2>/dev/null
ls -lh /var/log/messages* 2>/dev/null
ls -lh /var/log/cron* 2>/dev/null
```

12. Leia alguns logs:

```bash
sudo head -n 20 /var/log/secure 2>/dev/null
sudo tail -n 20 /var/log/secure 2>/dev/null
sudo grep -i ssh /var/log/secure 2>/dev/null | tail -n 10
sudo tail -n 20 /var/log/messages 2>/dev/null
```

Objetivo:

* reconhecer diferenças entre distribuições;
* localizar logs principais;
* ler arquivos atuais e rotacionados;
* começar a filtrar eventos relevantes.

## Histórico de login e sessões

Alguns comandos leem bases específicas de login e sessão.

```bash
last | head
lastlog | head
w
```

* `last`: mostra histórico de sessões;
* `lastlog`: mostra último login de contas do sistema;
* `w`: mostra quem está logado e o que está executando agora.

### LAB 9.2 - Consultar sessões e eventos de autenticação

Neste **laboratório**, você vai aprender como consultar sessões e eventos de autenticação.

1. Na **instância de aplicações**, execute:

```bash
last | head -n 15
lastlog | head -n 15
w
```

2. Leia eventos recentes de autenticação e SSH:

```bash
grep -i ssh /var/log/auth.log 2>/dev/null | tail -n 20
journalctl -u ssh.service -n 20 --no-pager
```

3. Na **instância de operações**, execute:

```bash
last | head -n 15
lastlog | head -n 15
w
sudo grep -i ssh /var/log/secure 2>/dev/null | tail -n 20
journalctl -u sshd.service -n 20 --no-pager
```

Objetivo:

* diferenciar histórico de login, último login e sessão atual;
* localizar eventos de SSH;
* entender onde olhar em caso de falha de autenticação.

## Kernel, `dmesg` e `journalctl -k`

Mensagens do kernel são úteis quando o problema envolve:

* boot;
* disco;
* driver;
* reconhecimento de hardware;
* eventos de baixo nível.

Comandos úteis:

```bash
dmesg | head -n 20
dmesg | tail -n 20
dmesg | grep -i -E 'error|fail|warn'
journalctl -k -b
```

Nem toda mensagem com aparência técnica é erro real. O objetivo é separar contexto de evidência relevante.

## Journal e `journalctl`

No Linux moderno, o `systemd` centraliza muitos logs por meio do **journald**. A ferramenta de consulta é o `journalctl`.

O journal permite investigar por:

* boot;
* tempo;
* prioridade;
* unit;
* PID;
* comando;
* conteúdo;
* formato de saída.

### LAB 9.3 - Investigar kernel e boot atual

Neste **laboratório**, você vai aprender como investigar kernel e boot atual.

1. Na **instância de aplicações**, execute:

```bash
sudo dmesg | head -n 30
sudo dmesg | tail -n 30
sudo dmesg | grep -i -E 'error|fail|warn' | head -n 20
```

2. Agora use o journal:

```bash
journalctl --list-boots
journalctl -b | head -n 30
journalctl -b | tail -n 30
journalctl -k -b | tail -n 30
journalctl -b -p err
```

> Tecle `q` para liberar o terminal.

Objetivo:

* reconhecer mensagens de kernel;
* entender logs por boot;
* usar prioridade para reduzir ruído;
* diferenciar contexto geral de erro relevante.

## Filtros úteis do `journalctl`

#### Por boot

```bash
journalctl -b
journalctl -b -1
journalctl --list-boots
```

#### Por tempo

```bash
journalctl --since "1 hour ago"
journalctl --since "20 minutes ago"
journalctl --since "2026-04-02 10:00:00" --until "2026-04-02 10:10:00"
```

#### Por prioridade

```bash
journalctl -p err -b
journalctl -p warning -b
```

Prioridades comuns:

* `err`;
* `warning`;
* `info`;
* `debug`.

#### Por unit

```bash
journalctl -u ssh.service
journalctl -u sshd.service
journalctl -u app703.service
journalctl -u nginx.service
```

#### Em tempo real

```bash
journalctl -f
journalctl -u app703.service -f
```

#### Filtros mais específicos

Por PID:

```bash
PID=$(systemctl show -p MainPID --value app703)
journalctl _PID=$PID -n 20 --no-pager
```

Por comando:

```bash
journalctl _COMM=python3 -n 20 --no-pager
```

Por unit do systemd:

```bash
journalctl _SYSTEMD_UNIT=app703.service -n 20 --no-pager
```

Por conteúdo:

```bash
journalctl -u app703.service --grep request --since "10 minutes ago"
```

#### Formatos de saída

```bash
journalctl -u app703.service -n 5 -o short-iso
journalctl -u app703.service -n 5 -o cat
journalctl -u app703.service -n 2 -o json-pretty
```

* `short-iso`: bom para linha do tempo;
* `cat`: mostra a mensagem de forma mais limpa;
* `json-pretty`: mostra metadados estruturados.

### LAB 9.4 - Filtrar journal por tempo, prioridade e unit

Neste **laboratório**, você vai aprender como filtrar journal por tempo, prioridade e unit.

1. Na **instância de aplicações**, execute:

```bash
journalctl --since "30 minutes ago" | tail -n 40
journalctl --since "10 minutes ago" -p warning
journalctl -b -p warning
journalctl -b -p err
journalctl --since "15 minutes ago" -p err
```

> Tecle `q` para liberar o terminal.

2. Agora filtre o serviço do laboratório:

```bash
journalctl -u app703 -n 30 --no-pager
journalctl -u app703 --since "10 minutes ago"
journalctl -u app703 -n 5 -o short-iso
journalctl -u app703 -n 5 -o cat
```

Objetivo:

* usar tempo como eixo de investigação;
* reduzir ruído com prioridade;
* focar em uma unit específica;
* comparar formatos de saída.

## Logs da aplicação `app703`

Para que o laboratório gere logs úteis, vamos ajustar a aplicação `app703` para registrar cada requisição no journal.

Como a aplicação roda via `systemd`, mensagens escritas na saída padrão aparecem no `journalctl -u app703.service`.

### LAB 9.5 - Ajustar a aplicação para gerar logs

Neste **laboratório**, você vai aprender como ajustar a aplicação para gerar logs.

1. Na **instância de aplicações**, vamos salvar a versão atual da aplicação com um carimbo de data e hora:

```bash
sudo cp /srv/703/app/app703.py /srv/703/app/app703.py.bak_$(date +%F_%H%M%S)
```

2. Agora, execute este bloco para sobrescrever o arquivo `app703.py`com a nova versão (que inclui o log de data/hora e a porta 8001):

```python
sudo tee /srv/703/app/app703.py > /dev/null <<'EOF'
#!/usr/bin/env python3
from http.server import BaseHTTPRequestHandler, HTTPServer
import os
import socket
from datetime import datetime

HOST = "127.0.0.1"
PORT = int(os.environ.get("APP703_PORT", "8001"))

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        print(
            f"{datetime.now().isoformat()} app703 request from={self.client_address[0]} path={self.path}",
            flush=True
        )
        body = (
            "Curso 703 - app703\n"
            f"Hostname: {socket.gethostname()}\n"
            f"Path: {self.path}\n"
            f"Porta: {PORT}\n"
        )
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.end_headers()
        self.wfile.write(body.encode("utf-8"))

    def log_message(self, format, *args):
        return

HTTPServer((HOST, PORT), Handler).serve_forever()
EOF
```

3. Reinicie o serviço:

```bash
sudo systemctl restart app703
systemctl status app703 --no-pager
```

4. Gere requisições:

```bash
curl http://127.0.0.1:8001
curl http://127.0.0.1:8001/status
curl http://127.0.0.1:8001/health
```

5. Leia os logs:

```bash
journalctl -u app703 -n 20 --no-pager
journalctl -u app703 --since "5 minutes ago"
journalctl -u app703 --grep request --since "5 minutes ago"
```

6. Gere requisições em segundo plano:

```bash
for i in {1..3}; do sleep 5; curl http://127.0.0.1:8001/teste; done &
```

7. Acompanhe em tempo real:

```bash
journalctl -u app703 -f
```

Use `Ctrl + C` para sair do acompanhamento.

Objetivo:

* transformar a aplicação em fonte prática de logs;
* relacionar requisição, evento e evidência;
* usar `journalctl -f` como ferramenta de acompanhamento.

#### Logs do NGINX

Quando o NGINX estiver instalado, os logs principais serão:

* `/var/log/nginx/access.log`;
* `/var/log/nginx/error.log`.

O `access.log` mostra requisições.
O `error.log` mostra falhas do serviço web, proxy ou aplicação.

### LAB 9.6 - Ler logs do NGINX quando disponível

Neste **laboratório**, você vai aprender como ler logs do NGINX quando disponível.

1. Na **instância de aplicações**, execute:

```bash
sudo apt update
sudo apt install nginx -y
systemctl status nginx --no-pager 2>/dev/null
ls -lh /var/log/nginx 2>/dev/null
curl localhost
tail -n 20 /var/log/nginx/access.log 2>/dev/null
tail -n 20 /var/log/nginx/error.log 2>/dev/null
grep -i error /var/log/nginx/error.log 2>/dev/null
```

Objetivo:

* distinguir log de acesso e log de erro;
* preparar o Sysadmin para leitura de logs web reais;
* reforçar leitura de logs rotacionados.

#### Checkpoint com Goose - leitura de logs

Agora use o Goose para revisar uma saída real de log.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, copie uma das saídas abaixo:

```bash
journalctl -u app703.service -n 30 --no-pager
journalctl --since "10 minutes ago" -p warning
grep -i ssh /var/log/auth.log 2>/dev/null | tail -n 20
tail -n 20 /var/log/syslog 2>/dev/null
```

2. Na **instância de operações**, inicie uma sessão:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta estes logs.

Diga:
1. quais linhas parecem informativas;
2. quais linhas parecem relevantes para troubleshooting;
3. qual hipótese inicial faz sentido;
4. quais comandos eu deveria usar para validar.

Logs:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Explique de forma curta a diferença entre:

journalctl -b
journalctl -u app703.service
journalctl -p err
journalctl --since "10 minutes ago"
journalctl --grep request
journalctl -f
```

**Opção 3**

```text
Não execute comandos.

Monte um checklist curto para investigar falha de serviço usando logs.

Inclua:
systemctl status
journalctl -u
journalctl --since
journalctl -p
journalctl -f
```

Exemplo de resposta para a **opção 3**:

```text
Aqui está um checklist curto e objetivo para investigar falhas de serviço:

### Checklist de Investigação de Logs

- [ ] **Verificar estado geral:**
  `systemctl status <serviço>`
  *(Checa se o serviço está ativo, inativo ou falhou, e mostra as últimas linhas de log)*

- [ ] **Analisar logs específicos da unidade:**
  `journalctl -u <serviço>`
  *(Exibe todo o histórico de logs relacionados apenas a esse serviço)*

- [ ] **Filtrar por período de tempo:**
  `journalctl --since "2026-04-30 10:00:00"`
  *(Isola os eventos que ocorreram desde um horário específico para evitar excesso de informação)*

- [ ] **Filtrar por nível de prioridade:**
  `journalctl -p err..emerg`
  *(Exibe apenas erros, alertas críticos e emergências, ignorando mensagens informativas)*

- [ ] **Monitorar em tempo real:**
  `journalctl -f`
  *(Acompanha a chegada de novos logs enquanto você tenta reiniciar o serviço ou reproduzir o erro)*
```

4. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o comportamento real do sistema. A IA ajuda a organizar hipóteses, mas a confirmação vem dos comandos.

## `rsyslog` e `logger`

Mesmo com `journald`, o `rsyslog` continua importante em muitos ambientes.

Ele pode:

* receber mensagens de log;
* organizar mensagens;
* gravar em arquivos;
* encaminhar logs para outros destinos;
* trabalhar com facilidade, nível e destino.

### Facilidades, níveis e destinos

Facilidades indicam a origem ou categoria do log:

* `auth`;
* `authpriv`;
* `cron`;
* `daemon`;
* `kern`;
* `user`;
* `local0` a `local7`.

Níveis indicam severidade:

* `emerg`;
* `alert`;
* `crit`;
* `err`;
* `warning`;
* `notice`;
* `info`;
* `debug`.

Destinos podem ser arquivos, console, usuários ou hosts remotos.

## `logger`

O `logger` permite gerar mensagens de log de forma controlada.

Exemplos:

```bash
logger -p user.info "Teste simples de log"
logger -p local0.notice "Evento de laboratorio 703"
logger -t aula09-lab -p local0.info "evento com tag"
```

A tag ajuda a localizar seus próprios eventos depois.

### LAB 9.7 - Criar regra local com `rsyslog` e gerar eventos

Neste **laboratório**, você vai aprender como criar regra local com `rsyslog` e gerar eventos.

1. Na **instância de aplicações**, verifique o serviço:

```bash
systemctl status rsyslog --no-pager
```

2. Crie uma regra local:

```bash
sudo tee /etc/rsyslog.d/703-lab.conf > /dev/null <<'EOF'
local0.*    /var/log/703-lab.log
EOF
```

3. Valide a configuração:

```bash
sudo rsyslogd -N1
```

4. Reinicie o serviço:

```bash
sudo systemctl restart rsyslog
```

5. Gere eventos:

```bash
logger -p local0.info "Primeiro evento do laboratorio 703"
logger -p local0.warning "Aviso do laboratorio 703"
logger -p local0.err "Erro controlado do laboratorio 703"
logger -t aula09-lab -p local0.notice "Evento com tag do laboratorio"
```

6. Leia o arquivo:

```bash
tail -n 20 /var/log/703-lab.log
grep aula09-lab /var/log/703-lab.log
```

Objetivo:

* entender facilidade, nível e destino;
* gerar eventos controlados;
* validar regra antes de reiniciar o daemon;
* criar uma fonte própria de log para investigação.

## Correlação e linha do tempo

Troubleshooting bom não depende de um log isolado. Ele depende de correlação.

Exemplo de investigação:

1. um evento administrativo foi registrado;
2. o serviço `app703` foi reiniciado;
3. a aplicação recebeu uma requisição;
4. o journal registrou eventos do serviço;
5. o arquivo `/var/log/703-lab.log` registrou eventos criados com `logger`;
6. a linha do tempo começa a fazer sentido.

### LAB 9.8 - Montar linha do tempo simples

Neste **laboratório**, você vai aprender como montar linha do tempo simples.

1. Na **instância de aplicações**, gere uma sequência controlada:

```bash
logger -t aula09-lab -p local0.notice "inicio do teste de correlacao"
sudo systemctl restart app703
curl http://127.0.0.1:8001/correlacao
logger -t aula09-lab -p local0.notice "fim do teste de correlacao"
```

2. Investigue por tempo:

```bash
sudo journalctl --since "5 minutes ago" -o short-iso | tail -n 50
journalctl -u app703 --since "5 minutes ago" -o short-iso
tail -n 20 /var/log/703-lab.log
grep aula09-lab /var/log/703-lab.log
```

Registre:

* qual evento aconteceu primeiro;
* quando o serviço foi reiniciado;
* quando a requisição chegou;
* quais fontes confirmam a sequência.

Objetivo:

* entender incidente como sequência de eventos;
* cruzar journal e arquivo tradicional;
* montar uma linha do tempo simples.

## Uso em disco e persistência do journal

O journal também ocupa espaço e pode ou não estar persistente em disco.

Ver uso em disco:

```bash
journalctl --disk-usage
```

Verificar persistência:

```bash
ls -ld /var/log/journal 2>/dev/null
```

Ver serviço do journal:

```bash
systemctl status systemd-journald --no-pager
```

> Sem persistência, parte dos logs pode ficar apenas em memória. Nesta aula, o objetivo é reconhecer o conceito, não necessariamente alterar todas as turmas.

### LAB 9.9 - Verificar retenção e persistência do journal

Montar linha do tempo simples

1. Na **instância de aplicações**, execute:

```bash
journalctl --disk-usage
ls -ld /var/log/journal 2>/dev/null
systemctl status systemd-journald --no-pager
```

Objetivo:

* entender que o journal também é armazenamento;
* verificar uso em disco;
* reconhecer a ideia de persistência.

## Rotação de logs com `logrotate`

Se logs crescerem indefinidamente, eles podem consumir espaço em disco.

A rotação ajuda a controlar:

* tamanho;
* retenção;
* compressão;
* quantidade de cópias;
* recriação ou continuidade do arquivo.

Arquivos importantes:

* `/etc/logrotate.conf`;
* `/etc/logrotate.d/`.

### LAB 9.10 - Criar regra simples de rotação

Neste **laboratório**, você vai aprender como criar regra simples de rotação.

1. Na **instância de aplicações**, inspecione a configuração atual:

```bash
cat /etc/logrotate.conf
ls -l /etc/logrotate.d
```

2. Crie uma regra local para `/var/log/703-lab.log`:

```bash
sudo tee /etc/logrotate.d/703-lab > /dev/null <<'EOF'
/var/log/703-lab.log {
    size 50k
    rotate 3
    compress
    missingok
    notifempty
    copytruncate
    su root root
}
EOF
```

**Explicação**:

- `/var/log/703-lab.log`: Define qual arquivo de log será rotacionado.
- `size 50k`: Rotaciona o log quando ele atingir **50 KB**.
- `rotate 3`: Mantém **3 arquivos antigos** de log.
- `compress`: Compacta os logs antigos, geralmente em `.gz`.
- `missingok`: Não gera erro se o arquivo de log não existir.
- `notifempty`: Não rotaciona se o arquivo estiver vazio.
- `copytruncate`: Copia o log atual para um arquivo rotacionado e depois esvazia o original, sem precisar reiniciar o serviço que escreve nele.
- `su root root`: Executa a rotação usando usuário `root` e grupo `root`.

3. Simule sem executar:

```bash
sudo logrotate -d /etc/logrotate.d/703-lab
```

4. Gere volume de teste:

```bash
for i in $(seq 1 200); do logger -p local0.info "evento repetido $i para teste de rotacao"; done
ls -lh /var/log/703-lab.log
```

5. Force a rotação:

```bash
sudo logrotate -v -f /etc/logrotate.d/703-lab
ls -lh /var/log/703-lab*
```

Resultado esperado:

```text
-rw-r----- 1 syslog adm    0 May  1 14:32 /var/log/703-lab.log
-rw-r----- 1 syslog adm 1.9K May  1 14:32 /var/log/703-lab.log.1.gz
```

Objetivo:

* reconhecer onde políticas de rotação são definidas;
* testar regra local;
* entender retenção e compressão;
* usar `-d` antes de executar mudanças reais.

#### Checkpoint com Goose - correlação e hipótese

Agora use o Goose para revisar uma sequência de logs e montar hipótese.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, colete uma das saídas:

```bash
journalctl -u app703.service -n 30 --no-pager
journalctl --since "10 minutes ago" -p warning
tail -n 20 /var/log/703-lab.log
grep aula09-lab /var/log/703-lab.log
zgrep -i ssh /var/log/auth.log.*.gz 2>/dev/null | head -n 20
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Resuma estes logs como uma linha do tempo.

Diga:
1. qual evento parece ter acontecido primeiro;
2. quais linhas são mais relevantes;
3. qual hipótese principal faz sentido;
4. quais comandos eu deveria usar para confirmar.

Logs:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Explique esta regra do rsyslog:

local0.*    /var/log/703-lab.log

Diga o que são:
- facilidade;
- nível;
- destino;
- por que logger ajuda em testes controlados.
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta o papel do logrotate.

Depois explique o que fazem estas opções:

size 50k
rotate 3
compress
missingok
notifempty
copytruncate
```

Exemplo de resposta para a **opção 3**:

```text
O **logrotate** é uma ferramenta do sistema utilizada para gerenciar o crescimento de arquivos de log. Ele automatiza a rotação (criação de novos arquivos e renomeação dos antigos), a compactação e a exclusão de logs antigos, evitando que o disco do servidor fique cheio.

Aqui está a explicação das opções solicitadas:

*   **`size 50k`**: O log será rotacionado assim que atingir o tamanho de 50 kilobytes, independentemente do intervalo de tempo (diário, semanal, etc).
*   **`rotate 3`**: Mantém apenas os 3 arquivos de log rotacionados mais recentes. Quando o quarto for criado, o mais antigo é deletado.
*   **`compress`**: Compacta os logs rotacionados (geralmente usando gzip) para economizar espaço em disco.
*   **`missingok`**: Se o arquivo de log não for encontrado, o logrotate ignora o erro e segue para o próximo arquivo, em vez de gerar um alerta.
*   **`notifempty`**: Não rotaciona o arquivo se ele estiver vazio.
*   **`copytruncate`**: Em vez de renomear o arquivo original, ele copia o conteúdo para um backup e depois "trunca" (limpa) o arquivo original. É essencial para serviços que não conseguem fechar e reabrir o arquivo de log sozinhos.
```

4. Para sair do Goose:

```bash
exit
```

## Cenários comuns de troubleshooting

#### "O serviço falhou, mas não sei por quê""

Investigue:

```bash
systemctl status nome-do-servico --no-pager
journalctl -u nome-do-servico -n 30 --no-pager
journalctl -u nome-do-servico --since "10 minutes ago"
```

#### "O acesso SSH não funcionou"

No Ubuntu:

```bash
grep -i ssh /var/log/auth.log 2>/dev/null | tail -n 20
journalctl -u ssh.service -n 20 --no-pager
```

Em Red Hat-like:

```bash
grep -i ssh /var/log/secure 2>/dev/null | tail -n 20
journalctl -u sshd.service -n 20 --no-pager
```

#### "O backend respondeu, mas parece instável"

Investigue:

```bash
journalctl -u app703.service --since "10 minutes ago"
systemctl status app703 --no-pager
curl http://127.0.0.1:8001
```

#### "Suspeito de evento de kernel ou boot"

Investigue:

```bash
journalctl -k -b
dmesg | tail -n 40
journalctl -b -p warning
```

#### Boas práticas

* Trate logs como evidência, não como ruído;
* Comece por um recorte de tempo, serviço ou prioridade;
* Use `journalctl -u`, `-b`, `--since` e `-p` antes de abrir tudo;
* Use `tail`, `grep`, `less`, `zgrep` e `zless` com método;
* Não confunda mensagem informativa com erro real;
* Valide regras de `rsyslog` com `rsyslogd -N1`;
* Teste eventos controlados com `logger`;
* Simule `logrotate` com `-d` antes de forçar rotação;
* Use o Goose para resumir e organizar hipóteses, não para substituir a validação manual.

#### Encerramento do laboratório

1. Na **instância de aplicações**, saia da sessão SSH:

```bash
exit
```

2. Na **instância de operações**, saia da sessão SSH:

```bash
exit
```

3. No **Cloud Shell**, desligue as duas instâncias:

```bash
gcloud compute instances stop sysadmin-app-server sysadmin-ops-server --zone=us-central1-c
```

#### Resumo da aula

* Nesta aula, você investigou o Linux usando logs como fonte principal de evidência;
* Localizou e leu logs em `/var/log`, considerando diferenças entre Ubuntu e Oracle Linux;
* Usou `tail`, `grep`, `less`, `zgrep`, `zless`, `last`, `lastlog`, `w`, `dmesg` e `journalctl`;
* Filtrou eventos por boot, tempo, prioridade, unit, PID, comando e conteúdo;
* Ajustou a aplicação `app703` para gerar logs visíveis no journal;
* Leu logs do serviço `app703` e, quando disponível, logs do NGINX;
* Criou eventos controlados com `logger` e uma regra simples com `rsyslog`;
* Montou uma linha do tempo simples cruzando journal e arquivo de log;
* Verificou uso em disco e persistência do journal;
* Criou e testou uma política simples de rotação com `logrotate`;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar logs, resumir evidências e organizar hipóteses de troubleshooting.
