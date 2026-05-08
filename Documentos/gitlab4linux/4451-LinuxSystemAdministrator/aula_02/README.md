
# Operação prática do Linux

**Competências da aula**

* Operar o Linux com mais segurança pela linha de comando;
* Acessar a **instância de operações** e validar usuário, hostname, shell e ambiente da sessão;
* Compreender o papel da **instância de aplicações** e da **instância de operações** na topologia do curso;
* Identificar comandos internos, externos, aliases, variáveis de ambiente e uso do `PATH`;
* Navegar pela estrutura básica do sistema de arquivos Linux;
* Trabalhar com caminhos absolutos, relativos e atalhos como `.`, `..`, `~` e `-`;
* Usar histórico, atalhos de terminal, autocompletar, curingas e variações do `ls`;
* Criar, organizar, mover, remover e inspecionar arquivos e diretórios;
* Organizar a estrutura inicial do ambiente.

## Projeto da aula

Organizar a área inicial de trabalho do administrador na **instância de operações**, validando shell, ambiente, navegação e estrutura de diretórios usada ao longo do curso.

O foco principal da aula continua sendo a prática manual no terminal. O **Goose** será usado de forma pontual para revisar conceitos importantes, sem substituir a execução dos comandos e a interpretação das saídas.

### Visão geral da topologia a partir desta aula

A partir de agora, o laboratório passa a ter duas funções bem definidas:

* **Instância de aplicações (`sysadmin-app-server`)**: servidor responsável por hospedar os serviços e a aplicação do curso. Será usado nas próximas aulas para instalação de pacotes, configuração de serviços, publicação com NGINX, armazenamento, backup e troubleshooting operacional;
* **Instância de operações (`sysadmin-ops-server`)**: servidor de apoio administrativo, usado para acesso remoto, diagnóstico, cópia de arquivos, operações auxiliares e uso do **Goose**.

Essa separação evita concentrar todos os papéis em um único host e aproxima o curso de uma rotina mais realista de infraestrutura.

Nesta aula, os laboratórios serão executados na **instância de operações**, preservando a instância de aplicações para os próximos módulos de serviços, aplicação e troubleshooting.

#### Acesso ao laboratório por terminal local ou por navegador

Sempre que possível, você pode acessar suas instâncias por terminal local. Exemplo:

```bash
ssh -i caminho/da/chave_privada usuario@IP_EXTERNO_DA_INSTÂNCIA
```

Em ambientes corporativos com restrições, esse acesso também pode ser feito pelo **Cloud Shell**, disponível no próprio console da GCP. Exemplo:

```bash
gcloud compute ssh NOME_DA_INSTANCIA --zone=ZONA_DA_INSTANCIA
```

Para este curso, isso é importante porque permite acompanhar os laboratórios mesmo em computadores com restrições de instalação local.

## Shells Linux e uso prático do terminal

O shell é o interpretador de comandos do sistema. É por meio dele que você envia instruções ao Linux, executa programas, manipula arquivos, consulta informações e automatiza tarefas.

No dia a dia de administração, o shell não é um recurso secundário: ele é a principal interface de operação do ambiente.

Entre os shells mais conhecidos no ecossistema Unix/Linux, podemos destacar:

* `sh`
* `bash`
* `zsh`
* `ksh`
* `csh`

Neste curso, a referência principal será o **Bash**.

### LAB 2.1 - Acessar a instância de operações e confirmar o shell em uso

Neste **laboratório** você vai acessar a **instância de operações** criada na aula anterior e confirmar informações básicas do ambiente. Essa instância será usada como ambiente principal desta aula, pois nela o **Goose** já foi instalado e configurado.

1. Para começar, logue em sua conta na GCP.

![Acessar a instância de operações na GCP - ETAPA 1](images/login-gcp1.png)

2. Em seguida, abra o **Cloud Shell** através do ícone na parte superior da tela.

![Acessar a instância de operações na GCP - ETAPA 2](images/login-gcp2.png)

> Se você ficou muito tempo sem acessar o Cloud Shell, clique no link **Autorizar**.

3. Para melhorar a experiência dentro do Cloud Shell, clique no ícone para maximizar o terminal.

![Acessar a instância de operações na GCP - ETAPA 3](images/login-gcp3.png)

4. Antes de acessar a instância de operações, execute o comando abaixo para iniciá-la.

```bash
gcloud compute instances start sysadmin-ops-server --zone=us-central1-c
```

5. Aguarde alguns segundos e execute o comando necessário para conectar na instância `sysadmin-ops-server`.

```bash
gcloud compute ssh sysadmin-ops-server --zone=us-central1-c
```

6. Uma vez conectado na instância, execute:

```bash
whoami
```

Resultado esperado:

```text
NOME_DO_USUÁRIO_DA_SESSÃO
```

```bash
hostname
```

Resultado esperado:

```text
sysadmin-ops-server
```

```bash
echo $SHELL
```

Resultado esperado:

```text
/bin/bash
```

```bash
ps -p $$
```

Resultado esperado:

```text
    PID TTY          TIME CMD
   4713 pts/0    00:00:00 bash
```

```bash
echo $0
```

Resultado esperado:

```text
-bash
```

```bash
printf '%s\n' "$BASH_VERSION"
```

Resultado esperado:

```text
5.1.8(1)-release
```

> A versão do Bash pode variar conforme a imagem do sistema operacional utilizada.

7. Observe:

* Qual usuário está logado;
* Em qual máquina você está;
* Qual shell está sendo usado;
* Qual processo representa seu shell atual;
* Se você realmente está em uma sessão Bash.

#### Objetivo

* Confirmar que você está conectado na instância correta;
* Validar usuário, hostname e shell em uso;
* Garantir que a prática da aula será feita na **instância de operações**.

## Uso controlado do Goose nesta aula

Nesta aula, o **Goose** será usado em um momento pontual, como apoio para revisar conceitos importantes da linha de comando.

Para evitar consumo excessivo da cota da API, não vamos consultar o Goose após todos os laboratórios. A prática principal continua sendo feita manualmente no terminal.

Use o Goose apenas no checkpoint indicado.

Antes de perguntar ao Goose, execute os comandos, observe a saída e tente interpretar por conta própria. Depois, use a IA para validar sua compreensão.

Ao usar o Goose, prefira prompts objetivos e sempre informe quando ele não deve executar comandos.

Exemplo de orientação:

```text
Não execute comandos.

Explique de forma curta o conceito abaixo...
```

> Observação sobre limite de uso da API:
>
> O Goose utiliza um provedor externo de IA via API. Dependendo do plano, modelo e cota disponível, pode ocorrer erro de limite de requisições, como `Rate limit exceeded`.
>
> Se isso acontecer, aguarde alguns segundos e tente novamente, ou siga o laboratório normalmente sem usar o Goose naquele momento.
>
> O uso da IA nesta aula é complementar. O mais importante é executar os comandos, observar as saídas e desenvolver a interpretação técnica.

## Comandos internos, comandos externos e `PATH`

No Linux, alguns comandos são executados diretamente pelo shell, enquanto outros correspondem a programas externos presentes no sistema de arquivos.

### Comandos internos

São embutidos no próprio shell.

**Exemplos:**

* `cd`
* `echo`
* `source`
* `help`

### Comandos externos

São binários ou executáveis localizados no sistema de arquivos.

**Exemplos:**

* `ls`
* `cat`
* `cp`
* `grep`

### Variável `PATH`

A variável `PATH` informa ao shell em quais diretórios ele deve procurar executáveis quando você digita um comando sem caminho completo.

Exemplo:

```bash
echo $PATH
```

Se você digita apenas:

```bash
ls
```

o shell procura `ls` nos diretórios definidos em `PATH`.

### Comandos úteis para identificar isso

```bash
type cd
type ls
help cd
which ls
whereis ls
command -v ls
```

### `command -v`

`which` ainda aparece muito em documentação e uso prático, mas `command -v` é mais confiável dentro do shell porque consulta a própria resolução do shell e funciona melhor para scripts e para distinguir aliases, built-ins e binários.

## Variáveis de ambiente e inspeção rápida do shell

O Sysadmin precisa aprender não só `PATH`, mas também a inspecionar o ambiente da sessão.

### Comandos úteis

```bash
env | head
printenv | head
printenv HOME
printenv USER
printenv SHELL
printenv PATH
```

### Leitura prática

Isso ajuda a perceber que o shell opera dentro de um ambiente de variáveis que afeta execução de comandos, localização de arquivos e comportamento de programas.

### LAB 2.2 - Identificar comandos, `PATH` e ambiente da sessão

Neste **laboratório** você vai verificar o tipo de alguns comandos, observar como o sistema encontra executáveis e inspecionar variáveis relevantes do ambiente.

1. Execute:

```bash
type cd
type echo
type ls
type cat
type grep
type pwd
```

Resultados esperados:

```text
cd is a shell builtin
echo is a shell builtin
ls is aliased to `ls --color=auto'
cat is /usr/bin/cat
grep is aliased to `grep --color=auto'
pwd is a shell builtin
```

2. Depois execute:

```bash
help cd
which ls
whereis ls
command -v ls
command -v cd
echo $PATH
```

Resultados esperados:

```text
alias ls='ls --color=auto'
        /usr/bin/ls
ls: /usr/bin/ls /usr/share/man/man1/ls.1.gz
alias ls='ls --color=auto'
cd
/home/usuario/.local/bin:/home/usuario/bin:/usr/local/bin:/usr/bin:/usr/local/sbin:/usr/sbin
```

> A saída do `PATH` pode variar de acordo com o usuário e a distribuição utilizada.

3. Agora observe também o ambiente da sessão:

```bash
env | head -n 5
printenv | head -n 5
printenv HOME
printenv USER
printenv SHELL
printenv PATH
pwd
```

Resultados esperados:

```text
SHELL=/bin/bash
HISTCONTROL=ignoredups
HISTSIZE=1000
HOSTNAME=sysadmin-ops-server
PWD=/home/usuario
SHELL=/bin/bash
HISTCONTROL=ignoredups
HISTSIZE=1000
HOSTNAME=sysadmin-ops-server
PWD=/home/usuario
/home/usuario
usuario
/bin/bash
/home/usuario/.local/bin:/home/usuario/bin:/usr/local/bin:/usr/bin:/usr/local/sbin:/usr/sbin
/home/usuario
```

4. Compare os resultados e responda:

* Quais são internos;
* Quais são externos;
* Em quais casos o shell resolve o comando diretamente;
* Por que `PATH` é importante;
* Em que `command -v` é mais útil do que `which`;
* Como variáveis como `HOME`, `USER`, `SHELL` e `PATH` ajudam a entender a sessão atual.

#### Objetivo

* Começar a conectar shell, ambiente e execução;
* Preparar a base para personalização nas próximas aulas.

#### Checkpoint com Goose

1. Após concluir o LAB, inicie ou retome uma sessão com o Goose:

```bash
goose session
```

2. Use o prompt abaixo:

```text
Não execute comandos.

Explique de forma curta a diferença entre:

- comando interno;
- comando externo;
- alias;
- executável encontrado pelo PATH.

Use como referência estes comandos: cd, echo, ls, cat, grep, pwd e command -v.
```

Resultado esperado:

```text
Aqui está a explicação curta:

* **Comando Interno (Built-in):** implementado dentro do próprio shell. Normalmente não depende de um executável externo no disco.
  * Exemplos: `cd`, `pwd`, `echo`.

* **Comando Externo:** programa independente, armazenado como arquivo executável no sistema de arquivos. O shell localiza e executa esse programa quando necessário.
  * Exemplos: `cat`, `grep`.

* **Alias:** apelido ou atalho definido pelo usuário ou pelo sistema para substituir um comando por outro, geralmente adicionando opções automáticas.
  * Exemplo: `ls` frequentemente é um alias para `ls --color=auto`.

* **Executável encontrado pelo PATH:** é a forma como o shell localiza comandos externos. O `PATH` é uma lista de diretórios onde o shell procura executáveis quando você digita um comando sem informar o caminho completo.
  * Exemplo: ao digitar `ls`, o shell busca nos diretórios do `PATH` até encontrar o executável, por exemplo `/usr/bin/ls`.
```

> Compare a explicação do Goose com as saídas que você obteve no terminal.

3. Para sair da sessão interativa do Goose, use o comando `exit`.

```bash
exit
```

## Estrutura básica do sistema de arquivos (FHS)

Diretórios no Linux seguem uma organização tradicional que ajuda a localizar arquivos do sistema, configurações, logs e dados operacionais.

### Diretórios importantes para administração

* `/` -> raiz do sistema
* `/etc` -> arquivos de configuração
* `/var` -> dados variáveis, incluindo logs
* `/var/log` -> logs do sistema e de serviços
* `/home` -> diretórios pessoais dos usuários
* `/root` -> diretório pessoal do root
* `/tmp` -> arquivos temporários
* `/srv` -> dados usados por serviços
* `/usr/bin` -> executáveis não essenciais do sistema
* `/usr/sbin` -> executáveis administrativos não essenciais
* `/proc` -> informações de processos e kernel
* `/sys` -> informações e controles de dispositivos e kernel
* `/run` -> dados de execução desde o último boot

Não é necessário decorar tudo agora, mas o Sysadmin precisa começar a desenvolver um mapa mental desses diretórios.

## Caminhos absolutos, relativos e atalhos de navegação

#### Conceitos importantes

* **caminho absoluto**: começa em `/`
* **caminho relativo**: depende do diretório atual
* `.` representa o diretório atual
* `..` representa o diretório pai
* `~` representa o diretório do usuário
* `-` representa o diretório anterior

#### Exemplos

```bash
pwd
cd /usr/share
pwd
cd ..
pwd
cd ../../
pwd
cd ~
pwd
cd -
pwd
/bin/ls
```

#### Complemento importante: interpretar caminhos reais

Em ambiente Linux moderno, links simbólicos aparecem o tempo todo. Vale incluir:

```bash
readlink -f /bin/sh
realpath /etc/../etc/passwd
basename /etc/passwd
dirname /etc/passwd
```

#### Por que isso vale muito

Esses comandos ajudam a:

* Resolver o caminho real de um arquivo;
* Entender para onde um link aponta;
* Decompor caminho em diretório e nome base;
* Evitar confusão em troubleshooting e scripts.

### LAB 2.3 - Navegar pelo sistema e interpretar caminhos

Neste **laboratório** você vai visitar diretórios importantes para administração, reforçar a noção de caminhos absolutos e relativos e praticar a interpretação de caminhos reais.

1. Navegue por alguns diretórios relevantes do sistema:

```bash
pwd
cd /
pwd
cd /etc
pwd
cd /var/log
pwd
cd /home
pwd
cd /tmp
pwd
cd /proc
pwd
cd /sys
pwd
cd /run
pwd
cd ~
pwd
cd -
pwd
```

2. Agora pratique navegação com caminhos absolutos, relativos e atalhos:

```bash
pwd
cd /usr/share
pwd
cd ..
pwd
cd ../../
pwd
cd ~
pwd
cd -
pwd
```

3. Interprete caminhos reais e componentes de caminho:

```bash
cd /usr/share/doc
pwd
cd ../../
pwd
cd /tmp
pwd
cd ..
pwd
cd -
pwd
cd ~
pwd
readlink -f /bin/sh
realpath /etc/../etc/passwd
basename /etc/passwd
dirname /etc/passwd
```

4. Observe:

* Quais caminhos são absolutos;
* O que muda quando você usa `~`, `..` e `-`;
* Quais diretórios aparecem mais ligados à administração do sistema;
* Como `readlink -f` e `realpath` ajudam a resolver o caminho real;
* Como `basename` e `dirname` ajudam a decompor um caminho.

#### Objetivo

* Reforçar a noção de posição atual no sistema;
* Mostrar que o mesmo alvo pode ser alcançado de mais de uma forma;
* Introduzir resolução de caminhos reais, muito útil em operação e script.

## Atalhos de produtividade no terminal

O shell oferece vários atalhos que melhoram muito a produtividade.

#### Atalhos úteis

* `Ctrl + A` -> início da linha
* `Ctrl + E` -> fim da linha
* `Ctrl + U` -> apaga até o início
* `Ctrl + K` -> apaga até o fim
* `Ctrl + Y` -> cola o conteúdo apagado por `Ctrl + U` ou `Ctrl + K`
* `Ctrl + L` -> limpa a tela
* `Ctrl + R` -> busca no histórico
* `Tab` -> autocompletar
* `Ctrl + C` -> interrompe o comando atual
* `Ctrl + D` -> encerra a sessão atual

### Histórico e reutilização de comandos

O histórico permite recuperar comandos já executados e reutilizá-los com mais rapidez.

* `history` -> mostra histórico da sessão e das sessões anteriores;
* `fc` -> permite reutilizar ou editar comandos do histórico.

#### Exemplos úteis

```bash
history | tail -n 20
fc -l -10
```

## Metacaracteres e curingas do shell

O shell usa metacaracteres para expandir padrões de nomes de arquivos e diretórios.

### Curingas importantes

* `*` -> qualquer quantidade de caracteres
* `?` -> um único caractere
* `[]` -> qualquer caractere dentro do conjunto
* `[!...]` -> qualquer caractere fora do conjunto

#### Exemplos

```bash
ls /etc/host*
ls /dev/sd*
ls /dev/sd?
ls /dev/sda[0-9]
ls /dev/sda[!0]
```

#### Observação importante

Esses padrões são processados pelo shell antes do comando rodar. Por isso, eles fazem parte da prática de linha de comando e não apenas de um comando específico.

## Comandos básicos de listagem e inspeção

#### `ls`

O `ls` é um dos comandos mais usados do Linux.

#### Opções muito úteis

Execute o comando `ls` com diversas opções:

```bash
ls
ls -l
ls -a
ls -lh
ls -F
ls -R
ls -ltr
ls -lS
ls -i
ls -n
```

#### O que essas opções ajudam a ver

* Detalhes de arquivos;
* Ocultos;
* Tamanhos legíveis;
* Tipo visual de entrada;
* Recursão;
* Ordenação por data;
* Ordenação por tamanho;
* Inode;
* UID e GID numéricos.

### LAB 2.4 - Trabalhar com histórico, curingas e variações úteis de `ls`

Neste **laboratório** você vai usar recursos de produtividade do shell, experimentar expansão por padrão e enxergar um diretório de formas diferentes.

1. Recupere o histórico recente:

```bash
history | tail -n 20
```

2. Liste rapidamente os últimos 10 comandos executados:

```bash
fc -l -10
```

3. Depois use na prática:

* `Ctrl + R` para localizar um comando já executado;
* `!n` para repetir um comando do histórico, se estiver confortável com isso.

> Aqui vale reforçar cuidado: repetir comandos do histórico sem ler pode ser perigoso em administração de sistemas.

4. Agora teste alguns curingas no terminal:

```bash
ls /etc/host*
ls /etc/p*
ls /dev/sd* 2>/dev/null
ls /dev/sd? 2>/dev/null
ls /etc/*.conf | head
```

5. Em seguida, explore variações úteis de `ls`:

```bash
cd ~
ls
ls -l
ls -a
ls -lh
ls -F
ls -i
ls -n
ls -ltr
```

6. Observe:

* Quando `*` retorna muitos resultados;
* Quando `?` restringe mais a busca;
* Como o shell expande padrões antes do comando executar;
* Como o histórico pode acelerar a operação;
* Como `ls` muda a leitura do diretório conforme as opções usadas.

#### Objetivo

* Ganhar fluidez com o terminal;
* Experimentar recursos práticos de navegação e inspeção;
* Começar a ler permissões, dono, grupo, tamanho, inode e arquivos ocultos.

## Manipulação de arquivos e diretórios

Você vai usar o terminal o tempo todo para criar estrutura, organizar conteúdo e preparar o ambiente.

#### Comandos principais

```bash
mkdir
touch
cp
mv
rm
rmdir
file
stat
du
```

#### Exemplos

```bash
mkdir -p ~/curso703/lab02
touch ~/curso703/lab02/arquivo.txt
cp ~/curso703/lab02/arquivo.txt ~/curso703/lab02/arquivo-copia.txt
mv ~/curso703/lab02/arquivo-copia.txt ~/curso703/lab02/arquivo-renomeado.txt
rm ~/curso703/lab02/arquivo-renomeado.txt
du -sh ~/curso703
```

### `du`

O Sysadmin costuma ver `ls -lh` e achar que já entendeu tamanho de dados. `du` é essencial porque mostra **uso real em disco** de diretórios e árvores de arquivos.

## `touch`, `file`, `stat`, `mv`, `basename`, `dirname`

#### `touch`

Cria arquivo vazio ou atualiza timestamps.

#### `file`

Mostra o tipo do arquivo.

#### `stat`

Mostra metadados detalhados.

#### `mv`

Move ou renomeia arquivos e diretórios.

#### `basename`

Extrai o nome final do caminho.

### `dirname`

Extrai o diretório do caminho.

### LAB 2.5 - Organizar a estrutura inicial do ambiente e manipular arquivos

Neste **laboratório** você vai criar a estrutura base da sua área de trabalho na instância de operações e praticar operações simples de rotina.

1. Crie a estrutura inicial:

```bash
mkdir -p ~/curso703/{scripts,logs,tmp,docs,backup}
```

2. Liste a estrutura:

```bash
ls -l ~/curso703
```

3. Se o `tree` estiver disponível, use:

```bash
tree ~/curso703
```

4. Crie alguns arquivos iniciais:

```bash
touch ~/curso703/docs/leia-me.txt
touch ~/curso703/logs/operacao.log
touch ~/curso703/scripts/teste.sh
```

5. Verifique o tipo dos arquivos e alguns metadados:

```bash
file ~/curso703/docs/leia-me.txt
file ~/curso703/scripts/teste.sh
stat ~/curso703/docs/leia-me.txt
du -sh ~/curso703
```

6. Agora pratique criação, inspeção e movimentação de arquivos:

```bash
cd ~/curso703/tmp
touch teste.txt
file teste.txt
stat teste.txt
basename /tmp/teste.txt
dirname /tmp/teste.txt
mv teste.txt teste-renomeado.txt
ls -l
```

7. Para desconectar da instância e voltar ao Cloud Shell, execute o comando `exit`.

```bash
exit
```

8. Já de volta ao Cloud Shell, desligue a instância de operações.

```bash
gcloud compute instances stop sysadmin-ops-server --zone=us-central1-c
```

#### Objetivo

* Criar a estrutura base do ambiente operacional;
* Trabalhar com arquivos e diretórios no contexto real do curso;
* Reforçar inspeção básica com `file`, `stat`, `du`, `basename` e `dirname`.

#### Resumo da aula

* Nesta aula, você consolidou a operação prática inicial do Linux pela linha de comando;
* Acessou a **instância de operações** e validou informações básicas da sessão, como usuário, hostname e shell;
* Revisou a função da **instância de aplicações** e da **instância de operações** no laboratório;
* Trabalhou com comandos internos, externos, aliases, variáveis de ambiente e `PATH`;
* Navegou pelo sistema de arquivos e praticou caminhos absolutos, relativos e atalhos;
* Usou histórico, atalhos, curingas e opções do `ls` para ganhar produtividade;
* Criou e organizou a estrutura inicial do ambiente em `~/curso703`;
* Manipulou e inspecionou arquivos e diretórios com comandos como `mkdir`, `touch`, `cp`, `mv`, `rm`, `file`, `stat` e `du`;
* Usou o **Goose** de forma pontual para revisar `PATH`, comandos internos, externos e aliases;
* Preparou a base prática para as próximas aulas de administração Linux.
