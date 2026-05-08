
# Hardening básico e projeto final

## Competências da aula

* Revisar manutenção, serviços, portas, logs, backup, storage e acesso remoto do servidor final;
* Aplicar um checklist básico de hardening e prontidão operacional;
* Instalar, configurar e validar o **NGINX** como frontend do ambiente;
* Publicar a aplicação `app703` por proxy reverso;
* Validar o serviço final localmente e a partir da **instância de operações**;
* Correlacionar sintomas com serviço, porta, processo, logs, backup e storage;
* Executar um capstone final com falhas simuladas;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar hipóteses, logs e causa raiz.

## Projeto da aula

Nesta aula, você vai fechar o ciclo do curso.

O ambiente criado ao longo das aulas será tratado como um **servidor Linux publicável em cloud**, com aplicação simples, proxy reverso, acesso SSH seguro, logs, backup, storage persistente e método de troubleshooting.

A **instância de aplicações (`sysadmin-app-server`)** será o servidor final do projeto.

A **instância de operações (`sysadmin-ops-server`)** continuará sendo o ponto de apoio administrativo, validação remota, troubleshooting e uso do **Goose** nos checkpoints.

Ao final da aula, você deverá ter:

* servidor atualizado e revisado;
* SSH, logs, backup e storage validados;
* NGINX ativo e configurado como frontend;
* `app703` publicado atrás do NGINX;
* checklist básico de “production-ready” preenchido;
* capstone final executado com falhas simuladas e correção guiada.

## O que significa hardening básico

Neste curso, **hardening básico** não significa transformar o servidor em uma arquitetura corporativa complexa.

Aqui, significa garantir que o servidor esteja:

* atualizado;
* com acesso administrativo controlado;
* com serviços necessários ativos;
* com portas expostas de forma intencional;
* com permissões coerentes;
* com logs úteis;
* com backup funcional;
* com storage persistente;
* com aplicação publicada e validada;
* com método claro de troubleshooting.

O foco é sair com um servidor **limpo, coerente e verificável**.

### LAB 13.1 - Iniciar o ambiente e revisar a saúde geral do servidor

Neste **laboratório**, você vai iniciar as instâncias e revisar a saúde geral do servidor.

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
uptime
systemctl is-system-running
systemctl --failed
sudo df -Th
free -h
swapon --show
lsblk -f
findmnt
ip -br addr
ip route
ss -lntp
```

Observe:

* se há units falhadas;
* se existe espaço suficiente em disco;
* se o storage de backup está montado;
* quais portas estão em escuta;
* se o sistema está em estado operacional aceitável.

## Atualizações e manutenção básica

Servidor pronto para operação precisa estar minimamente mantido.

Na prática, isso envolve:

* atualizar metadados de pacotes;
* aplicar atualizações com critério;
* remover dependências órfãs;
* limpar cache desnecessário;
* validar serviços depois da atualização.

### LAB 13.2 - Atualizar o servidor e revisar serviços

Neste **laboratório**, você vai iniciar aprender como atualizar o servidor e revisar serviços.

1. Na **instância de aplicações**, execute:

```bash
sudo apt update
sudo apt list --upgradable
sudo apt upgrade -y
sudo apt autoremove -y
sudo apt autoclean
```

2. Na **instância de operações**, execute:

```bash
sudo dnf check-update
sudo dnf list updates
sudo dnf upgrade -y
sudo dnf autoremove -y
sudo dnf clean all
```

3. Na **instância de aplicações**, valide serviços principais:

```bash
systemctl status ssh --no-pager
systemctl status app703 --no-pager
systemctl status nginx --no-pager 2>/dev/null || true
```

4. Revise serviços e portas:

```bash
systemctl list-units --type=service --state=running
ss -lntp
ss -lunp
```

Responda:

* quais serviços estão ativos?
* quais portas estão abertas?
* a porta `22` está aberta de forma intencional?
* a porta `8001` precisa estar acessível fora do host?
* a porta `80` será o ponto principal de publicação?

## Revisão de SSH e acesso administrativo

O SSH precisa estar seguro e funcional.

Medidas mínimas esperadas:

```text
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
AllowUsers admin703
```

### LAB 13.3 - Validar SSH endurecido

Neste **laboratório**, você vai iniciar aprender como validar SSH endurecido.

1. Na **instância de operações**, execute:

```bash
sudo grep -E '^(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|AllowUsers)' /etc/ssh/sshd_config
sudo sshd -t
systemctl status sshd --no-pager 2>/dev/null
ss -lntp | grep ':22 '
```

2. Ainda na **instância de aplicações**, teste o acesso SSH usando chave:

```bash
sudo su - admin703
ssh -i ~/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_OPERACOES 'hostname && whoami'
```

3. Faça logout do usuário **admin703**.

```bash
exit
```

Objetivo:

* confirmar que o hardening não quebrou o acesso;
* validar usuário remoto;
* validar chave SSH;
* confirmar serviço e porta.

## NGINX como frontend do projeto

O NGINX será o ponto oficial de entrada HTTP para o projeto final.

Ele será usado como:

* frontend web;
* proxy reverso;
* serviço gerenciado pelo `systemd`;
* ponto de publicação da aplicação `app703`.

A aplicação `app703` continuará como backend interno, ouvindo em `127.0.0.1:8001`.

### LAB 13.4 - Instalar e validar NGINX

Neste **laboratório**, você vai iniciar aprender como instalar e validar NGINX.

1. Na **instância de aplicações**, instale o NGINX se necessário:

```bash
sudo apt update
sudo apt install -y nginx
```

2. Valide o serviço:

```bash
systemctl status nginx --no-pager
systemctl is-active nginx
systemctl is-enabled nginx
sudo nginx -t
ss -lntp | grep ':80 '
```

3. Veja logs iniciais:

```bash
tail -n 20 /var/log/nginx/access.log 2>/dev/null
tail -n 20 /var/log/nginx/error.log 2>/dev/null
journalctl -u nginx -n 20 --no-pager
```

4. Valide o backend antes do proxy:

```bash
systemctl status app703 --no-pager
curl http://127.0.0.1:8001
ss -lntp | grep 8001
journalctl -u app703 -n 20 --no-pager
```

Objetivo:

* garantir que o NGINX está operacional;
* garantir que o backend está funcionando antes da integração;
* evitar culpar o NGINX por um backend quebrado.

## Publicação do `app703` com NGINX

Agora o NGINX será configurado como proxy reverso para o `app703`.

Fluxo esperado:

```text
Cliente -> NGINX :80 -> app703 :8001 em 127.0.0.1
```

### LAB 13.5 - Publicar o `app703` com proxy reverso

Neste **laboratório**, você vai aprender como publicar o `app703` com proxy reverso.

1. Na **instância de aplicações**, crie o arquivo do site:

```bash
sudo tee /etc/nginx/sites-available/app703 > /dev/null <<'EOF'
server {
    listen 80;
    server_name _;

    server_tokens off;

    access_log /var/log/nginx/app703_access.log;
    error_log  /var/log/nginx/app703_error.log;

    location / {
        proxy_pass http://127.0.0.1:8001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF
```

2. Ative o site:

```bash
sudo ln -sf /etc/nginx/sites-available/app703 /etc/nginx/sites-enabled/app703
sudo rm -f /etc/nginx/sites-enabled/default
```

3. Teste a configuração:

```bash
sudo nginx -t
```

4. Recarregue o NGINX:

```bash
sudo systemctl reload nginx
```

5. Valide localmente:

```bash
curl http://127.0.0.1
curl -I http://127.0.0.1
```

Resultado esperado:

```text
Curso 703 - app703
Hostname: sysadmin-app-server
Path: /
Porta: 8001

HTTP/1.1 501 Unsupported method ('HEAD')
Server: nginx
Date: Sat, 02 May 2026 18:44:34 GMT
Content-Type: text/html;charset=utf-8
Content-Length: 357
Connection: keep-alive
```

6. Veja logs:

```bash
tail -n 20 /var/log/nginx/app703_access.log
tail -n 20 /var/log/nginx/app703_error.log
journalctl -u nginx -n 20 --no-pager
journalctl -u app703 -n 20 --no-pager
```

Objetivo:

* transformar a porta `80` no ponto oficial de acesso;
* manter o backend atrás do NGINX;
* validar configuração antes de recarregar;
* correlacionar acesso, frontend e backend.

## Validação remota da publicação

Agora valide a publicação a partir da **instância de operações**.

### LAB 13.6 - Testar o serviço final pela rede interna

Neste **laboratório**, você vai aprender como testar o serviço final pela rede interna.

1. Na **instância de operações**, execute:

```bash
curl http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
curl -I http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
curl --connect-timeout 3 http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
```

2. Na **instância de aplicações**, veja os logs:

```bash
tail -n 20 /var/log/nginx/app703_access.log
tail -n 20 /var/log/nginx/app703_error.log
journalctl -u app703 -n 20 --no-pager
```

3. Valide portas:

```bash
ss -lntp
```

Observe:

* se a porta `80` responde;
* se o log do NGINX registrou a requisição;
* se o backend também registrou evento;
* se a porta `8001` está limitada ao uso local.

#### Checklist operacional final

Antes do capstone, revise o servidor como um todo.

### LAB 13.7 - Executar checklist completo do servidor

Neste **laboratório**, você vai aprender como executar checklist completo do servidor.

1. Na **instância de aplicações**, execute:

```bash
hostname
uptime
systemctl --failed
systemctl status nginx --no-pager
systemctl status app703 --no-pager
systemctl status ssh --no-pager 2>/dev/null
ss -lntp
sudo df -Th
findmnt
lsblk -f
crontab -l 2>/dev/null || true
tail -n 20 /var/log/backup703.log 2>/dev/null || true
tail -n 20 /var/log/nginx/app703_error.log 2>/dev/null || true
```

2. Se quiser uma leitura complementar de exposição das units:

```bash
systemd-analyze security app703 2>/dev/null || true
systemd-analyze security nginx.service 2>/dev/null || true
```

> A saída do `systemd-analyze security` é uma análise heurística. Ela ajuda a levantar pontos de atenção, mas não é uma certificação de segurança.

#### Critérios mínimos de "production-ready"

No escopo do 703, o servidor final deve:

* responder por SSH com acesso seguro;
* possuir usuário administrativo funcional;
* estar atualizado;
* não ter falhas relevantes em `systemctl --failed`;
* ter storage persistente montado;
* ter backup local e remoto validado;
* possuir logs úteis;
* ter `app703` ativo;
* ter NGINX ativo;
* publicar a aplicação na porta `80`;
* responder a partir da instância de operações;
* ter método claro de troubleshooting.

#### Checkpoint com Goose - revisão production-ready

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, copie uma das saídas abaixo:

```bash
systemctl --failed
ss -lntp
systemctl status nginx --no-pager
systemctl status app703 --no-pager
tail -n 20 /var/log/nginx/app703_error.log
tail -n 20 /var/log/backup703.log
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Revise esta saída como parte de um checklist production-ready básico.

Diga:
1. o que parece saudável;
2. o que merece atenção;
3. quais comandos eu deveria usar para confirmar;
4. o que eu não devo alterar sem validar.

Saída:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Monte um checklist final curto para validar um servidor Linux com:

- SSH por chave;
- NGINX;
- app703;
- logs;
- backup;
- storage persistente;
- portas abertas.
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta como relacionar NGINX, app703, porta 80, porta 8001, logs e systemd no projeto final.
```

Exemplo de resposta para a **opção 2**:

```text
Aqui está um checklist objetivo para validação final do servidor:

### Checklist de Validação do Servidor

**1. Acesso e Segurança (SSH & Portas)**
- [ ] **SSH por chave**: Confirmar que o acesso via chave pública funciona e que a autenticação por senha foi desativada (`PasswordAuthentication no`).
- [ ] **Portas Abertas**: Verificar se apenas as portas essenciais estão abertas (ex: 22, 80, 443) via firewall (`ufw` ou `iptables`).

**2. Serviços e Aplicações (NGINX)**
- [ ] **NGINX**: Validar se o serviço está ativo (`systemctl status nginx`) e se a página/aplicação carrega corretamente no navegador.

**3. Armazenamento e Dados (Storage & Backup)**
- [ ] **Storage Persistente**: Confirmar que volumes externos/montagens estão configurados no `/etc/fstab` e permanecem montados após o reboot.
- [ ] **Backup**: Validar se a rotina de backup está agendada, sendo enviada para local remoto e se os logs de execução indicam sucesso.

**4. Monitoramento (Logs)**
- [ ] **Logs**: Verificar se
```

4. Para sair do Goose:

```bash
exit
```

## CAPSTONE FINAL

O capstone é a entrega prática final do curso.

O Sysadmin deve demonstrar que consegue:

1. validar o ambiente;
2. publicar o serviço;
3. identificar uma falha;
4. coletar evidências;
5. corrigir com o menor impacto possível;
6. validar a volta da operação.

### CAPSTONE 13.1 - Entrega final do servidor

O servidor final deve apresentar:

* `app703` ativo;
* NGINX ativo;
* acesso local por `curl http://127.0.0.1`;
* acesso remoto a partir da **instância de operações**;
* logs do NGINX e do backend com requisições;
* backup executado;
* storage persistente montado;
* acesso SSH funcional.

#### Evidências mínimas

1. Na **instância de aplicações**:

```bash
systemctl status app703 --no-pager
systemctl status nginx --no-pager
curl http://127.0.0.1
findmnt /srv/703/backup
tail -n 10 /var/log/backup703.log
tail -n 10 /var/log/nginx/app703_access.log
```

2. Na **instância de operações**:

```bash
curl http://IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES
ssh -i ~/.ssh/703-admin admin703@IP_PRIVADO_DA_INSTANCIA_DE_APLICACOES 'hostname && whoami'
ls -lh /srv/703/backup-remote
```

### CAPSTONE 13.2 - Falha simulada 1: backend parado

#### Simulação

1. Na **instância de aplicações**:

```bash
sudo systemctl stop app703
```

#### Sintoma esperado

* NGINX continua ativo;
* aplicação não responde corretamente;
* erro aparece no log do NGINX;
* porta `8001` deixa de responder.

#### Investigação esperada

```bash
curl http://127.0.0.1
systemctl status app703 --no-pager
journalctl -u app703 -n 20 --no-pager
tail -n 20 /var/log/nginx/app703_error.log
ss -lntp | grep 8001
```

#### Correção

```bash
sudo systemctl start app703
curl http://127.0.0.1
```

#### Competência avaliada

* diferenciar falha de frontend e falha de backend;
* usar logs e `systemd` para chegar à causa.

#### CAPSTONE 13.3 - Falha simulada 2: configuração inválida do NGINX

#### Simulação

1. Na **instância de aplicações**, edite o site:

```bash
sudo nano /etc/nginx/sites-available/app703
```

2. Remova propositalmente um `;` de alguma diretiva, por exemplo:

```nginx
proxy_set_header Host $host
```

##### Validação

```bash
sudo nginx -t
```

#### Sintoma esperado

* o teste de configuração falha;
* o reload não deve ser aplicado;
* a configuração atual continua preservada se você não recarregar no escuro.

##### Correção

1. Corrija o arquivo e execute:

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## Competência avaliada

* testar antes de recarregar;
* corrigir erro de sintaxe;
* evitar aplicar alteração inválida.

### CAPSTONE 13.4 - Falha simulada 3: `fstab` inconsistente

#### Simulação controlada

Em vez de arriscar quebrar o boot, use uma alteração temporária e valide antes de qualquer reinicialização.

1. Faça backup:

```bash
sudo cp /etc/fstab /etc/fstab.capstone.bkp
```

2. Edite:

```bash
sudo nano /etc/fstab
```

Introduza um erro controlado na linha de `/srv/703/backup`, como UUID incorreto ou mountpoint incorreto.

3. Depois execute:

```bash
sudo systemctl daemon-reload
sudo findmnt --verify --verbose
findmnt /srv/703/backup
```

##### Correção

1. Restaure o arquivo:

```bash
sudo cp /etc/fstab.capstone.bkp /etc/fstab
sudo systemctl daemon-reload
sudo findmnt --verify --verbose
findmnt /srv/703/backup
```

#### Competência avaliada

* tratar `/etc/fstab` com cuidado;
* validar antes de reiniciar;
* relacionar storage e disponibilidade operacional.

### CAPSTONE 13.5 - Falha simulada 4: job de backup quebrado

#### Simulação

1. Na **instância de aplicações**, remova temporariamente a permissão de execução:

```bash
sudo chmod 644 /opt/backup703.sh
```

#### Investigação esperada

```bash
crontab -l
ls -l /opt/backup703.sh
tail -n 50 /var/log/backup703.log
grep -i CRON /var/log/syslog | tail -n 20
```

#### Correção

```bash
sudo chmod 755 /opt/backup703.sh
sudo /opt/backup703.sh
tail -n 20 /var/log/backup703.log
```

1. Na **instância de operações**, valide o destino remoto:

```bash
ls -lh /srv/703/backup-remote
```

#### Competência avaliada

* validar agendamento por evidência;
* corrigir permissão;
* testar manualmente antes de concluir.

#### Checkpoint com Goose - capstone e causa raiz

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Escolha um cenário do capstone:

* backend parado;
* erro de sintaxe no NGINX;
* problema de `fstab`;
* job de backup quebrado.

2. Colete evidências na **instância de aplicações**, como:

```bash
systemctl status app703 --no-pager
journalctl -u app703 -n 20 --no-pager
sudo nginx -t
tail -n 20 /var/log/nginx/app703_error.log
sudo findmnt --verify --verbose
tail -n 50 /var/log/backup703.log
```

3. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

4. Use o prompt:

```text
Não execute comandos.

Analise este cenário do capstone.

Diga:
1. qual é o sintoma principal;
2. qual é a causa mais provável;
3. quais evidências sustentam essa hipótese;
4. qual foi ou deveria ser a correção mínima;
5. escreva uma causa raiz em uma frase;
6. escreva uma ação corretiva em uma frase.

Evidências:

COLE_AQUI_UM_DAS_SAÍDAS
```

Exemplo de resposta com base no resultado do comando `sudo nginx -t`:

```text
Com base nas evidências fornecidas (que mostram apenas que a sintaxe do Nginx está correta), este é um cenário clássico de "configuração validada, mas não aplicada". Como você pediu a análise de um cenário de *capstone* (onde geralmente o aluno resolve a sintaxe mas o serviço continua fora do ar), a análise é a seguinte:

1. **Qual é o sintoma principal:** O serviço Nginx continua indisponível ou não reflete as alterações feitas, apesar de não haver erros de sintaxe.
2. **Qual é a causa mais provável:** O serviço não foi reiniciado ou recarregado (`restart` ou `reload`) após a alteração do arquivo de configuração.
3. **Quais evidências sustentam essa hipótese:** O resultado do `nginx -t` confirma que a configuração é válida ("syntax is ok" e "test is successful"), o que descarta erros de digitação ou caminhos incorretos, indicando que o problema não está no arquivo, mas no estado do processo em execução.
4. **Qual foi ou deveria ser a correção mínima:** Executar o comando `systemctl restart nginx` (ou `systemctl reload nginx`).
5. **Causa raiz em uma frase:** As alterações de configuração foram validadas, mas não foram aplicadas ao processo do servidor em execução.
6. **Ação corretiva em uma frase:** Reiniciar o serviço Nginx imediatamente após a validação bem-sucedida da sintaxe para aplicar as novas configurações.
```

5. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o que você observou no ambiente. A IA ajuda a organizar o raciocínio, mas a validação final é sempre feita no terminal.

## Método de troubleshooting consolidado

Ao final do curso, use esta sequência:

1. confirme o sintoma;
2. isole a camada afetada:

   * acesso;
   * rede;
   * porta;
   * serviço;
   * aplicação;
   * storage;
   * backup;
   * agendamento;
3. consulte estado do serviço;
4. consulte logs;
5. valide processo e porta;
6. aplique a menor correção possível;
7. reteste;
8. registre causa provável e ação corretiva.

Troubleshooting não é adivinhação. É sequência, evidência e verificação.

#### Boas práticas

* Não recarregue NGINX sem `nginx -t`;
* Não reinicie servidor para resolver problema que pode ser validado por serviço;
* Não altere `fstab` sem backup e `findmnt --verify`;
* Não conclua que backup funciona sem restauração ou checksum;
* Não exponha backend diretamente se o NGINX é o frontend oficial;
* Não feche sessão SSH antes de validar acesso alternativo;
* Não confie em uma única evidência;
* Use logs para confirmar comportamento;
* Use o Goose para revisar hipóteses e relato técnico, não para substituir comandos.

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

* Nesta aula, você fechou o projeto final do curso com um servidor Linux publicável em cloud;
* Revisou atualizações, serviços, portas, SSH, logs, storage e backup;
* Instalou e validou o NGINX como frontend do ambiente;
* Publicou o `app703` atrás do NGINX usando proxy reverso;
* Validou o serviço localmente e a partir da **instância de operações**;
* Aplicou um checklist básico de hardening e prontidão operacional;
* Executou capstone com falhas simuladas envolvendo backend, NGINX, `fstab` e backup;
* Investigou problemas usando evidências de `systemctl`, `journalctl`, `nginx -t`, logs, portas e arquivos de configuração;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar hipóteses, organizar causa raiz e registrar ação corretiva;
* Concluiu o curso com um ambiente operacional coerente: acesso seguro, aplicação publicada, logs úteis, backup validado e troubleshooting estruturado.
