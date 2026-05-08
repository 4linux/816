
# Rede e acesso remoto

**Competências da aula**

* Entender conectividade de rede no Linux em nível prático;
* Identificar interfaces, endereços IP, rotas, gateway, portas e serviços;
* Diferenciar IP privado, IP público, loopback, rota e porta;
* Usar ferramentas como `ip`, `ping`, `ip route get`, `ip neigh`, `ss`, `curl`, `nc`, `traceroute`, `host`, `dig` e `resolvectl`;
* Validar comunicação entre a **instância de operações** e a **instância de aplicações**;
* Testar acesso remoto seguro com SSH entre as instâncias;
* Transferir arquivos com `scp` e `sftp`;
* Revisar o impacto do hardening de SSH na conectividade;
* Diagnosticar falhas simples de nome, rota, porta, serviço e autenticação;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar sintomas e montar checklists de troubleshooting de rede.

## Projeto da aula

Nesta aula, você vai consolidar a conectividade do laboratório e aprender a diagnosticar rede com método.

Até aqui, o ambiente já possui duas instâncias, acesso SSH por chave, serviço `app703`, logs e troubleshooting básico. Agora o foco será entender:

* como uma instância alcança a outra;
* qual IP deve ser usado em cada cenário;
* como verificar rotas;
* como validar portas;
* como testar HTTP com `curl`;
* como diferenciar falha de rede, serviço, firewall, DNS ou autenticação.

A **instância de aplicações (`sysadmin-app-server`)** continuará sendo o alvo principal da administração e execução do serviço `app703`.

A **instância de operações (`sysadmin-ops-server`)** continuará sendo o ponto de apoio administrativo, diagnóstico e uso do **Goose** nos checkpoints.

## Fundamentos práticos de rede para sysadmin

Nesta aula, rede será tratada do ponto de vista operacional.

O objetivo não é aprofundar teoria de subnetting, mas garantir que o Sysadmin consiga responder perguntas como:

* qual IP esta máquina possui?
* qual interface está ativa?
* qual rota será usada?
* a outra instância responde?
* a porta do serviço está aberta?
* o problema parece ser DNS, rota, firewall, serviço ou autenticação?

#### Conceitos importantes

| Conceito  | Significado prático                              |
| --------- | ------------------------------------------------ |
| Host      | máquina ou servidor na rede                      |
| Interface | placa ou dispositivo de rede do sistema          |
| IP        | endereço da máquina na rede                      |
| Gateway   | caminho de saída para outras redes               |
| Rota      | regra de encaminhamento usada pelo kernel        |
| Porta     | ponto lógico de acesso a um serviço              |
| Loopback  | endereço local do próprio host, como `127.0.0.1` |

## IP privado, IP público e cloud

Na GCP, cada instância pode ter:

* **IP privado**: usado para comunicação interna dentro da VPC;
* **IP público**: usado para acesso externo, quando configurado.

No laboratório:

* a **instância de operações** deve acessar a **instância de aplicações** preferencialmente pelo **IP privado**;
* o acesso externo ao ambiente pode depender de **IP público** e regras de firewall da GCP;
* um serviço pode funcionar localmente e ainda assim não estar acessível de outro host.

Isso acontece porque conectividade depende de várias camadas:

```text
IP -> rota -> firewall -> porta -> serviço -> aplicação
```

## TCP, UDP e portas

O curso usa principalmente serviços TCP.

Portas importantes:

| Porta      | Uso                      |
| ---------- | ------------------------ |
| `22/tcp`   | SSH                      |
| `80/tcp`   | HTTP                     |
| `443/tcp`  | HTTPS                    |
| `8001/tcp` | backend simples `app703` |

Uma máquina pode responder a `ping`, mas ainda assim não ter a porta do serviço aberta. Por isso, testar IP não substitui testar porta e aplicação.

## Interfaces e rotas no Linux

Em distribuições modernas, as interfaces podem ter nomes como:

* `ens4`;
* `enp0s3`;
* `eth0`;
* `lo`.

O importante é não assumir o nome da interface. Use comandos para descobrir.

### LAB 10.1 - Iniciar o ambiente e identificar interfaces, IPs e rotas

Neste **laboratório**, você vai iniciar as instâncias e ler o estado inicial da rede.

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
ip addr show
ip -br addr
ip -br link
hostname -I
ip route
ip route show default
```

9. Na **instância de operações**, execute:

```bash
hostname
ip addr show
ip -br addr
ip -br link
hostname -I
ip route
ip route show default
```

Observe:

* quais interfaces existem;
* quais estão `UP`;
* quais IPs são privados;
* qual é o endereço de loopback;
* qual é a rota padrão;
* qual gateway será usado para tráfego externo.

## Rota efetiva com `ip route get`

Além de listar rotas, é muito útil perguntar ao kernel qual caminho ele usaria para um destino específico.

Exemplos:

```bash
ip route get 8.8.8.8
ip route get IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
```

Esse comando ajuda a descobrir:

* interface de saída;
* IP de origem escolhido;
* gateway usado;
* caminho efetivo para o destino.

## `ping` e conectividade básica

O `ping` ajuda a testar se um host responde por ICMP.

Exemplos:

```bash
ping -c 4 127.0.0.1
ping -c 4 IP_PRIVADO_DA_OUTRA_INSTANCIA
ping -c 4 8.8.8.8
```

O `ping` ajuda a responder:

* o host responde?
* existe perda?
* existe latência?
* o problema é total ou intermitente?

Mas ele **não garante** que uma porta ou aplicação esteja funcionando.

## `ip neigh` e vizinhança local

O `ip neigh` mostra vizinhos conhecidos pelo host, geralmente associados à resolução IP/MAC em rede local.

```bash
ip neigh
```

Ele ajuda a lembrar que nem todo problema de rede é DNS ou aplicação. Às vezes, a comunicação local nem chegou corretamente ao vizinho esperado.

### LAB 10.2 - Validar comunicação entre as instâncias

Neste **laboratório**, você vai aprender como validar comunicação entre as instâncias.

1. Primeiro, descubra o IP privado em cada instância:

```bash
ip -br addr
```

2. Na **instância de operações**, teste a **instância de aplicações**:

```bash
ping -c 4 IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
ip route get IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
ip neigh
```

3. Na **instância de aplicações**, teste a **instância de operações**:

```bash
ping -c 4 IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES
ip route get IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES
ip neigh
```

Objetivo:

* validar comunicação interna;
* diferenciar alcance interno e externo;
* ler a rota efetiva;
* observar vizinhança de rede.

## Portas com `ss`

O `ss` mostra sockets de rede, portas em escuta e conexões.

Comandos úteis:

```bash
ss -lnt
ss -lntp
ss -ta
ss -lun
```

Leitura prática:

* `-l`: portas em escuta;
* `-n`: não resolve nomes;
* `-t`: TCP;
* `-u`: UDP;
* `-p`: mostra processo associado, quando permitido.

Perguntas que o `ss` ajuda a responder:

* a porta 22 está em escuta?
* a porta 8001 está aberta?
* qual processo está associado à porta?
* o serviço está ouvindo em `127.0.0.1` ou em outro endereço?

## Teste de porta com `nc`

O `nc`, ou netcat, é útil para testar porta TCP de forma direta.

Exemplos:

```bash
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 22
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 8001
```

Se o comando não estiver disponível, instale na **instância de operações**:

```bash
sudo dnf install -y nmap-ncat
```

Na **instância de aplicações**, se necessário:

```bash
sudo apt update
sudo apt install -y netcat-openbsd
```

## `curl` como teste de aplicação

O `curl` testa o serviço em nível de aplicação.

Exemplos:

```bash
curl http://127.0.0.1:8001
curl http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
curl -I http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
curl -v http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
curl --connect-timeout 3 http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
```

Leitura prática:

* `ping` testa alcance;
* `nc` testa porta;
* `curl` testa resposta da aplicação.

### LAB 10.3 - Relacionar serviço, processo, porta e aplicação

Neste **laboratório**, você vai aprender como relacionar serviço, processo, porta e aplicação.

1. Na **instância de aplicações**, atualize a aplicação para permitir o acesso remoto:

```bash
sudo sed -i 's/HOST = "127.0.0.1"/HOST = "0.0.0.0"/' /srv/703/app/app703.py
sudo systemctl restart app703
```

2. Na **instância de aplicações**, confirme o serviço local e rede interna:

```bash
systemctl status app703 --no-pager
ss -lntp | grep ':8001 '
curl http://127.0.0.1:8001
curl http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
```

3. Abra uma nova guia no Cloud Shell, através do ícone **+** para liberar a porta **8001** no Firewall.

![Abrir nova guia no Cloud Shell](images/add-firewall-gcp.png)

4. Você precisa garantir que exista uma regra de firewall na GCP permitindo o tráfego interno.

```bash
gcloud compute firewall-rules create allow-app703-internal \
    --direction=INGRESS \
    --priority=1000 \
    --network=vpc-sysadmin \
    --action=ALLOW \
    --rules=tcp:8001 \
    --source-ranges=10.128.0.0/9
```

**Explicação**

* **`gcloud compute firewall-rules create allow-app703-internal \`**: Inicia a criação de uma nova regra de firewall chamada `allow-app703-internal`.
* **`--direction=INGRESS \`**: Define que a regra se aplica ao tráfego de **entrada** (que chega na instância).
* **`--priority=1000 \`**: Define a ordem de importância da regra (quanto menor o número, maior a prioridade).
* **`--network=vpc-sysadmin \`**: Especifica em qual rede VPC da GCP essa regra será aplicada.
* **`--action=ALLOW \`**: Define a ação da regra como **permitir** (liberar) o tráfego.
* **`--rules=tcp:8001 \`**: Especifica o protocolo (**TCP**) e a porta (**8001**) que serão abertos.
* **`--source-ranges=10.128.0.0/9`**: Restringe a origem do tráfego apenas para IPs da rede interna (neste caso, o range da GCP).

5. Na **instância de operações**, teste a aplicação pela rede interna:

```bash
sudo dnf install -y nmap-ncat
ping -c 4 IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 8001
curl http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
curl -v http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
curl --connect-timeout 3 http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
```

6. Na **instância de aplicações**, observe os logs da aplicação:

```bash
journalctl -u app703 -n 20 --no-pager
```

Objetivo:

* diferenciar teste local e remoto;
* validar porta e aplicação;
* relacionar serviço, processo, porta e log;
* reforçar que “host responde” não significa “serviço funciona”.

## Caminho de rede e resolução de nomes

O `traceroute` ajuda a observar o caminho até um destino.

1. Na **instância de aplicações**, instale se necessário:

```bash
sudo apt update
sudo apt install -y traceroute dnsutils
```

2. Na **instância de operações**, instale se necessário:

```bash
sudo dnf install -y traceroute bind-utils
```

3. Exemplo:

```bash
traceroute 8.8.8.8
```

4. Para DNS, use:

```bash
host google.com
dig google.com +short
```

5. Quando disponível, use também:

```bash
resolvectl status 2>/dev/null
resolvectl query google.com 2>/dev/null
resolvectl query 8.8.8.8 2>/dev/null
```

Leitura prática:

* se IP funciona e nome não, o problema pode ser DNS;
* se nome resolve, mas conexão falha, o problema pode ser rota, firewall, porta ou serviço;
* `resolvectl` é complementar e depende do resolvedor usado pelo sistema.

### LAB 10.4 - Testar caminho e DNS

Neste **laboratório**, você vai aprender como testar caminho e DNS.

1. Na **instância de aplicações**, execute:

```bash
sudo apt install traceroute -y
traceroute 8.8.8.8
host google.com
dig google.com +short
ping -c 2 google.com
ping -c 2 8.8.8.8
resolvectl status 2>/dev/null
resolvectl query google.com 2>/dev/null
```

2. Na **instância de operações**, execute:

```bash
sudo dnf install traceroute -y
traceroute 8.8.8.8
host google.com
dig google.com +short
ping -c 2 google.com
ping -c 2 8.8.8.8
resolvectl status 2>/dev/null
resolvectl query google.com 2>/dev/null
```

Objetivo:

* comparar teste por nome e por IP;
* distinguir DNS de conectividade IP;
* conhecer ferramentas complementares de diagnóstico.

## `nmcli` como ferramenta complementar

O `nmcli` é a interface de linha de comando do NetworkManager.

Ele pode ajudar a ver:

* dispositivos;
* conexões;
* estado da rede.

Comandos úteis:

```bash
nmcli dev status 2>/dev/null
nmcli con show 2>/dev/null
nmcli device show 2>/dev/null
```

### LAB 10.5 - Inspecionar rede com `nmcli`

Neste **laboratório**, você vai aprender como inspecionar rede com `nmcli`.

1. Na **instância de aplicações**, execute:

```bash
sudo apt install network-manager -y
nmcli dev status 2>/dev/null
```

2. Na **instância de operações**, execute:

```bash
nmcli dev status 2>/dev/null
```

#### Checkpoint com Goose - conectividade e portas

Agora use o Goose para revisar sintomas de conectividade.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações** ou na **instância de operações**, copie uma das saídas abaixo:

```bash
ip -br addr
ip route
ip route get IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
ss -lntp
curl -v http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 8001
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta esta saída de diagnóstico de rede.

Diga:
1. qual informação aparece;
2. se o sintoma parece IP, rota, porta, serviço ou aplicação;
3. quais comandos eu deveria usar para confirmar;
4. o que eu não devo concluir automaticamente.

Saída:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Explique de forma curta a diferença entre:

ping
ip route get
ss -lntp
nc -zv
curl -v

Use como contexto o acesso da instância de operações para a aplicação app703.
```

**Opção 3**

```text
Não execute comandos.

Monte um checklist curto para investigar quando um host responde ao ping, mas a aplicação HTTP não abre.

Inclua:
ip route get
ss -lntp
nc -zv
curl -v
systemctl status
journalctl -u
```

Exemplo de resposta para a **opção 3**:

```text
Aqui está um checklist lógico para investigar por que o ping funciona (conectividade básica), mas a aplicação HTTP não responde:

### Checklist: Host responde ao Ping, mas HTTP falha

- [ ] **Verificar Rota de Rede:**
  `ip route get <IP_do_destino>`
  *(Confirma se o host sabe por qual interface e gateway deve enviar os pacotes para aquele destino específico)*

- [ ] **Verificar Porta Aberta (Listening):**
  `ss -lntp`
  *(Verifica se a aplicação está realmente "ouvindo" na porta HTTP — ex: 80 ou 443 — e em qual interface/IP ela está vinculada)*

- [ ] **Testar Conectividade TCP (Handshake):**
  `nc -zv <IP> <porta>`
  *(Valida se a porta está acessível e se não há um firewall bloqueando o tráfego TCP, ignorando a camada de aplicação)*

- [ ] **Analisar Resposta HTTP (Verbose):**
  `curl -v http://<IP>:<porta>`
  *(Exibe o handshake detalhado e os headers. Ajuda a identificar se o erro é de timeout, recusa de conexão ou um erro 5xx do servidor)*

- [ ] **Checar Estado do Serviço:**
  `systemctl status <serviço_http>`
  *(Verifica se o processo do servidor web/aplicação está em execução ou se sofreu um crash)*

- [ ] **Investigar Logs da Aplicação:**
  `journalctl -u <serviço_http>`
  *(Busca por erros internos da aplicação, falhas de configuração ou problemas de permissão que impeçam a resposta HTTP)*
```

4. Para sair do Goose:

```bash
exit
```

## SSH

O SSH continua sendo o principal mecanismo de acesso administrativo remoto do curso.

Nesta aula, ele será revisado como parte da conectividade validada com método.

O que confirmar:

* a porta 22 está em escuta;
* o serviço SSH está ativo;
* o acesso por chave funciona;
* a rota até o host existe;
* o usuário remoto está correto;
* o hardening não bloqueou o acesso esperado.

## `ssh-copy-id`, `scp` e `sftp`

O `ssh-copy-id` instala uma chave pública no `authorized_keys` remoto:

```bash
ssh-copy-id -i ~/.ssh/703-admin.pub admin703@IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
```

O `scp` copia arquivos por SSH:

```bash
scp -i ~/.ssh/703-admin arquivo.txt admin703@IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:/tmp/
```

O `sftp` permite transferência interativa:

```bash
sftp -i ~/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
```

### LAB 10.6 - Validar SSH e transferir arquivos

Neste **laboratório**, você vai aprender como validar SSH e transferir arquivos.

1. Na **instância de aplicações**, teste a porta SSH:

```bash
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES 22
```

Resultado esperado:

```text
Ncat: Version 7.92 ( https://nmap.org/ncat )
Ncat: Connected to 10.128.0.2:22.
Ncat: 0 bytes sent, 0 bytes received in 0.02 seconds.
```

2. Valide o acesso:

```bash
sudo su - admin703
ssh -i ~/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES
```

3. Depois de conectar:

```bash
whoami
hostname
ip -br addr
exit
```

4. Crie um arquivo de teste na **instância de aplicações**:

```bash
echo "arquivo transferido da instância de aplicações" > ~/teste-rede-703.txt
```

5. Envie com `scp`:

```bash
scp -i ~/.ssh/703-admin ~/teste-rede-703.txt admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES:/tmp/
```

6. Conecte por SSH e valide:

```bash
ssh -i ~/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES
ls -l /tmp/teste-rede-703.txt
cat /tmp/teste-rede-703.txt
exit
```

7. Teste `sftp`:

```bash
echo "novo teste" > ~/teste-sftp-703.txt
sftp -i ~/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES
```

8. Dentro do `sftp`, use:

```text
ls
cd /tmp
put teste-sftp-703.txt
ls
exit
```

Objetivo:

* confirmar acesso administrativo interno;
* priorizar IP privado entre as instâncias;
* consolidar transferência segura;
* reforçar a instância de operações como ponto administrativo.

## Revisão do hardening de SSH

Nas aulas anteriores, o acesso SSH foi endurecido com diretivas como:

```text
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
AllowUsers admin703
```

Essas medidas aumentam segurança, mas também mudam os sintomas de erro.

Exemplos:

* usuário errado: acesso negado;
* chave errada: `Permission denied (publickey)`;
* `AllowUsers`: bloqueia usuário não listado;
* porta aberta com autenticação falhando: problema não é rede pura.

### LAB 10.7 - Revisar configuração de SSH

Neste **laboratório**, você vai aprender como revisar configuração de SSH.

1. Na **instância de operações**, execute:

```bash
sudo grep -E '^(PermitRootLogin|PubkeyAuthentication|PasswordAuthentication|AllowUsers)' /etc/ssh/sshd_config
sudo sshd -t
systemctl status sshd --no-pager 2>/dev/null
ss -lntp | grep ':22 '
```

2. Na **instância de aplicações**, teste:

```bash
ssh -v -i ~/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES
```

3. Para sair da instância, execute:

```bash
exit
```

Objetivo:

* validar sintaxe do SSH;
* confirmar porta em escuta;
* relacionar hardening com sintomas de acesso;
* usar `ssh -v` para diagnóstico inicial.

## Diagnóstico de falhas de conectividade

Quando algo falha, siga uma ordem.

1. A interface está ativa?
2. O host tem IP?
3. Existe rota?
4. O destino responde a `ping`?
5. O nome resolve?
6. A porta está aberta no destino?
7. O serviço está ativo?
8. A regra de firewall da GCP permite o tráfego?
9. O erro é rede ou autenticação?

#### Cenário: "não consigo acessar por SSH"

Investigue:

```bash
ping -c 2 IP_DO_DESTINO
nc -zv IP_DO_DESTINO 22
ssh -v -i ~/.ssh/703-admin admin703@IP_DO_DESTINO
```

No destino:

```bash
ss -lntp | grep ':22 '
systemctl status ssh --no-pager 2>/dev/null || systemctl status sshd --no-pager
journalctl -u ssh.service -n 20 --no-pager 2>/dev/null
journalctl -u sshd.service -n 20 --no-pager 2>/dev/null
```

#### Cenário: "o host responde ao ping, mas o serviço não abre"

Investigue:

```bash
curl -v http://IP_DO_DESTINO:8001
nc -zv IP_DO_DESTINO 8001
```

No destino:

```bash
ss -lntp | grep 8001
systemctl status app703 --no-pager
journalctl -u app703.service -n 20 --no-pager
```

#### Cenário: "o nome não resolve"

Investigue:

```bash
host nome
dig nome +short
resolvectl query nome 2>/dev/null
ping -c 2 IP
```

#### Cenário: "funciona localmente, mas não de outro host"

No host do serviço:

```bash
curl http://127.0.0.1:8001
ss -lntp | grep 8001
systemctl status app703 --no-pager
```

No host remoto:

```bash
curl -v http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 8001
ip route get IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
```

### LAB 10.8 - Simular falha de serviço não acessível pela porta

Neste **laboratório**, você vai aprender como simular falha de serviço não acessível pela porta.

1. Na **instância de aplicações**, pare o serviço:

```bash
sudo systemctl stop app703
```

2. Na **instância de operações**, teste:

```bash
curl -v http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 8001
```

3. Na **instância de aplicações**, investigue:

```bash
systemctl status app703 --no-pager
ss -lntp | grep 8001
journalctl -u app703 -n 20 --no-pager
```

4. Corrija:

```bash
sudo systemctl start app703
curl http://127.0.0.1:8001
```

5. Na **instância de operações**, valide novamente:

```bash
curl http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
```

Objetivo:

* entender que host acessível não significa serviço acessível;
* reforçar leitura de porta, serviço e aplicação.

### LAB 10.9 - Simular falha simples de DNS

Neste **laboratório**, você vai aprender como simular falha simples de DNS.

1. Na **instância de aplicações**, teste um nome inexistente:

```bash
host exemplo-que-nao-existe-703.local
```

2. Depois teste um IP conhecido:

```bash
ping -c 2 8.8.8.8
```

3. Agora compare com um nome válido:

```bash
host google.com
dig google.com +short
resolvectl query google.com 2>/dev/null
ping -c 2 google.com
```

Objetivo:

* diferenciar falha de resolução de nome e falha de conectividade IP.

### LAB 10.10 - Validar publicação interna do backend

Neste **laboratório**, você vai aprender como validar publicação interna do backend.

1. Na **instância de operações**, execute:

```bash
curl http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES:8001
nc -zv IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 8001
```

2. Na **instância de aplicações**, veja os logs:

```bash
journalctl -u app703 -n 20 --no-pager
```

Objetivo:

* confirmar que a aplicação está acessível por outro host;
* preparar a base para publicação posterior com NGINX.

#### Checkpoint com Goose - troubleshooting de rede

Agora use o Goose para transformar um sintoma em checklist.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Colete um dos cenários abaixo:

```bash
ip addr
ip route
ping -c 4 IP_DO_DESTINO
ss -lntp
curl -v http://IP_DO_DESTINO:8001
nc -zv IP_DO_DESTINO 8001
ssh -v -i ~/.ssh/703-admin admin703@IP_DO_DESTINO
host google.com
dig google.com +short
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Transforme este sintoma de rede em um checklist curto de investigação.

Diga:
1. qual camada parece falhar;
2. quais evidências sustentam isso;
3. quais comandos eu deveria executar em seguida;
4. o que eu não devo alterar sem confirmar.

Saída:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Explique como diferenciar falha de:

- DNS;
- rota;
- firewall;
- porta fechada;
- serviço parado;
- autenticação SSH.

Use exemplos com ping, host, dig, ip route get, nc, curl, ss e ssh -v.
```

**Opção 3**

```text
Não execute comandos.

Monte uma ordem segura para investigar quando a aplicação app703 funciona localmente, mas não abre a partir da instância de operações.

Inclua:
curl local
ss -lntp
systemctl status
journalctl -u
ip route get
nc -zv
curl -v
firewall da GCP
```

Exemplo de resposta para a **opção 2**:

```text
Aqui está o guia de diferenciação:

### 1. Falha de DNS
O computador não consegue traduzir o nome (ex: `google.com`) em um endereço IP.
*   **Teste:** `host google.com` ou `dig google.com`.
*   **Sinal de falha:** O comando retorna `NXDOMAIN` ou não retorna nenhum IP.
*   **Diferencial:** O `ping <nome>` falha, mas o `ping <IP_do_servidor>` funciona.

### 2. Falha de Rota
O pacote não sabe qual caminho seguir para chegar ao destino ou o gateway não conhece a rede.
*   **Teste:** `ip route get <IP_do_destino>` ou `ping <IP_do_destino>`.
*   **Sinal de falha:** O `ip route get` retorna `Network is unreachable`. O `ping` retorna `Destination Host Unreachable`.
*   **Diferencial:** A falha ocorre na camada de rede (L3), antes mesmo de tentar tocar na porta do serviço.

### 3. Falha de Firewall (Drop)
O host está vivo e a rota existe, mas o firewall descarta o pacote silenciosamente.
*   **Teste:** `nc -zv <IP> <porta>` ou `curl -v <IP>`.
*   **Sinal de falha:** O comando "trava" e termina em **Timeout** (ex: `Connection timed out`).
*   **Diferencial:** O `ping` geralmente funciona (se o ICMP estiver liberado), mas o `nc` ou `curl` ficam aguardando infinitamente sem resposta.

### 4. Porta Fechada (Connection Refused)
O pacote chega ao servidor, mas o sistema operacional do destino avisa que não há nada ouvindo naquela porta.
*   **Teste:** `nc -zv <IP> <porta>` ou `curl -v <IP>`.
*   **Sinal de falha:** Retorno imediato de **Connection refused**.
*   **Diferencial:** Diferente do firewall, aqui o servidor **responde** dizendo que a porta está fechada. Não há espera (timeout).

### 5. Serviço Parado (Visão Interna)
Quando você está dentro do servidor e quer saber por que a porta está fechada.
*   **Teste:** `ss -lntp`.
*   **Sinal de falha:** O comando `ss` não mostra nenhum processo escutando (`LISTEN`) na porta esperada (ex: 80, 443, 22).
*   **Diferencial:** Confirma que o problema não é rede/firewall, mas sim que o software da aplicação não está em execução.

### 6. Falha de Autenticação SSH
A conexão TCP foi estabelecida com sucesso, mas o servidor rejeitou as credenciais.
*   **Teste:** `ssh -v usuario@<IP>`.
*   **Sinal de falha:** O log do `-v` mostra o handshake completo, mas termina com `Permission denied (publickey,password)`.
*   **Diferencial:** Você vê a mensagem de "Welcome" ou o banner do servidor SSH antes do erro, provando que a rede, a rota e a porta estão perfeitas; o problema é apenas a senha ou a chave.

---

### Resumo Rápido para Diagnóstico:

| Sintoma                   | Ferramenta     | Resultado Típico           | Diagnóstico        |
|---------------------------|----------------|----------------------------|--------------------|
| Nome $\rightarrow$ IP     | `host` / `dig` | `NXDOMAIN` / Sem resposta  | **DNS**            |
| IP $\rightarrow$ Destino  | `ip route get` | `Network unreachable`      | **Rota**           |
| TCP $\rightarrow$ Porta   | `nc` / `curl`  | `Connection timed out`     | **Firewall**       |
| TCP $\rightarrow$ Porta   | `nc` / `curl`  | `Connection refused`       | **Porta Fechada**  |
| Local $\rightarrow$ Porta | `ss -lntp`     | Porta não aparece na lista | **Serviço Parado** |
| Login $\rightarrow$ SSH   | `ssh -v`       | `Permission denied`        | **Autenticação**   |
```

4. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o comportamento real do ambiente. A IA ajuda a organizar hipóteses, mas a confirmação vem dos comandos.

## Ferramentas complementares

Alguns comandos podem aparecer em ambientes reais, mas não serão o centro desta aula.

#### `ethtool`

Mostra informações da interface:

```bash
ethtool NOME_DA_INTERFACE
```

#### `mtr`

Combina ideias de `ping` e `traceroute`:

```bash
mtr google.com
```

#### `ifup`, `ifdown` e `ifquery`

Podem aparecer em algumas distribuições, especialmente em ambientes mais tradicionais, mas nesta aula o foco será:

* `ip`;
* `ss`;
* `curl`;
* `nc`;

#### Boas práticas

* Teste primeiro por IP e depois por nome;
* Diferencie alcance de host e disponibilidade de serviço;
* Antes de concluir “rede caiu”, confira porta e serviço;
* Prefira IP privado entre as instâncias do laboratório;
* Use `curl` para validar aplicação;
* Use `ss` para validar escuta local;
* Use `nc` para validar porta remotamente;
* Use `ssh -v` para investigar autenticação;
* Ao revisar GCP, lembre de VPC, sub-rede, rota e regras de firewall;
* Use o Goose para organizar hipóteses, não para substituir validação manual.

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

* Nesta aula, você consolidou a leitura prática de rede no Linux;
* Identificou interfaces, IPs, rotas, gateway, loopback, portas e serviços;
* Usou `ip`, `ip route get`, `ping`, `ip neigh`, `ss`, `curl`, `nc`, `traceroute`, `host`, `dig`, `resolvectl` e `nmcli`;
* Validou comunicação entre a **instância de operações** e a **instância de aplicações**;
* Testou o backend `app703` localmente e remotamente;
* Revisou acesso SSH por chave e transferência segura com `scp` e `sftp`;
* Relacionou sintomas de rede com DNS, rota, porta, serviço, firewall e autenticação;
* Simulou falhas simples de serviço e DNS para praticar diagnóstico;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar saídas, organizar hipóteses e montar checklists de troubleshooting;
* Preparou a base para as próximas aulas de armazenamento, backup e publicação final do ambiente.
