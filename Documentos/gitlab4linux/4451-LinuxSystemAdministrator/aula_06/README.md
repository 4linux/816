
# Usuários, permissões e acesso seguro

**Competências da aula**

* Criar, consultar e administrar usuários e grupos no Linux;
* Entender o papel de UID, GID, grupos primários e grupos secundários;
* Consultar bases locais de identidade com `getent`, `/etc/passwd`, `/etc/shadow` e `/etc/group`;
* Gerenciar senha, bloqueio, desbloqueio e expiração de contas com `passwd` e `chage`;
* Inspecionar sessões ativas e histórico básico de login;
* Trabalhar com permissões tradicionais usando `chmod`, `chown`, `chgrp` e `umask`;
* Aplicar permissões especiais como **SGID** e **Sticky Bit** em diretórios compartilhados;
* Utilizar ACLs e atributos de arquivo com `setfacl`, `getfacl`, `chattr` e `lsattr`;
* Delegar privilégios administrativos com `sudo` e validar regras com `visudo`;
* Configurar acesso SSH por chave entre a **instância de operações** e a **instância de aplicações**;
* Aplicar hardening básico de SSH sem perder o acesso ao servidor;
* Usar o **Goose** de forma objetiva e controlada para revisar permissões, sudo, SSH e hipóteses de troubleshooting.

## Projeto da aula

Nesta aula, você vai estruturar a camada de identidade e acesso do ambiente do curso.

Até aqui, o laboratório já possui duas instâncias:

* **instância de aplicações (`sysadmin-app-server`)**: servidor principal, onde serão aplicadas as configurações de usuários, grupos, permissões, sudo e SSH;
* **instância de operações (`sysadmin-ops-server`)**: servidor de apoio administrativo, usado para acesso remoto, troubleshooting e checkpoints com o **Goose**.

O objetivo é deixar de operar com uma conta improvisada e passar a trabalhar com uma estrutura mais próxima de um ambiente real: usuários definidos, grupos de trabalho, diretórios compartilhados, permissões controladas, sudo validado e acesso SSH por chave.

## Usuários, grupos e permissões no Linux

O Linux é um sistema multiusuário. Isso significa que ele precisa controlar:

* quem é o usuário;
* a quais grupos ele pertence;
* quais arquivos ele pode acessar;
* quais ações exigem privilégio administrativo.

Cada usuário possui um **UID**. Cada grupo possui um **GID**.

Em geral:

* `root` usa UID `0`;
* contas de sistema usam faixas reservadas;
* usuários comuns costumam começar em faixas mais altas, normalmente a partir de `1000`, dependendo da distribuição e da política do sistema.

As permissões tradicionais são:

| Permissão | Significado | Valor |
| --------- | ----------- | ----- |
| `r`       | leitura     | `4`   |
| `w`       | escrita     | `2`   |
| `x`       | execução    | `1`   |

Essas permissões são aplicadas para:

* dono;
* grupo;
* outros.

### LAB 6.1 - Acessar as instâncias e identificar a sessão atual

Neste **laboratório**, você vai iniciar as duas instâncias e confirmar a identidade atual na **instância de aplicações**.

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
whoami
id
id -u
id -g
groups
hostname
```

Observe:

* qual usuário está logado;
* qual é o UID;
* qual é o GID principal;
* quais grupos fazem parte da sessão;
* se você está na instância correta.

## Bases locais de usuários e grupos

Os principais arquivos locais relacionados a usuários e grupos são:

| Arquivo        | Função principal                               |
| -------------- | ---------------------------------------------- |
| `/etc/passwd`  | Informações gerais das contas                  |
| `/etc/shadow`  | Senhas criptografadas e políticas de expiração |
| `/etc/group`   | Grupos locais                                  |
| `/etc/gshadow` | Informações sensíveis dos grupos               |

Sempre que possível, use `getent` para consultar essas bases. Ele respeita melhor a configuração do sistema e também funciona em ambientes que usam fontes externas de identidade.

Exemplos:

```bash
getent passwd
getent group
sudo getent shadow
sudo getent gshadow
```

### LAB 6.2 - Inspecionar bases locais de contas e grupos

Neste **laboratório**, você vai inspecionar bases locais de contas e grupos.

1. Na **instância de aplicações**, execute:

```bash
getent passwd | tail
sudo getent shadow | tail
getent group | tail
sudo getent gshadow | tail
```

2. Depois consulte entradas específicas:

```bash
getent passwd root
sudo getent shadow root
getent group sudo
```

3. Para ver a documentação do formato de `/etc/passwd`, use:

```bash
man 5 passwd
```

> Tecle `q` para liberar o terminal!

Observe:

* quais campos aparecem em `/etc/passwd`;
* por que `/etc/shadow` exige privilégio elevado;
* como os grupos aparecem em `/etc/group`;
* por que consultar é mais seguro do que editar diretamente.

## Criação de usuários e grupos

Existem dois comandos comuns para criação de usuários:

```bash
sudo adduser usuario
```

e:

```bash
sudo useradd -m -s /bin/bash usuario
```

O `adduser` costuma ser mais amigável e interativo. O `useradd` é mais direto e aparece bastante em rotinas administrativas e automações.

Nesta aula, vamos usar `useradd`.

### LAB 6.3 - Criar usuários do laboratório

Neste **laboratório**, vamos criar usuários do laboratório.

1. Na **instância de aplicações**, crie os usuários:

* `admin703`
* `oper703`

```bash
sudo useradd -m -s /bin/bash -c "Administrador do curso 703" admin703
sudo useradd -m -s /bin/bash -c "Operacao do curso 703" oper703
```

2. Defina senha para os usuários:

```bash
sudo passwd admin703
sudo passwd oper703
```

> Exemplo: `sysadmin703`

3. Valide:

```bash
getent passwd admin703
getent passwd oper703
ls -ld /home/admin703 /home/oper703
```

## Grupos primários e secundários

Cada usuário possui:

* um **grupo primário**;
* zero ou mais **grupos secundários**.

O grupo primário influencia a criação de arquivos. Os grupos secundários ajudam a liberar acesso compartilhado.

Para o laboratório, vamos criar o grupo:

```text
projeto703
```

### LAB 6.4 - Criar grupo compartilhado e associar usuários

Neste **laboratório**, vamos criar grupo compartilhado e associar usuários.

1. Na **instância de aplicações**, execute:

```bash
sudo groupadd projeto703
sudo usermod -aG projeto703 admin703
sudo usermod -aG projeto703 oper703
```

2. Valide:

```bash
id admin703
id oper703
getent group projeto703
```

3. Teste também o uso de `gpasswd`:

```bash
sudo gpasswd -a admin703 projeto703
getent group projeto703
```

Observe:

* qual é o grupo primário de cada usuário;
* quais grupos secundários foram adicionados;
* como o grupo `projeto703` será útil para diretórios compartilhados.

## Senhas, bloqueio e expiração de contas

O comando `passwd` permite trocar senha, bloquear, desbloquear e consultar o estado de uma conta.

Exemplos:

```bash
sudo passwd oper703
sudo passwd -l oper703
sudo passwd -u oper703
sudo passwd -S oper703
```

O comando `chage` gerencia política de expiração de senha.

Exemplos:

```bash
sudo chage -M 90 oper703
sudo chage -W 7 oper703
sudo chage -I 3 oper703
sudo chage -d 0 oper703
sudo chage -l oper703
```

### LAB 6.5 - Trabalhar com `passwd` e `chage`

Neste **laboratório**, vamos aprender como trabalhar com `passwd` e `chage`.

1. Na **instância de aplicações**, consulte o estado atual da conta `oper703`:

```bash
sudo passwd -S oper703
sudo chage -l oper703
```

2. Aplique uma política simples:

```bash
sudo chage -M 90 oper703
sudo chage -W 7 oper703
sudo chage -I 3 oper703
sudo chage -l oper703
```

3. Forçar troca de senha no próximo login:

```bash
sudo chage -d 0 oper703
sudo chage -l oper703
```

Observe:

* validade máxima da senha;
* período de aviso;
* período de inatividade;
* efeito da troca obrigatória no próximo login.

## Sessões ativas e histórico de login

Além de criar usuários, o administrador precisa saber quem está conectado e quando houve login.

Comandos úteis:

```bash
users
who
w
loginctl list-sessions
loginctl list-users
last | head
lastlog | head
```

### LAB 6.6 - Verificar sessões e histórico básico

Neste **laboratório**, vamos aprender como verificar sessões e histórico básico.

1. Na **instância de aplicações**, execute:

```bash
users
who
w
loginctl list-sessions
loginctl list-users
groups admin703
groups oper703
last | head -n 10
lastlog | head -n 20
```

Objetivo:

* observar sessões ativas;
* verificar grupos dos usuários;
* consultar histórico básico de login;
* reforçar o raciocínio de administração de contas.

## Alteração de contas com `usermod`, `chsh` e `newgrp`

O `usermod` altera atributos de uma conta existente.

Exemplos:

```bash
sudo usermod -c "Administrador do Linux System Administrator 703" admin703
sudo usermod -s /bin/bash oper703
sudo usermod -L oper703
sudo usermod -U oper703
```

O `chsh` altera o shell de login:

```bash
sudo chsh -s /bin/bash oper703
```

O `newgrp` abre um novo shell com outro grupo efetivo. Isso é útil quando você acabou de adicionar um usuário a um grupo e quer testar o comportamento sem encerrar toda a sessão.

### LAB 6.7 - Testar `newgrp` na prática

Neste **laboratório**, vamos aprender como testar o comando `newgrp` na prática.

1. Na **instância de aplicações**, entre como `admin703`:

```bash
sudo su - admin703
```

2. Execute:

```bash
id
newgrp projeto703
id
touch ~/arquivo-newgrp.txt
ls -l ~/arquivo-newgrp.txt
exit
id
exit
```

Observe:

* como o grupo efetivo muda dentro do shell aberto por `newgrp`;
* como o grupo influencia arquivos criados;
* por que isso ajuda em diretórios compartilhados.

## Permissões tradicionais

Cada arquivo ou diretório possui permissões para:

* usuário dono;
* grupo dono;
* outros.

Exemplo:

```text
-rw-r--r--
```

Significa:

* dono: leitura e escrita;
* grupo: leitura;
* outros: leitura.

Em diretórios, o significado muda um pouco:

| Permissão | Em diretórios significa                |
| --------- | -------------------------------------- |
| `r`       | listar conteúdo                        |
| `w`       | criar, remover ou renomear dentro dele |
| `x`       | entrar no diretório                    |

## `chmod`, `chown` e `chgrp`

Alterar permissões:

```bash
chmod 640 arquivo.txt
chmod u=rw,g=r,o= arquivo.txt
```

Alterar dono e grupo:

```bash
sudo chown admin703:projeto703 arquivo.txt
```

Alterar apenas o grupo:

```bash
sudo chgrp projeto703 arquivo.txt
```

Para investigar permissões ao longo de um caminho, use:

```bash
namei -l /caminho/do/arquivo
```

### LAB 6.8 - Trabalhar com permissões tradicionais

Neste **laboratório**, vamos aprender como trabalhar com permissões tradicionais.

1. Na **instância de aplicações**, execute:

```bash
mkdir -p ~/lab-permissoes
cd ~/lab-permissoes
touch relatorio.txt
ls -l relatorio.txt
```

2. Aplique permissões:

```bash
chmod 640 relatorio.txt
ls -l relatorio.txt
chmod u=rw,g=r,o= relatorio.txt
ls -l relatorio.txt
```

3. Altere dono e grupo:

```bash
sudo chown admin703:projeto703 relatorio.txt
ls -l relatorio.txt
sudo chgrp projeto703 relatorio.txt
ls -l relatorio.txt
```

4. Inspecione o caminho:

```bash
namei -l ~/lab-permissoes/relatorio.txt
```

Objetivo:

* comparar modo octal e simbólico;
* visualizar dono e grupo mudando;
* reforçar leitura do `ls -l`;
* conhecer `namei -l` como ferramenta de diagnóstico.

## Estrutura do projeto

Agora vamos preparar a estrutura principal na **instância de aplicações**.

Diretórios:

* `/srv/703/app`
* `/srv/703/shared`
* `/srv/703/backup`

### LAB 6.9 - Criar estrutura principal do projeto

Neste **laboratório**, vamos aprender como criar estrutura principal do projeto.

1. Na **instância de aplicações**, execute:

```bash
sudo mkdir -p /srv/703/{app,shared,backup}
sudo chown -R admin703:projeto703 /srv/703
sudo chmod -R 770 /srv/703
sudo ls -ld /srv/703 /srv/703/app /srv/703/shared /srv/703/backup
```

Observe:

* o dono da estrutura;
* o grupo associado;
* quem pode ler, escrever e acessar os diretórios.

## `umask`

A `umask` influencia as permissões padrão na criação de arquivos e diretórios.

Exemplo comum:

```bash
umask
```

Resultado comum:

```text
0022
```

Na prática:

* arquivos costumam nascer como `644`;
* diretórios costumam nascer como `755`.

Com uma `umask` mais restritiva, como `027`, arquivos e diretórios novos ficam menos expostos para outros usuários.

### LAB 6.10 - Validar `umask`

Neste **laboratório**, vamos aprender como validar o comando `umask`.

1. Na **instância de aplicações**, execute:

```bash
umask
mkdir -p ~/lab-umask
cd ~/lab-umask
touch arquivo-1.txt
mkdir dir-1
ls -l
ls -ld dir-1
```

2. Agora aplique uma máscara mais restritiva:

```bash
umask 027
touch arquivo-2.txt
mkdir dir-2
ls -l
ls -ld dir-2
```

Observe:

* como mudou a permissão do arquivo;
* como mudou a permissão do diretório;
* por que isso é importante em ambiente administrativo.

## Permissões especiais

As permissões especiais mais comuns são:

| Permissão especial | Uso principal                                                               |
| ------------------ | --------------------------------------------------------------------------- |
| SUID               | executável roda com o UID do dono                                           |
| SGID               | em diretórios, novos arquivos herdam o grupo do diretório                   |
| Sticky Bit         | em diretórios compartilhados, impede remoção de arquivos de outros usuários |

No `ls -l`, você pode ver letras como:

* `s`;
* `S`;
* `t`;
* `T`.

Exemplos:

```text
-rwsr-xr-x
drwxrws---
drwxrwxrwt
```

### LAB 6.11 - Inspecionar permissões especiais

Neste **laboratório**, vamos aprender como inspecionar permissões especiais.

1. Na **instância de aplicações**, execute:

```bash
ls -l /usr/bin/passwd
ls -ld /tmp
ls -ld /srv/703
```

Observe:

* o SUID em `/usr/bin/passwd`;
* o Sticky Bit em `/tmp`;
* as permissões atuais de `/srv/703`.

### LAB 6.12 - Aplicar SGID em diretório compartilhado

Neste **laboratório**, vamos aprender como aplicar SGID em diretório compartilhado.

1. Na **instância de aplicações**, aplique SGID no diretório compartilhado:

```bash
sudo chmod 2770 /srv/703/shared
sudo ls -ld /srv/703/shared
```

O `2` à esquerda representa o **SGID**.

2. Agora teste com `admin703`:

```bash
sudo su - admin703
touch /srv/703/shared/arquivo-admin.txt
ls -l /srv/703/shared/arquivo-admin.txt
exit
```

3. Defina senha para o usuário `oper703`:

```bash
sudo passwd oper703
```

> Exemplo: `sysadmin703`

4. Teste com `oper703`:

```bash
sudo su - oper703
touch /srv/703/shared/arquivo-oper.txt
ls -l /srv/703/shared/arquivo-oper.txt
exit
```

Observe:

* qual grupo aparece nos arquivos criados;
* por que o SGID ajuda em diretórios compartilhados;
* como isso evita inconsistência de grupo em áreas colaborativas.

## Sticky Bit em diretório temporário compartilhado

Crie um diretório temporário de demonstração:

```bash
sudo mkdir -p /srv/703/tmp-share
sudo chown root:projeto703 /srv/703/tmp-share
sudo chmod 1770 /srv/703/tmp-share
ls -ld /srv/703/tmp-share
```

O `1` à esquerda representa o **Sticky Bit**.

> O objetivo é entender a leitura da permissão e o uso em diretórios compartilhados. O exemplo clássico no sistema é o `/tmp`.

## ACLs

ACLs permitem permissões mais granulares quando o modelo clássico de dono, grupo e outros não é suficiente.

Ferramentas principais:

* `getfacl`;
* `setfacl`.

### LAB 6.13 - Aplicar ACL no diretório compartilhado

Neste **laboratório**, vamos aprender como aplicar ACL no diretório compartilhado.

1. Na **instância de aplicações**, instale as ferramentas, se necessário:

```bash
sudo apt update
sudo apt install -y acl
```

2. Aplique ACL para o usuário `oper703`:

```bash
sudo setfacl -m u:oper703:rwx /srv/703/shared
sudo setfacl -d -m u:oper703:rwx /srv/703/shared
getfacl /srv/703/shared
```

Observe:

* a ACL aplicada ao usuário;
* a ACL padrão para novos itens;
* quando isso é melhor do que abrir permissões para "outros".

## Atributos de arquivo com `chattr` e `lsattr`

Além das permissões tradicionais, alguns sistemas de arquivos permitem atributos especiais.

Dois exemplos úteis:

| Atributo | Função                              |
| -------- | ----------------------------------- |
| `+i`     | imutável                            |
| `+a`     | permite apenas acrescentar conteúdo |

### LAB 6.14 - Proteger arquivo com `chattr`

Neste **laboratório**, vamos aprender como proteger arquivo com `chattr`.

1. Na **instância de aplicações**, execute:

```bash
sudo touch /srv/703/shared/protegido.txt
sudo lsattr /srv/703/shared/protegido.txt
```

2. Aplique o atributo imutável:

```bash
sudo chattr +i /srv/703/shared/protegido.txt
sudo lsattr /srv/703/shared/protegido.txt
echo "teste" | sudo tee /srv/703/shared/protegido.txt
```

> A escrita deve falhar.

3. Remova a imutabilidade:

```bash
sudo chattr -i /srv/703/shared/protegido.txt
echo "teste" | sudo tee /srv/703/shared/protegido.txt
sudo lsattr /srv/703/shared/protegido.txt
```

4. Teste append only:

```bash
sudo chattr +a /srv/703/shared/protegido.txt
echo "nova linha" | sudo tee -a /srv/703/shared/protegido.txt
sudo lsattr /srv/703/shared/protegido.txt
```

5. Remova o atributo ao final:

```bash
sudo chattr -a /srv/703/shared/protegido.txt
sudo lsattr /srv/703/shared/protegido.txt
```

#### Checkpoint com Goose - permissões e acesso local

Agora use o Goose para revisar os principais conceitos de permissões.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na instância de operações, inicie uma sessão:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta a diferença entre permissões tradicionais, SGID, Sticky Bit e ACLs no Linux.

Use como contexto um diretório compartilhado em /srv/703/shared.
```

**Opção 2**

```text
Não execute comandos.

Explique de forma curta o que fazem chmod, chown, chgrp, umask, getfacl e setfacl.

Dê exemplos simples, sem executar comandos.
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta como investigar um erro "Permission denied" em arquivo ou diretório Linux.

Inclua ls -l, id, groups, namei -l, getfacl e lsattr.
```

Exemplo de resposta para a **opção 3**:

```text
Para investigar um erro de "Permission denied" no Linux, siga este fluxo:

1.  **Permissões Básicas**: Use `ls -l` para verificar o proprietário, o grupo e as permissões de leitura, escrita e execução (`rwx`) do arquivo ou diretório.
2.  **Identidade do Usuário**: Execute `id` para ver seu UID e GID principal, e `groups` para listar todos os grupos aos quais seu usuário pertence.
3.  **Cadeia de Caminho**: Use `namei -l /caminho/completo/do/arquivo` para verificar as permissões de cada diretório no caminho; se você não tiver permissão de execução (`x`) em qualquer pasta superior, não acessará o destino.
4.  **ACLs (Listas de Controle de Acesso)**: Use `getfacl` para checar permissões extendidas que não aparecem no `ls -l` (indicadas por um sinal de `+` nas permissões).
5.  **Atributos do Sistema**: Use `lsattr` para verificar se o arquivo possui atributos especiais, como o `i` (imutável), que impede qualquer modificação mesmo para o root.
```

3. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o que você observou no terminal. A IA ajuda a revisar, mas a evidência principal continua sendo a saída dos comandos.

## Delegação de privilégios com `sudo`

O `sudo` permite executar comandos administrativos sem fazer login direto como `root`.

A forma mais comum de validar permissões sudo é:

```bash
sudo -l
```

A forma recomendada de editar regras é com `visudo`, pois ele valida a sintaxe antes de salvar.

### LAB 6.15 - Delegar e validar `sudo`

Neste **laboratório**, vamos aprender como delegar e validar `sudo`.

1. Na **instância de aplicações**, adicione `admin703` ao grupo `sudo`:

```bash
sudo usermod -aG sudo admin703
id admin703
```

2. Crie uma regra explícita com `visudo`:

```bash
sudo visudo -f /etc/sudoers.d/admin703
```

3. Adicione o conteúdo:

```text
admin703 ALL=(ALL:ALL) ALL
```

- Salve com `Ctrl + o` + **ENTER**.
- Saia com `Ctrl + x`.

4. Valide a sintaxe:

```bash
sudo visudo -c
sudo visudo -c -f /etc/sudoers.d/admin703
```

5. Teste em uma nova sessão como `admin703`:

```bash
sudo su - admin703
sudo -l
sudo -v
sudo id
sudo -k
exit
```

Observe:

* quais comandos são permitidos;
* como `sudo -l` ajuda na inspeção;
* como `sudo -v` valida credencial;
* como `sudo -k` invalida o timestamp da sessão sudo.

## SSH seguro entre as instâncias

Agora vamos consolidar o desenho do laboratório:

* a **instância de operações** será o ponto de apoio administrativo;
* a **instância de aplicações** será o alvo;
* o acesso será feito por chave SSH;
* o login remoto como root será evitado;
* o acesso será restringido ao usuário `admin703`.

### LAB 6.16 - Gerar chave SSH

Neste **laboratório**, vamos gerar chave SSH na instância de operações.

1. Na instância de **aplicações**, alterne para a conta do usuário `admin703`.

```bash
sudo su - admin703
```

2. Em seguida, gere uma chave dedicada:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/703-admin -C "acesso-admin703"
```

3. Tecle ENTER e confirme:

```bash
Enter passphrase (empty for no passphrase):
Enter same passphrase again:
```

4. Altere as permissões:

```bash
chmod 600 ~/.ssh/703-admin
chmod 644 ~/.ssh/703-admin.pub
ls -l ~/.ssh/703-admin*
```

5. Exiba a chave pública:

```bash
cat ~/.ssh/703-admin.pub
```

Resultado esperado:
```text
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAyhKAAsNHPJiv9WDsVrqvUFn5EKtIsYLPnuSQ8jxamc acesso-admin703
```

> Copie o conteúdo da chave pública!

### LAB 6.17 - Instalar chave pública

Neste **laboratório**, vamos instalar chave pública na instância de operações.

1. Na **instância de operações**, adicione o usuário `admin703` e grupo `projeto703`:

```bash
sudo groupadd projeto703
sudo useradd -m -s /bin/bash admin703
sudo usermod -aG projeto703 admin703
```

2. Em seguida, prepare o diretório `.ssh` do usuário `admin703`:

```bash
sudo install -d -m 700 -o admin703 -g admin703 /home/admin703/.ssh
sudo nano /home/admin703/.ssh/authorized_keys
```

3. Cole a chave pública copiada da **instância de aplicações**.

> Salve com CTRL + o e ENTER, e saia com CTRL + x.

4. Ajuste dono e permissões:

```bash
sudo chown admin703:admin703 /home/admin703/.ssh/authorized_keys
sudo chmod 600 /home/admin703/.ssh/authorized_keys
sudo ls -ld /home/admin703/.ssh
sudo ls -l /home/admin703/.ssh/authorized_keys
```

5. Descubra o IP público da instância de **operações**:

```bash
curl ifconfig.me
```

Exemplo esperado:
```text
104.198.189.155
```

> Anote o IP!

6. Na **instância de apliações**, teste o acesso:

```bash
ssh -i ~/.ssh/703-admin admin703@IP_PUBLICO_DA_INSTANCIA_DE_OPERACOES
```

7. Depois valide:

```bash
whoami
hostname
id
exit
```

Resultado esperado:
```text
admin703
sysadmin-ops-server
uid=1002(admin703) gid=1008(admin703) groups=1008(admin703),1007(projeto703) context=unconfined_u:unconfined_r:unconfined_t:s0-s0:c0.c1023
```

8. Para troubleshooting inicial de SSH, use:

```bash
ssh -v -i ~/.ssh/703-admin admin703@IP_PUBLICO_DA_INSTANCIA_DE_APLICACOES ls
```

## Hardening básico de SSH

Com o acesso por chave funcionando, você pode endurecer o SSH na **instância de aplicações**.

> Importante: mantenha a sessão atual da instância de aplicações aberta até validar uma nova conexão com sucesso. Não feche a sessão antes de testar.

### LAB 6.18 - Aplicar hardening básico no SSH

Neste **laboratório**, vamos aprender como aplicar hardening básico no SSH.

1. Na **instância de operações**, faça backup do arquivo:

```bash
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bkp-aula06
```

2. Edite:

```bash
sudo nano /etc/ssh/sshd_config
```

3. Ajuste ou adicione:

```text
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
AllowUsers admin703
```

4. Valide a sintaxe:

```bash
sudo sshd -t
```

5. Inspecione a configuração efetiva:

```bash
sudo sshd -T | egrep 'permitrootlogin|passwordauthentication|pubkeyauthentication|allowusers'
```

Resultado esperado:

```text
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
allowusers admin703
```

6. Recarregue ou reinicie o serviço:

```bash
sudo systemctl reload sshd || sudo systemctl restart sshd
```

7. Agora, da **instância de aplicações**, teste novamente:

```bash
ssh -i ~/.ssh/703-admin admin703@IP_PUBLICO_DA_INSTANCIA_DE_OPERACOES
```

8. Depois valide:

```bash
whoami
hostname
sudo -l
sudo sshd -T | egrep 'permitrootlogin|passwordauthentication|pubkeyauthentication|allowusers'
exit
```

Observe:

* se o login por chave funcionou;
* se `PasswordAuthentication` está como `no`;
* se `PermitRootLogin` está como `no`;
* se `AllowUsers` está restringindo acesso a `admin703`.

9. Na **instância de operações**, restaure o backup do arquivo original:

```bash
sudo cp /etc/ssh/sshd_config.bkp-aula06 /etc/ssh/sshd_config
```

10. E recarregue ou reinicie o serviço:

```bash
sudo systemctl reload sshd || sudo systemctl restart sshd
```

#### Checkpoint com Goose - SSH e sudo

Agora use o Goose para revisar o raciocínio de acesso remoto.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Inicie uma sessão:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta o fluxo de acesso SSH por chave entre a instância de operações e a instância de aplicações.

Inclua:
- chave privada;
- chave pública;
- authorized_keys;
- permissões de ~/.ssh;
- usuário remoto.
```

**Opção 2**

```text
Não execute comandos.

Explique de forma curta o que significam estas diretivas do sshd_config:

PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
AllowUsers admin703
```

**Opção 3**

```text
Não execute comandos.

Explique como investigar um erro "Permission denied (publickey)" em SSH.

Inclua usuário remoto, chave privada, authorized_keys, permissões de arquivos, AllowUsers e uso de ssh -v.
```

Exemplo de resposta para a **opção 3**:

```text
Para investigar o erro **"Permission denied (publickey)"** no SSH, que indica que o servidor rejeitou todas as tentativas de autenticação por chave, siga estes passos:

### 1. Diagnóstico com `ssh -v`
O primeiro passo é executar o comando com o modo verboso: `ssh -v usuário@host`.
*   Isso permite ver quais chaves o cliente está oferecendo e qual a resposta do servidor.
*   Procure por mensagens como *"Offering public key"* e *"Server refused our public key"*.

### 2. Verificação do Cliente (Local)
*   **Usuário Remoto**: Confirme se você está tentando acessar com o usuário correto (`ssh usuario@ip`). Se omitir o usuário, o SSH usará o nome do usuário da sua máquina local.
*   **Chave Privada**: Verifique se a chave privada correta está sendo usada. Se a chave não tiver o nome padrão (ex: `id_rsa`), você deve especificá-la com `ssh -i ~/.ssh/minha_chave usuario@host` ou adicioná-la ao agente SSH (`ssh-add`).

### 3. Verificação do Servidor (Remoto)
Se você tiver acesso ao servidor (via console ou outro usuário), verifique:
*   **Arquivo `authorized_keys`**: A chave pública correspondente à sua chave privada deve estar listada dentro do arquivo `~/.ssh/authorized_keys` do usuário remoto. Certifique-se de que a chave está em uma única linha e não foi truncada.

### 4. Permissões de Arquivos e Pastas
O SSH é extremamente rigoroso com permissões por questões de segurança. Se as permissões forem "abertas demais", o servidor ignorará as chaves:
*   **Pasta Home do usuário**: Não pode ter escrita para "outros" ou "grupo" (ex: `chmod 755 ~` ou `700`).
*   **Pasta `.ssh`**: Deve ter permissões `700` (`drwx------`).
*   **Arquivo `authorized_keys`**: Deve ter permissões `600` (`-rw-------`).

### 5. Configurações do Daemon SSH (`sshd_config`)
Verifique o arquivo `/etc/ssh/sshd_config` no servidor:
*   **AllowUsers**: Se a diretiva `AllowUsers` estiver configurada, apenas os usuários explicitamente listados ali podem logar. Verifique se o seu usuário está incluído.
*   **PubkeyAuthentication**: Certifique-se de que `PubkeyAuthentication yes` está habilitado.
*   **AuthorizedKeysFile**: Verifique se o caminho para o arquivo de chaves está correto (geralmente `.ssh/authorized_keys`).
```

3. Para sair do Goose:

```bash
exit
```

## Troubleshooting comum desta aula

#### Erro: `Permission denied`

Possíveis causas:

* dono incorreto;
* grupo incorreto;
* permissão restritiva demais;
* ACL ausente;
* atributo imutável ativo;
* falta de permissão em algum diretório do caminho.

Comandos úteis:

```bash
id
groups
ls -l
ls -ld
namei -l /caminho/do/arquivo
getfacl /caminho/do/arquivo
lsattr /caminho/do/arquivo
```

#### Erro: `Permission denied (publickey)`

Possíveis causas:

* usuário remoto incorreto;
* chave privada errada;
* chave pública ausente no `authorized_keys`;
* permissões incorretas em `~/.ssh`;
* `AllowUsers` bloqueando o usuário;
* tentativa de login em conta diferente da configurada.

Comandos úteis:

```bash
ssh -v -i ~/.ssh/703-admin admin703@IP_PUBLICO_DA_INSTANCIA_DE_APLICACOES
ls -ld ~/.ssh
ls -l ~/.ssh/703-admin
```

Na instância de **aplicações**:

```bash
sudo ls -ld /home/admin703/.ssh
sudo ls -l /home/admin703/.ssh/authorized_keys
sudo sshd -T | egrep 'permitrootlogin|passwordauthentication|pubkeyauthentication|allowusers'
```

#### Conta não aceita login

Possíveis causas:

* conta bloqueada;
* shell inválido;
* senha expirada;
* política de expiração aplicada;
* usuário não permitido pelo SSH.

Comandos úteis:

```bash
sudo passwd -S usuario
sudo chage -l usuario
getent passwd usuario
sudo sshd -T | grep allowusers
```

#### Encerramento do laboratório

1. Saia da **instância de aplicações**:

```bash
exit
```

2. Saia da **instância de operações**:

```bash
exit
```

3. No **Cloud Shell**, desligue as duas instâncias:

```bash
gcloud compute instances stop sysadmin-app-server sysadmin-ops-server --zone=us-central1-c
```

#### Resumo da aula

* Nesta aula, você estruturou a camada de identidade, permissões e acesso seguro do laboratório;
* Criou os usuários `admin703` e `oper703`, além do grupo `projeto703`;
* Consultou contas, grupos, sessões e histórico básico de login com comandos como `getent`, `id`, `groups`, `who`, `w`, `last` e `lastlog`;
* Gerenciou senha, bloqueio e expiração de contas com `passwd` e `chage`;
* Trabalhou com permissões tradicionais, `umask`, SGID, Sticky Bit, ACLs e atributos de arquivo;
* Criou a estrutura `/srv/703` para o projeto do curso;
* Delegou privilégios administrativos com `sudo` e validou regras com `visudo`;
* Configurou acesso SSH por chave da **instância de operações** para a **instância de aplicações**;
* Aplicou hardening básico de SSH com `PermitRootLogin`, `PasswordAuthentication`, `PubkeyAuthentication` e `AllowUsers`;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar permissões, sudo, SSH e troubleshooting.
