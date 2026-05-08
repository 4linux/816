
# Processos, recursos e troubleshooting operacional

**Competências da aula**

* Entender o que é um processo no Linux e como ele se relaciona com comandos, serviços e aplicações;
* Identificar PID, PPID, usuário, estado, consumo de CPU e memória de processos;
* Usar ferramentas como `ps`, `pstree`, `pgrep`, `pidof`, `top`, `htop`, `free`, `uptime`, `vmstat` e `watch`;
* Relacionar **serviço**, **processo**, **porta** e **consumo de recursos**;
* Inspecionar processos com `/proc`, `lsof`, `pmap` e `pwdx`;
* Controlar processos com sinais usando `kill`, `pkill` e `killall`;
* Trabalhar com foreground, background, `jobs`, `fg`, `bg` e `nohup`;
* Entender prioridade de processos com `nice` e `renice`;
* Simular consumo controlado de CPU e memória para praticar diagnóstico;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar sintomas, saídas e hipóteses de troubleshooting.

## Projeto da aula

Nesta aula, você vai observar o laboratório pela ótica da execução real do sistema.

Até aqui, você já criou o ambiente, organizou o shell, instalou software, configurou usuários, permissões, SSH e criou o serviço `app703` com `systemd`. Agora, o foco será entender:

* o que está rodando;
* qual processo pertence a qual serviço;
* qual porta está em uso;
* quanto cada processo consome;
* como investigar lentidão, travamento e consumo anormal.

A **instância de aplicações (`sysadmin-app-server`)** será o alvo principal da investigação, pois nela roda o serviço `app703`.

A **instância de operações (`sysadmin-ops-server`)** continuará sendo usada como ponto de apoio administrativo e será o local correto para uso do **Goose** nos checkpoints.

> Nesta aula, o objetivo não é “matar processos rapidamente”. O objetivo é observar, interpretar, levantar hipótese e só então agir.

## Processos no Linux

Um processo é um programa em execução.

Quando você executa um comando, script, daemon ou aplicação, o kernel acompanha essa execução como um processo.

Um processo possui, entre outros atributos:

* **PID**: identificador único do processo;
* **PPID**: identificador do processo pai;
* usuário dono;
* estado;
* consumo de CPU;
* consumo de memória;
* comando executado;
* possível relação com serviço ou porta.

No Linux moderno usado no curso, o processo central do espaço de usuário é o `systemd`, normalmente com **PID 1**.

## Estados básicos de processos

Alguns estados aparecem com frequência:

| Estado | Significado                                        |
| ------ | -------------------------------------------------- |
| `R`    | running, em execução ou pronto para executar       |
| `S`    | sleeping, aguardando evento                        |
| `D`    | espera ininterrupta, geralmente ligada a I/O       |
| `T`    | parado por sinal de controle                       |
| `Z`    | zombie, encerrado mas ainda não recolhido pelo pai |

Na prática:

* muitos processos normais ficam em `S`;
* processos consumindo CPU podem aparecer em `R`;
* processos em `D` podem indicar espera de disco, rede ou I/O;
* processos `Z` indicam problema no ciclo de vida do processo.

### LAB 8.1 - Iniciar o ambiente e confirmar processos principais

Neste **laboratório**, você vai iniciar as instâncias e confirmar o contexto básico da **instância de aplicações**.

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

8. Na **instância de aplicações**, confirme o contexto:

```bash
hostname
ps -p 1 -o pid,ppid,comm,args=
systemctl status app703 --no-pager
systemctl show -p MainPID app703
pgrep -a -f app703.py
```

Observe:

* se o PID 1 é o `systemd`;
* se o serviço `app703` está ativo;
* qual é o processo principal da aplicação;
* qual comando iniciou o processo.

> Se o serviço `app703` não estiver ativo, inicie com `sudo systemctl start app703`.

## O papel do `/proc`

O `/proc` é um pseudo sistema de arquivos que expõe informações do kernel e dos processos.

Muitos comandos de monitoramento consultam informações que também podem ser vistas diretamente em `/proc`.

Exemplos úteis:

```bash
cat /proc/uptime
cat /proc/loadavg
cat /proc/meminfo | head -n 15
cat /proc/1/status | head -n 20
```

Também é possível consultar dados de um processo específico:

```bash
PID=$(systemctl show -p MainPID --value app703)
echo "$PID"
cat /proc/$PID/status | head -n 25
tr '\0' ' ' < /proc/$PID/cmdline ; echo
ls -l /proc/$PID/fd | head -n 20
```

### LAB 8.2 - Investigar o `app703` com `/proc`

Neste **laboratório**, você vai investigar o `app703` com `/proc`.

1. Na **instância de aplicações**, execute:

```bash
cat /proc/uptime
cat /proc/loadavg
cat /proc/meminfo | head -n 15
```

2. Agora investigue o processo do `app703`:

```bash
PID=$(systemctl show -p MainPID --value app703)
echo "$PID"
cat /proc/$PID/status | head -n 25
tr '\0' ' ' < /proc/$PID/cmdline ; echo
sudo ls -l /proc/$PID/fd | head -n 20
```

Observe:

* estado do processo;
* UID/GID associados;
* comando real executado;
* descritores de arquivo abertos;
* como o processo aparece fora do `systemctl`.

## Inspeção de processos com `ps`, `pstree`, `pgrep` e `pidof`

O `ps` mostra uma visão instantânea dos processos.

Comandos úteis:

```bash
ps aux | head
ps -ef | head
ps -eo pid,ppid,user,stat,pcpu,pmem,comm --sort=-pcpu | head
ps -eo pid,ppid,user,stat,ni,pcpu,pmem,args --sort=-pmem | head
ps -C python3 -f
ps -eo pid,ppid,user,stat,cmd --forest | head -n 30
```

Outros comandos úteis:

```bash
pstree -p | head -n 40
pgrep -a -f app703.py
pgrep -u admin703 -a python3
pidof python3
```

Leitura prática:

* `ps` mostra detalhes;
* `pstree` mostra hierarquia;
* `pgrep` localiza processos por padrão;
* `pidof` retorna PID por nome exato.

### LAB 8.3 - Localizar e ler processos

Neste **laboratório**, você vai aprender como localizar e ler processos.

1. Na **instância de aplicações**, execute:

```bash
ps aux | head
ps -ef | head
ps -eo pid,ppid,user,stat,pcpu,pmem,comm --sort=-pcpu | head -n 15
ps -eo pid,ppid,user,stat,ni,pcpu,pmem,args --sort=-pmem | head -n 15
ps -C python3 -f
ps -eo pid,ppid,user,stat,cmd --forest | head -n 30
```

2. Depois foque no serviço do laboratório:

```bash
ps -ef | grep app703 | grep -v grep
pgrep -a -f app703.py
pgrep -u admin703 -a python3
pidof python3
```

3. Se quiser observar a árvore:

```bash
pstree -p | grep -A 5 -B 3 python
```

Objetivo:

* localizar processos por nome;
* comparar visões diferentes do mesmo processo;
* entender a relação entre processo pai e processo filho;
* reforçar a leitura de CPU, memória, estado e comando.

## Monitoramento com `top`, `htop`, `free`, `uptime`, `vmstat` e `watch`

O `top` mostra uma visão dinâmica do sistema.

Use:

```bash
top
```

No topo da tela, observe:

* horário atual;
* uptime;
* usuários conectados;
* load average;
* quantidade de tarefas;
* CPU;
* memória;
* swap.

Saia com:

```text
q
```

O `htop` é uma alternativa mais amigável. Se não estiver instalado, instale na **instância de aplicações**:

```bash
sudo apt update
sudo apt install -y htop
```

Execute:

```bash
htop
```

Leituras rápidas também são importantes:

```bash
free -h
uptime
vmstat 1 5
```

Para repetir comandos automaticamente:

```bash
watch -n 2 "free -h"
watch -n 2 "ps -eo pid,ppid,user,stat,pcpu,pmem,comm --sort=-pcpu | head -n 10"
watch -n 2 "ss -lntp | grep 8001"
```

> Se sua aplicação ainda estiver na porta `8000`, adapte o comando para `grep 8000`.

### LAB 8.4 - Monitorar CPU, memória e processos

Neste **laboratório**, você vai aprender como monitorar CPU, memória e processos.

1. Na **instância de aplicações**, abra o `top`:

```bash
top
```

Observe:

* load average;
* uso de CPU;
* uso de memória;
* processos no topo da lista;
* presença do `python3` relacionado ao `app703`.

Saia com `q`.

2. Se disponível, use:

```bash
htop
```

3. Depois execute:

```bash
free -h
uptime
vmstat 1 5
```

4. Agora acompanhe continuamente:

```bash
watch -n 2 "free -h"
```

Ou:

```bash
watch -n 2 "ss -lntp | grep 8001"
```

Use `Ctrl + C` para sair do `watch`.

Objetivo:

* diferenciar visão dinâmica e leitura pontual;
* observar CPU, memória e carga;
* acompanhar mudanças sem repetir comandos manualmente.

## Relacionando serviço, processo e porta

Para troubleshooting, é essencial conectar três pontos:

* serviço gerenciado pelo `systemd`;
* processo real em execução;
* porta aberta pelo processo.

Comandos úteis:

```bash
systemctl status app703 --no-pager
systemctl show -p MainPID app703
ps -fp $(systemctl show -p MainPID --value app703)
pgrep -a -f app703.py
ss -lntp | grep 8001
sudo lsof -i TCP:8001
```

Se o `lsof` não estiver instalado:

```bash
sudo apt install -y lsof
```

Outros comandos úteis para aprofundar:

```bash
PID=$(pgrep -n -f app703.py)
pmap -x $PID | head -n 20
pwdx $PID
```

* `pmap` mostra mapeamento de memória;
* `pwdx` mostra o diretório de trabalho do processo.

### LAB 8.5 - Correlacionar serviço, processo, porta e diretório

Neste **laboratório**, você vai aprender como correlacionar serviço, processo, porta e diretório.

1. Na **instância de aplicações**, execute:

```bash
systemctl status app703 --no-pager
systemctl show -p MainPID app703
ps -fp $(systemctl show -p MainPID --value app703)
pgrep -a -f app703.py
```

2. Valide a porta:

```bash
ss -lntp | grep 8001
sudo lsof -i TCP:8001
```

3. Aprofunde no processo:

```bash
PID=$(pgrep -n -f app703.py)
echo "$PID"
pmap -x $PID | head -n 20
sudo pwdx $PID
```

Observe:

* qual processo pertence ao serviço;
* qual porta está aberta;
* qual usuário executa o processo;
* qual diretório de trabalho está associado;
* como a investigação fica mais forte quando você cruza comandos.

## Sinais e controle de processos

O Linux permite enviar sinais para processos.

Liste os sinais:

```bash
kill -l
```

Sinais importantes:

| Sinal            | Função                       |
| ---------------- | ---------------------------- |
| `SIGTERM` / `15` | pede encerramento normal     |
| `SIGKILL` / `9`  | força encerramento           |
| `SIGINT` / `2`   | interrupção, como `Ctrl + C` |
| `SIGSTOP`        | pausa processo               |
| `SIGCONT`        | retoma processo pausado      |

Regra prática:

* comece com `SIGTERM`;
* use `SIGKILL` só quando necessário;
* se o processo pertence a um serviço, prefira `systemctl` sempre que possível.

## `kill`, `pkill` e `killall`

Enviar sinal por PID:

```bash
kill PID
kill -15 PID
kill -9 PID
```

Enviar sinal por padrão:

```bash
pkill -f app703.py
pkill -u admin703 python3
```

Enviar sinal por nome exato:

```bash
killall python3
```

Pausar e retomar:

```bash
pkill -STOP -f app703.py
pkill -CONT -f app703.py
```

> No laboratório, use esses comandos com processos de teste. Evite sair matando serviços gerenciados sem entender o impacto.

## Prioridade com `nice` e `renice`

Processos têm prioridade relativa de execução.

Iniciar com prioridade alterada:

```bash
nice -n 10 comando
```

Alterar prioridade de processo existente:

```bash
renice 5 PID
sudo renice -5 PID
```

Leitura prática:

* valores maiores reduzem a prioridade relativa;
* valores menores aumentam a prioridade relativa;
* usuário comum tem limites;
* `root` tem mais liberdade para ajustar prioridade.

### LAB 8.6 - Trabalhar com sinais e prioridade

Neste **laboratório**, você vai aprender como trabalhar com sinais e prioridade.

1. Na **instância de aplicações**, crie um processo de teste:

```bash
sleep 300 &
jobs
pgrep -a sleep
```

2. Envie `SIGTERM`:

```bash
kill $(pgrep -n sleep)
```

3. Crie novamente:

```bash
sleep 300 &
pgrep -a sleep
```

4. Pause e retome:

```bash
pkill -STOP sleep
ps -eo pid,stat,comm | grep sleep
pkill -CONT sleep
ps -eo pid,stat,comm | grep sleep
```

5. Force encerramento:

```bash
kill -9 $(pgrep -n sleep)
```

6. Agora teste prioridade:

```bash
nice -n 10 sleep 300 &
ps -eo pid,ni,comm,args | grep sleep | grep -v grep
```

7. Altere a prioridade:

```bash
sudo renice 5 $(pgrep -n sleep)
ps -eo pid,ni,comm,args | grep sleep | grep -v grep
```

8. Encerre:

```bash
kill $(pgrep -n sleep)
```

Objetivo:

* praticar sinais com segurança;
* comparar encerramento normal e forçado;
* observar pausa e retomada;
* ler a coluna `NI`;
* entender prioridade sem afetar serviços críticos.

#### Checkpoint com Goose - processos e sinais

Agora use o Goose para revisar processos, sinais e prioridade.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Inicie uma sessão:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta a diferença entre processo, serviço, PID, PPID, estado do processo e porta.

Use como contexto o serviço app703.
```

**Opção 2**

```text
Não execute comandos.

Explique de forma curta a diferença entre kill, pkill, killall, SIGTERM, SIGKILL, SIGSTOP e SIGCONT.

Diga também por que kill -9 não deve ser a primeira opção.
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta o que são nice e renice e como interpretar a coluna NI no ps.
```

Exemplo de resposta para a **opção 3**:

```text
**Nice** e **Renice** são ferramentas usadas para ajustar a prioridade de CPU de um processo através de um valor chamado "niceness".

*   **`nice`**: É usado para **iniciar** um novo processo já com uma prioridade definida.
*   **`renice`**: É usado para **alterar** a prioridade de um processo que já está em execução.

### Interpretando a coluna NI no `ps`
A coluna **NI** exibe o valor de *niceness* do processo, que varia de **-20 a 19**:

*   **Quanto maior o valor (ex: 19)**: O processo é "mais gentil" com os outros; ele tem a **menor prioridade** e só usa a CPU se ninguém mais precisar.
*   **Quanto menor o valor (ex: -20)**: O processo é "menos gentil"; ele tem a **maior prioridade** e prefere a CPU sobre os outros.
*   **Valor 0**: É a prioridade padrão do sistema.

*Nota: Apenas o usuário root pode definir valores negativos (aumentar a prioridade).*
```

3. Para sair do Goose:

```bash
exit
```

## Foreground, background, `jobs`, `fg`, `bg` e `nohup`

No shell, processos podem ficar em primeiro plano ou segundo plano.

Comandos úteis:

| Comando    | Função                                |
| ---------- | ------------------------------------- |
| `jobs`     | lista tarefas da sessão               |
| `fg`       | traz tarefa para primeiro plano       |
| `bg`       | retoma tarefa em segundo plano        |
| `Ctrl + Z` | suspende temporariamente              |
| `Ctrl + C` | interrompe processo em primeiro plano |

Exemplo:

```bash
sleep 200
```

Suspenda com:

```text
Ctrl + Z
```

Depois:

```bash
jobs
bg %1
jobs
fg %1
```

O `nohup` permite que um comando continue rodando mesmo após sair da sessão:

```bash
nohup bash -c 'for i in $(seq 1 10); do echo "rodando $i"; sleep 3; done' &
```

Normalmente, a saída vai para `nohup.out`.

### LAB 8.7 - Trabalhar com foreground, background e `nohup`

Neste **laboratório**, você vai aprender com foreground, background e `nohup`.

1. Na **instância de aplicações**, execute:

```bash
sleep 200
```

Suspenda com `Ctrl + Z`.

2. Depois execute:

```bash
jobs
bg %1
jobs
fg %1
```

> O valor pode variar de 1 a ... Verifique através do comando `jobs`.

Encerre com `Ctrl + C`.

3. Agora teste `nohup`:

```bash
mkdir -p ~/curso703/tmp
cd ~/curso703/tmp
nohup bash -c 'for i in $(seq 1 10); do echo "rodando $i"; sleep 3; done' &
jobs
```

4. Acompanhe:

```bash
cat nohup.out
sleep 5
cat nohup.out
```

Objetivo:

* entender controle de tarefas no shell;
* diferenciar processo da sessão e serviço do sistema;
* conhecer execução desacoplada com `nohup`.

## Quando agir no processo e quando agir no serviço

Essa distinção evita muita dor de cabeça.

Aja no processo quando:

* for um comando temporário;
* for processo de teste;
* for algo interativo da sua sessão;
* você souber que não é gerenciado por serviço.

Aja no serviço quando:

* o processo pertence a uma unit do `systemd`;
* o processo pode ser recriado automaticamente;
* você precisa manter estado operacional consistente;
* quer iniciar, parar ou reiniciar o backend do laboratório.

Exemplo correto para o `app703`:

```bash
sudo systemctl restart app703
sudo systemctl stop app703
sudo systemctl start app703
```

## Observando consumo por serviço com `systemd-cgtop`

Como o laboratório usa `systemd`, também é útil observar consumo por cgroup.

Execute:

```bash
systemd-cgtop
```

Observe:

* consumo por grupos de controle;
* se o `app703.service` aparece;
* diferença entre olhar processos isolados e serviços agrupados.

Saia com:

```text
q
```

## Diagnóstico de lentidão e consumo anormal

Quando o sistema parece lento, não comece matando processos. Comece lendo sinais.

Perguntas úteis:

* o problema parece CPU?
* parece memória?
* há swap em uso?
* a carga média subiu?
* existe processo em estado estranho?
* a aplicação está ativa?
* a porta está aberta?
* o serviço está reiniciando?

Ferramentas principais da aula:

* `top`;
* `htop`;
* `ps`;
* `pgrep`;
* `lsof`;
* `ss`;
* `free -h`;
* `uptime`;
* `vmstat`;
* `systemctl status`;
* `journalctl`.

### LAB 8.8 - Simular consumo alto de CPU

Neste **laboratório**, você vai aprender como simular consumo alto de CPU.

1. Na **instância de aplicações**, gere consumo controlado:

```bash
python3 -c 'while True: pass' &
```

2. Localize:

```bash
pgrep -a -f "while True: pass"
```

3. Observe:

```bash
ps -eo pid,ppid,user,stat,pcpu,pmem,args --sort=-pcpu | head -n 10
uptime
vmstat 1 5
```

4. Se quiser, observe também com:

```bash
top
```

> Tecle `q` para sair do `top`.

5. Encerre:

```bash
pkill -f "while True: pass"
```

Objetivo:

* reconhecer processo dominando CPU;
* observar antes de corrigir;
* comparar `ps`, `top`, `uptime` e `vmstat`.

### LAB 8.9 - Simular consumo de memória

Neste **laboratório**, você vai aprender como simular consumo de memória.

1. Na **instância de aplicações**, gere pressão leve de memória:

```bash
python3 -c 'a=["X"*1024*1024 for _ in range(150)]; input("pressione enter para sair")' &
```

2. Observe:

```bash
ps -eo pid,ppid,user,stat,pcpu,pmem,args --sort=-pmem | head -n 10
free -h
vmstat 1 5
```

3. Se quiser, observe também com:

```bash
top
```

4. Encerre:

```bash
fg
```

> E depois CTRL + c para cancelar.

> Ajuste o tamanho do teste se a VM tiver pouca memória. O objetivo é demonstrar comportamento, não derrubar o ambiente.

Objetivo:

* diferenciar pressão de CPU e memória;
* ler `%MEM`, memória livre, buffers/cache e swap;
* praticar correção controlada.

#### Checkpoint com Goose - sintoma operacional

Agora use o Goose para revisar uma saída real de diagnóstico.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, copie uma das saídas abaixo:

```bash
ps -eo pid,ppid,user,stat,pcpu,pmem,args --sort=-pcpu | head -n 10
ps -eo pid,ppid,user,stat,pcpu,pmem,args --sort=-pmem | head -n 10
free -h
vmstat 1 5
systemctl status app703 --no-pager
ss -lntp | grep 8001
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta esta saída de diagnóstico.

Diga:
1. qual sintoma aparece;
2. se parece CPU, memória, processo, serviço ou porta;
3. quais comandos eu deveria usar para confirmar;
4. o que eu não devo fazer automaticamente.

Saída:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Monte um checklist curto para investigar lentidão em um servidor Linux.

Inclua:
top
ps
free -h
uptime
vmstat
systemctl status
ss -lntp
```

**Opção 3**

```text
Não execute comandos.

Explique como relacionar serviço, processo e porta usando:

systemctl status
systemctl show -p MainPID
ps
pgrep
ss -lntp
lsof
```

Exemplo de resposta para a **opção 3**:

```text
Para relacionar um serviço, seu processo e a porta que ele utiliza, siga este fluxo lógico:

### 1. Do Serviço para o PID (Process ID)
Primeiro, você precisa descobrir qual processo o systemd iniciou:
*   **`systemctl status <serviço>`**: Exibe informações gerais, incluindo o `Main PID` no cabeçalho.
*   **`systemctl show -p MainPID <serviço>`**: Retorna apenas o valor do PID (ideal para scripts ou consultas rápidas).
*   **`pgrep <nome_do_serviço>`**: Busca o PID baseando-se no nome do processo, caso você não saiba o nome exato da unidade do systemd.

### 2. Do PID para os Detalhes do Processo
Com o PID em mãos, você confirma a identidade do processo:
*   **`ps -fp <PID>`**: Mostra a linha de comando completa, o usuário que o executa e a hora de início, confirmando que aquele PID pertence ao serviço correto.

### 3. Do Processo para a Porta (Rede)
Agora, vinculamos esse processo à rede:
*   **`ss -lntp`**: Lista todas as portas TCP (`-t`) em modo numérico (`-n`) que estão ouvindo (`-l`), exibindo o PID e o nome do processo (`-p`). Aqui você localiza a porta associada ao PID encontrado anteriormente.
*   **`lsof -i :<porta>`**: Faz o caminho inverso. Se você já sabe a porta, este comando revela qual PID e qual processo estão utilizando aquele recurso de rede.

**Resumo do fluxo:**
`Serviço` $\xrightarrow{systemctl/pgrep}$ `PID` $\xrightarrow{ps}$ `Processo` $\xrightarrow{ss/lsof}$ `Porta`
```

4. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o comportamento real da instância. A IA ajuda a organizar hipóteses, mas a conclusão vem dos comandos.

### Troubleshooting comum

#### "O sistema está lento"

Possíveis causas:

* processo consumindo CPU;
* memória pressionada;
* swap em uso excessivo;
* espera de I/O;
* serviço reiniciando várias vezes.

Comandos úteis:

```bash
top
ps -eo pid,ppid,user,stat,pcpu,pmem,args --sort=-pcpu | head
free -h
uptime
vmstat 1 5
```

#### "A aplicação não responde"

Possíveis causas:

* processo caiu;
* serviço está falhado;
* porta não está aberta;
* aplicação está viva, mas não responde corretamente.

Comandos úteis:

```bash
systemctl status app703 --no-pager
systemctl show -p MainPID app703
pgrep -a -f app703.py
ss -lntp | grep 8001
curl http://127.0.0.1:8001
```

#### "Matei o processo, mas ele voltou"

Possíveis causas:

* processo pertence a serviço gerenciado;
* a unit tem política de restart;
* você tratou o sintoma, não a causa.

Comandos úteis:

```bash
systemctl status app703 --no-pager
systemctl cat app703
systemctl show -p Restart app703
```

#### "Não consigo liberar a porta"

Possíveis causas:

* processo ainda está em escuta;
* serviço reiniciou automaticamente;
* outro processo ocupou a porta.

Comandos úteis:

```bash
ss -lntp | grep 8001
sudo lsof -i TCP:8001
pgrep -a -f app703.py
```

#### Boas práticas

* Não use `kill -9` como primeira opção;
* Confirme se o processo é isolado ou gerenciado por `systemd`;
* Use `systemctl` para controlar serviços sempre que possível;
* Leia CPU, memória, load average e estado antes de concluir causa;
* Evite testes de carga exagerados em VMs pequenas;
* Encerre processos de teste ao final do laboratório;
* Diferencie pico momentâneo de comportamento anormal sustentado;
* Use o Goose apenas para revisar hipóteses, não para substituir a validação manual.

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

* Nesta aula, você analisou o Linux pela ótica dos processos e recursos em execução;
* Identificou PID, PPID, estado, usuário, CPU e memória de processos;
* Usou `/proc`, `ps`, `pstree`, `pgrep`, `pidof`, `top`, `htop`, `free`, `uptime`, `vmstat` e `watch`;
* Relacionou o serviço `app703` com processo, porta e consumo de recursos;
* Inspecionou portas, arquivos abertos, memória e diretório de trabalho com `ss`, `lsof`, `pmap` e `pwdx`;
* Praticou controle de processos com `kill`, `pkill`, `killall`, sinais, `nice` e `renice`;
* Trabalhou com foreground, background, `jobs`, `fg`, `bg` e `nohup`;
* Simulou consumo controlado de CPU e memória para treinar diagnóstico;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar sintomas, comandos e hipóteses de troubleshooting;
* Preparou a base prática para a próxima aula, focada em logs, eventos e diagnóstico mais avançado.
