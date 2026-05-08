
# Serviços e systemd

**Competências da aula**

* Entender o papel do `systemd` no boot e na gestão de serviços no Linux moderno;
* Identificar o **PID 1**, o target padrão e o estado geral do sistema;
* Diferenciar **unit**, **target**, **serviço**, **processo** e **porta**;
* Usar `systemctl` para consultar, iniciar, parar, reiniciar, habilitar, desabilitar e diagnosticar serviços;
* Inspecionar arquivos de unit, propriedades, dependências e estados de serviços;
* Criar uma aplicação simples e registrá-la como serviço gerenciado pelo `systemd`;
* Validar unit files com `systemd-analyze verify`;
* Usar `journalctl` para consultar logs de serviços e investigar falhas;
* Aplicar override com `systemctl edit`;
* Relacionar serviço, processo e porta com `systemctl`, `pgrep`, `ss` e `lsof`;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar status, unit files e hipóteses de troubleshooting.

## Projeto da aula

Nesta aula, você vai transformar a aplicação simples do **laboratório** em um serviço real gerenciado pelo **systemd**.

Até aqui, muitos comandos foram executados manualmente. A partir desta aula, o objetivo é aproximar o **laboratório** de um ambiente operacional real, onde serviços precisam ser iniciados, monitorados, habilitados no boot, diagnosticados e corrigidos de forma controlada.

O trabalho principal será feito na **instância de aplicações (`sysadmin-app-server`)**, onde será criada a aplicação `app703` e sua unit do `systemd`.

A **instância de operações (`sysadmin-ops-server`)** continuará sendo usada como ponto de apoio administrativo e será o local correto para uso do **Goose** nos checkpoints.

Ao final da aula, você terá:

* uma aplicação simples em Python;
* uma unit `app703.service`;
* serviço gerenciado com `systemctl`;
* porta validada localmente;
* logs consultados com `journalctl`;
* falha simulada e corrigida;
* uso pontual do Goose para revisar hipóteses de troubleshooting.

## Boot, inicialização e papel do systemd

Quando um servidor Linux inicia, ele passa por uma sequência de etapas até ficar operacional.

De forma simplificada:

1. firmware da máquina, como BIOS ou UEFI;
2. carregador de boot;
3. kernel Linux;
4. `initramfs`;
5. `systemd` como **PID 1**;
6. ativação das units necessárias até atingir o target padrão.

Para o Sysadmin, o ponto mais importante é entender que o **systemd** assume o controle do espaço de usuário e passa a gerenciar serviços, mounts, sockets, timers e targets.

Na prática, ele ajuda a responder perguntas como:

* o serviço está ativo?
* ele sobe no boot?
* por que falhou?
* qual processo ele controla?
* qual porta está aberta?
* quais logs explicam o problema?

### LAB 7.1 - Identificar o PID 1 e o estado inicial do sistema

Neste **laboratório**, você vai iniciar as instâncias e confirmar o estado básico do sistema na **instância de aplicações**.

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
ps -p 1 -o pid,comm,args=
systemctl --version
systemctl is-system-running
systemctl get-default
runlevel
```

Observe:

* se o PID 1 é o `systemd`;
* qual é o target padrão;
* se o sistema aparece como `running`, `degraded` ou outro estado;
* como `runlevel` ainda aparece por compatibilidade.

> Em servidores cloud, o target padrão mais comum é `multi-user.target`.

## Targets, units e serviços

No `systemd`, quase tudo é tratado como uma **unit**.

Tipos comuns:

* `service`: serviço gerenciado;
* `target`: agrupamento lógico de units;
* `mount`: ponto de montagem;
* `socket`: ativação por socket;
* `timer`: agendamento;
* `path`: reação a mudança em arquivo ou diretório.

Nesta aula, o foco será em:

* `service`;
* `target`.

Targets substituem a lógica antiga de runlevels. Alguns exemplos importantes:

| Target              | Função                         |
| ------------------- | ------------------------------ |
| `rescue.target`     | modo de manutenção             |
| `multi-user.target` | ambiente multiusuário em texto |
| `graphical.target`  | ambiente com interface gráfica |
| `poweroff.target`   | desligamento                   |
| `reboot.target`     | reinicialização                |

### LAB 7.2 - Inspecionar targets e tempo de boot

Neste **laboratório**, você vai aprender como inspecionar targets e tempo de boot.

1. Na **instância de aplicações**, execute:

```bash
systemctl list-unit-files --type=target | egrep 'multi-user|graphical|rescue|reboot|poweroff'
systemd-analyze
systemd-analyze blame | head -n 15
systemd-analyze critical-chain | head -n 40
```

Objetivo:

* reconhecer os principais targets;
* observar o tempo de boot;
* identificar serviços que participaram da inicialização.

## Listando units e arquivos de unit

Existem duas visões importantes no `systemd`.

Units carregadas ou em execução:

```bash
systemctl list-units --type=service --all
```

Arquivos de unit instalados:

```bash
systemctl list-unit-files --type=service
```

A primeira mostra o estado operacional.
A segunda mostra como a unit está cadastrada no sistema.

### LAB 7.3 - Listar serviços e arquivos de unit

Neste **laboratório**, você vai aprender como listar serviços e arquivos de unit.

1. Na **instância de aplicações**, execute:

```bash
systemctl list-units --type=service --all | head -n 25
systemctl list-unit-files --type=service | head -n 25
```

Observe:

* a diferença entre unit carregada e arquivo de unit instalado;
* colunas como `LOAD`, `ACTIVE` e `SUB`;
* estados como `enabled`, `disabled`, `static` e `masked`.

## Estados importantes de serviços

Estados operacionais comuns:

| Estado             | Significado                     |
| ------------------ | ------------------------------- |
| `active (running)` | serviço em execução             |
| `inactive (dead)`  | serviço parado                  |
| `failed`           | serviço tentou iniciar e falhou |
| `activating`       | serviço iniciando               |
| `deactivating`     | serviço encerrando              |

Estados de habilitação:

| Estado     | Significado                                  |
| ---------- | -------------------------------------------- |
| `enabled`  | sobe automaticamente com o target            |
| `disabled` | não sobe automaticamente                     |
| `static`   | não é habilitado diretamente                 |
| `masked`   | está bloqueado até para início manual normal |

Um serviço pode estar:

* `enabled` e parado;
* `disabled` e ativo;
* `masked` e impedido de iniciar.

## `systemctl` na prática

Comandos de consulta:

```bash
systemctl status nome-do-servico
systemctl is-active nome-do-servico
systemctl is-enabled nome-do-servico
systemctl is-failed nome-do-servico
```

Comandos de controle:

```bash
sudo systemctl start nome-do-servico
sudo systemctl stop nome-do-servico
sudo systemctl restart nome-do-servico
sudo systemctl reload nome-do-servico
sudo systemctl reload-or-restart nome-do-servico
```

Comandos de habilitação:

```bash
sudo systemctl enable nome-do-servico
sudo systemctl disable nome-do-servico
sudo systemctl mask nome-do-servico
sudo systemctl unmask nome-do-servico
```

Após alterar arquivos de unit:

```bash
sudo systemctl daemon-reload
```

Após corrigir uma falha registrada:

```bash
sudo systemctl reset-failed nome-do-servico
```

### LAB 7.4 - Inspecionar serviços reais do ambiente

Neste **laboratório**, você vai aprender como inspecionar serviços reais do ambiente.

1. Na **instância de aplicações**, execute:

```bash
systemctl status ssh --no-pager
systemctl is-active ssh
systemctl is-enabled ssh
systemctl is-failed ssh
```

2. Na **instância de operações**, execute:

```bash
systemctl status sshd --no-pager
systemctl is-active sshd
systemctl is-enabled sshd
systemctl is-failed sshd
```

3. Depois, em ambas as instâncias, execute:

```bash
systemctl status systemd-journald --no-pager
systemctl status systemd-logind --no-pager
```

Observe:

* que o nome da unit pode variar entre distribuições;
* que `status` já mostra informações úteis para diagnóstico;
* que alguns serviços são essenciais para a administração do ambiente.

> Evite parar serviços críticos, como SSH, durante esta aula.

## Inspecionando definição, propriedades e dependências

Além do `status`, é possível consultar detalhes da unit.

Mostrar conteúdo efetivo:

```bash
systemctl cat nome-do-servico
```

Mostrar propriedades específicas:

```bash
systemctl show -p Description,FragmentPath,ExecStart,MainPID,SubState,Result,ExecMainStatus nome-do-servico
```

Listar dependências:

```bash
systemctl list-dependencies nome-do-servico
```

### LAB 7.5 - Inspecionar unit e propriedades de serviço

Neste **laboratório**, você vai aprender como inspecionar unit e propriedades de serviço.

1. Na **instância de aplicações**, execute:

```bash
systemctl cat ssh
systemctl show -p Description,FragmentPath,ExecStart,MainPID,SubState,Result,ExecMainStatus ssh
systemctl list-dependencies ssh
```

> Tecle `q` para liberar o terminal.

2. Na **instância de operações**, execute:

```bash
systemctl cat sshd
systemctl show -p Description,FragmentPath,ExecStart,MainPID,SubState,Result,ExecMainStatus sshd
systemctl list-dependencies sshd
```

> Tecle `q` para liberar o terminal.

Objetivo:

* entender de onde vem a unit;
* localizar o `ExecStart`;
* observar processo principal, estado e resultado;
* perceber que serviços possuem dependências.

## Serviço, processo e porta

Essa relação é essencial para troubleshooting.

* **Serviço**: definição gerenciada pelo `systemd`;
* **Processo**: execução real no sistema;
* **Porta**: ponto de escuta de rede aberto pelo processo.

Quando um serviço não funciona, investigue:

1. a unit existe?
2. o serviço iniciou?
3. o processo está vivo?
4. a porta esperada está aberta?
5. a aplicação responde?

Comandos úteis:

```bash
systemctl show -p MainPID nome-do-servico
pgrep -a nome-do-processo
ps -fp PID
ss -lntp
sudo lsof -iTCP -sTCP:LISTEN -P -n
```

### LAB 7.6 - Relacionar serviço, processo e porta com SSH

Neste **laboratório**, você vai aprender como relacionar serviço, processo e porta com SSH.

1. Na **instância de aplicações**, execute:

```bash
systemctl show -p MainPID ssh
pgrep -a sshd
ss -lntp | grep ':22 '
sudo lsof -iTCP:22 -sTCP:LISTEN -P -n
```

2. Na **instância de operações**, execute:

```bash
systemctl show -p MainPID sshd
pgrep -a sshd
ss -lntp | grep ':22 '
sudo lsof -iTCP:22 -sTCP:LISTEN -P -n
```

3. Opcional:

```bash
systemd-cgls | less
```

> Tecle `q` para liberar o terminal.

Observe:

* qual é o processo principal;
* como o processo aparece no sistema;
* como a porta 22 está associada ao SSH.

## Arquivos de unit

Arquivos de unit podem ficar em locais diferentes.

Locais comuns:

| Local                     | Uso                                                   |
| ------------------------- | ----------------------------------------------------- |
| `/etc/systemd/system`     | units locais e customizações administrativas          |
| `/lib/systemd/system`     | units fornecidas por pacotes em algumas distribuições |
| `/usr/lib/systemd/system` | units fornecidas por pacotes em outras distribuições  |

Regra prática do curso:

* use `/etc/systemd/system` para serviços criados no laboratório;
* evite editar diretamente units fornecidas por pacotes;
* use override quando precisar personalizar comportamento.

Uma unit `.service` simples costuma ter três blocos:

```ini
[Unit]
Description=Servico de exemplo
After=network-online.target

[Service]
Type=simple
ExecStart=/usr/bin/comando
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

## Criando a aplicação simples do **laboratório**

Nesta etapa, você vai criar uma aplicação simples em Python e registrá-la como serviço real.

A ideia ainda não é publicar com NGINX. Isso virá depois.

Agora o objetivo é:

* criar um backend simples;
* fazer o serviço subir com `systemd`;
* validar processo, porta e logs.

### LAB 7.7 - Criar a aplicação `app703`

Neste **laboratório**, você vai aprender como criar a aplicação `app703`.

1. Na **instância de aplicações**, execute:

```bash
sudo mkdir -p /srv/703/app
sudo chown -R admin703:projeto703 /srv/703/app
```

2. Crie o arquivo da aplicação:

```bash
sudo tee /srv/703/app/app703.py > /dev/null <<'EOF'
#!/usr/bin/env python3
from http.server import BaseHTTPRequestHandler, HTTPServer
import os
import socket

HOST = "127.0.0.1"
PORT = int(os.environ.get("APP703_PORT", "8000"))

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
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

3. Ajuste dono e permissões:

```bash
sudo chown admin703:projeto703 /srv/703/app/app703.py
sudo chmod 755 /srv/703/app/app703.py
```

4. Teste manualmente, apenas para validar a aplicação:

```bash
sudo -u admin703 /usr/bin/python3 /srv/703/app/app703.py &
```

5. Ainda na **instância de aplicações**, teste a aplicação:

```bash
curl http://127.0.0.1:8000
```

Resultado esperado:

```text
Curso 703 - app703
Hostname: sysadmin-app-server
Path: /
Porta: 8000
```

6. Verifique se a aplicação esta sendo executada em segundo plano:

```bash
jobs
```

Resultado esperado:

```text
[1]+  Running                 sudo -u admin703 /usr/bin/python3 /srv/703/app/app703.py &
```

7. Depois encerre o processo manual através do comando `pkill`.

```bash
sudo pkill -f app703.py
```

Objetivo:

* confirmar que a aplicação funciona antes de criar a unit;
* evitar diagnosticar `systemd` quando o problema está no próprio script.

## Criando a unit `app703.service`

Agora vamos transformar a aplicação em serviço gerenciado.

### LAB 7.8 - Criar e iniciar o serviço `app703`

Neste **laboratório**, você vai aprender como criar e iniciar o serviço `app703`.

1. Na **instância de aplicações**, crie a unit:

```bash
sudo tee /etc/systemd/system/app703.service > /dev/null <<'EOF'
[Unit]
Description=Aplicacao simples do laboratorio 703
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=admin703
Group=projeto703
WorkingDirectory=/srv/703/app
Environment=APP703_PORT=8000
ExecStart=/usr/bin/python3 /srv/703/app/app703.py
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
```

2. Valide a unit:

```bash
sudo systemd-analyze verify /etc/systemd/system/app703.service
```

3. Recarregue o `systemd`:

```bash
sudo systemctl daemon-reload
```

4. Inicie o serviço:

```bash
sudo systemctl start app703
```

5. Verifique o estado:

```bash
systemctl status app703 --no-pager
systemctl is-active app703
systemctl is-failed app703
```

6. Habilite no boot:

```bash
sudo systemctl enable app703
systemctl is-enabled app703
```

Observe:

* o papel de `daemon-reload`;
* que `start` inicia agora;
* que `enable` habilita para o boot;
* que `systemd-analyze verify` ajuda a encontrar erro estrutural cedo.

### LAB 7.9 - Validar aplicação, processo e porta

Neste **laboratório**, você vai aprender como validar aplicação, processo e porta.

1. Na **instância de aplicações**, execute:

```bash
curl http://127.0.0.1:8000
systemctl show -p MainPID,Result,ExecMainStatus app703
pgrep -a -f app703.py
ss -lntp | grep 8000
sudo lsof -iTCP:8000 -sTCP:LISTEN -P -n
```

2. Execute um loop acessando a aplicação em segundo plano, aguardando 5 segundos e realizando uma requisição HTTP, repetindo esse ciclo 3 vezes no total.

```bash
for i in {1..3}; do sleep 5; curl http://127.0.0.1:8000/teste; done &
```

3. Acompanhe logs em tempo real:

```bash
journalctl -u app703 -f
```

Resultado esperado:

```text
Curso 703 - app703
Hostname: sysadmin-app-server
Path: /teste
Porta: 8000
Curso 703 - app703
Hostname: sysadmin-app-server
Path: /teste
Porta: 8000
Curso 703 - app703
Hostname: sysadmin-app-server
Path: /teste
Porta: 8000
```

Use `Ctrl + C` para sair do `journalctl -f`.

Objetivo:

* confirmar que o serviço está ativo;
* relacionar unit, processo e porta;
* usar `journalctl -f` para acompanhar eventos em tempo real.

#### Override com `systemctl edit`

Quando você precisa ajustar uma unit, nem sempre deve editar o arquivo principal.

Para alterações locais, use:

```bash
sudo systemctl edit app703
```

Esse comando cria um drop-in override em local apropriado.

Isso é útil para:

* alterar variável de ambiente;
* ajustar comportamento sem reescrever a unit;
* manter separação entre configuração base e personalização.

### LAB 7.10 - Alterar a porta com override

Neste **laboratório**, você vai aprender como alterar a porta com override.

1. Na **instância de aplicações**, execute:

```bash
sudo systemctl edit app703
```

2. Adicione:

```ini
[Service]
Environment=APP703_PORT=8001
```

> Salve com CTRL + o e ENTER, e saia com CTRL + x.

3. Recarregue e reinicie:

```bash
sudo systemctl daemon-reload
sudo systemctl restart app703
```

4. Valide:

```bash
systemctl cat app703
systemd-delta | grep app703
curl http://127.0.0.1:8001
ss -lntp | grep 8001
```

Observe:

* como o override aparece no `systemctl cat`;
* como o `systemd-delta` mostra diferenças locais;
* como a aplicação passou a escutar na porta `8001`.

> Para remover override e voltar ao comportamento base, existe o comando `sudo systemctl revert app703`. Não execute agora, pois os próximos testes usarão a porta `8001`.

#### `enable`, `disable`, `mask` e `unmask`

Esses estados aparecem bastante em administração real.

| Comando   | Função                              |
| --------- | ----------------------------------- |
| `enable`  | habilita inicialização automática   |
| `disable` | remove inicialização automática     |
| `mask`    | bloqueia a unit de forma mais forte |
| `unmask`  | remove o bloqueio                   |

### LAB 7.11 - Testar habilitação e bloqueio com segurança

Neste **laboratório**, você vai aprender como testar habilitação e bloqueio com segurança.

1. Na **instância de aplicações**, use o serviço do **laboratório**:

```bash
sudo systemctl disable app703
systemctl is-enabled app703
```

2. Bloqueie a unit:

```bash
sudo systemctl mask app703
systemctl status app703 --no-pager
```

3. Desbloqueie e reative:

```bash
sudo systemctl unmask app703
sudo systemctl enable --now app703
systemctl is-enabled app703
systemctl is-active app703
```

Objetivo:

* entender a diferença entre desabilitar e mascarar;
* testar sem arriscar serviços críticos como SSH.

#### Checkpoint com Goose - systemd e serviço

Agora use o Goose para revisar conceitos de serviço, unit e estados.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Inicie uma sessão:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta a diferença entre:

- unit;
- service;
- target;
- processo;
- porta.

Use como contexto o serviço app703 criado nesta aula.
```

**Opção 2**

```text
Não execute comandos.

Explique de forma curta a diferença entre:

systemctl start
systemctl stop
systemctl restart
systemctl enable
systemctl disable
systemctl mask
systemctl unmask
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta o papel destes comandos no troubleshooting de serviços:

systemctl status
systemctl show
systemctl cat
journalctl -u
ss -lntp
lsof
```

Exemplo de resposta para a **opção 2**:

```text
Aqui está a diferença de forma resumida, dividida por categoria:

### Controle Imediato (Tempo de Execução)
*   **`start`**: Inicia o serviço agora.
*   **`stop`**: Para o serviço agora.
*   **`restart`**: Para e inicia o serviço novamente (útil para aplicar mudanças de configuração).

### Configuração de Inicialização (Boot)
*   **`enable`**: Configura o serviço para iniciar automaticamente sempre que o sistema ligar.
*   **`disable`**: Remove a configuração de início automático no boot (o serviço ainda pode ser iniciado manualmente).

### Bloqueio Total (Segurança/Conflitos)
*   **`mask`**: "Mascara" o serviço, vinculando-o ao `/dev/null`. Isso impede que o serviço seja iniciado de qualquer forma, inclusive manualmente ou por outro serviço que dependa dele.
*   **`unmask`**: Remove a máscara, permitindo que o serviço volte a ser iniciado normalmente.
```

3. Para sair do Goose:

```bash
exit
```

## Troubleshooting de serviços

Ao investigar uma falha de serviço, siga uma ordem.

1. A unit existe?
2. Ela foi carregada?
3. O `ExecStart` aponta para algo válido?
4. O processo iniciou?
5. O serviço ficou em `failed`?
6. O `status` mostra erro?
7. O `journalctl` mostra causa mais clara?
8. Existe porta em escuta?
9. A aplicação responde?

Comandos úteis:

```bash
systemctl status nome-do-servico --no-pager
systemctl is-failed nome-do-servico
systemctl show -p ActiveState,SubState,Result,ExecMainStatus nome-do-servico
journalctl -u nome-do-servico -n 20 --no-pager
journalctl -u nome-do-servico --since "10 minutes ago"
journalctl -xeu nome-do-servico --no-pager
journalctl -b -u nome-do-servico --no-pager
systemctl reset-failed nome-do-servico
```

### LAB 7.12 - Simular falha e investigar

Neste **laboratório**, você vai aprender como simular falha e investigar.

1. Na **instância de aplicações**, provoque uma falha controlada:

```bash
sudo mv /srv/703/app/app703.py /srv/703/app/app703.py.bkp
sudo systemctl restart app703
```

2. Investigue:

```bash
systemctl status app703 --no-pager
systemctl is-failed app703
systemctl show -p ActiveState,SubState,Result,ExecMainStatus app703
journalctl -u app703 -n 20 --no-pager
journalctl -xeu app703 --no-pager
```

3. Corrija:

```bash
sudo mv /srv/703/app/app703.py.bkp /srv/703/app/app703.py
sudo chmod 755 /srv/703/app/app703.py
sudo systemctl reset-failed app703
sudo systemctl start app703
```

4. Valide:

```bash
systemctl status app703 --no-pager
curl http://127.0.0.1:8001
```

Objetivo:

* treinar leitura de falha sem agir no escuro;
* usar `status`, `show` e `journalctl` juntos;
* reforçar o método de troubleshooting.

### LAB 7.13 - Validar unit file

Neste **laboratório**, você vai aprender como validar unit file.

1. Na **instância de aplicações**, execute:

```bash
sudo systemd-analyze verify /etc/systemd/system/app703.service
```

Objetivo:

* tratar validação de unit como passo operacional;

#### Checkpoint com Goose - falha de serviço

Agora use o Goose para revisar uma saída real de troubleshooting.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, copie uma das saídas abaixo:

```bash
systemctl status app703 --no-pager
journalctl -u app703 -n 20 --no-pager
systemctl cat app703
systemctl show -p ActiveState,SubState,Result,ExecMainStatus app703
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Use um dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta esta saída de systemctl/journalctl.

Diga:
1. qual é o estado do serviço;
2. qual parece ser a causa mais provável;
3. quais comandos eu deveria usar para validar;
4. o que eu não devo fazer automaticamente.

Saída:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Revise esta unit do systemd.

Diga se há algo incoerente em:
- User;
- Group;
- WorkingDirectory;
- Environment;
- ExecStart;
- Restart.

Unit:

COLE_AQUI_A_UNIT
```

**Opção 3**

```text
Não execute comandos.

Explique um método curto para investigar serviço systemd em failed.

Inclua:
systemctl status
systemctl show
journalctl -u
systemctl cat
ss -lntp
```

Exemplo de resposta para a **opção 3**:

```text
Para investigar um serviço `systemd` em estado **failed**, siga este fluxo lógico:

1.  **Visão Geral**: Use `systemctl status <serviço>` para ver o estado atual, o PID (se existir) e as últimas linhas de log. É o ponto de partida para identificar o erro básico.
2.  **Análise de Logs**: Execute `journalctl -u <serviço> -e` para ler todo o histórico de logs específico daquela unidade. O parâmetro `-e` leva você ao final do arquivo, onde estão os erros mais recentes.
3.  **Verificação de Configuração**: Use `systemctl cat <serviço>` para exibir o conteúdo do arquivo de unidade (`.service`). Verifique se o caminho do executável (`ExecStart`), o usuário ou as variáveis de ambiente estão corretos.
4.  **Propriedades Detalhadas**: Use `systemctl show <serviço>` para extrair propriedades internas do systemd (como limites de memória, timeouts ou dependências) que não aparecem no `status`.
5.  **Conflitos de Rede**: Se o serviço for um servidor (ex: Nginx, MySQL) e falhou ao iniciar, use `ss -lntp` para verificar se a porta que o serviço tenta utilizar já está sendo ocupada por outro processo.
```

4. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o comportamento real do ambiente. A IA ajuda a organizar hipóteses, mas a confirmação vem dos comandos.

#### Boas práticas

* Não pare serviços críticos, como SSH, sem plano de retorno;
* Não teste `stop`, `disable` ou `mask` em serviço de acesso remoto durante sessão única;
* Use `/etc/systemd/system` para units criadas no **laboratório**;
* Evite editar units fornecidas por pacotes;
* Use `systemctl edit` para overrides;
* Rode `daemon-reload` após alterar unit files;
* Valide units com `systemd-analyze verify`;
* Leia `systemctl status` e `journalctl` antes de reiniciar repetidamente;
* Relacione sempre serviço, processo e porta;
* Use o Goose apenas para revisar hipóteses, nunca para substituir a validação manual.

#### Encerramento do **laboratório**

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

* Nesta aula, você entendeu o papel do `systemd` no boot e na gestão de serviços;
* Identificou o PID 1, o target padrão e o estado geral do sistema;
* Trabalhou com units, targets, serviços, processos e portas;
* Usou `systemctl` para consultar, iniciar, reiniciar, habilitar, desabilitar, mascarar e diagnosticar serviços;
* Inspecionou units com `systemctl cat`, `systemctl show` e `systemctl list-dependencies`;
* Criou a aplicação `app703` e registrou essa aplicação como serviço real na **instância de aplicações**;
* Validou o serviço com `curl`, `pgrep`, `ss`, `lsof` e `journalctl`;
* Alterou a configuração da unit com override usando `systemctl edit`;
* Simulou uma falha, investigou com `systemctl status` e `journalctl`, corrigiu o problema e validou o serviço novamente;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar conceitos, unit files e hipóteses de troubleshooting.
