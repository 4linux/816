
# Gerenciamento de pacotes e software

**Competências da aula**

* Entender o papel dos gerenciadores de pacotes na administração Linux;
* Diferenciar ferramentas de alto nível, como **APT** e **DNF**, de ferramentas de base, como **DPKG** e **RPM**;
* Confirmar a distribuição e o ecossistema de pacotes usado em cada VM do laboratório;
* Instalar, consultar, atualizar e remover pacotes na **instância de aplicações** com **APT**;
* Instalar, consultar, atualizar e remover pacotes na **instância de operações** com **DNF**;
* Inspecionar pacotes instalados com **DPKG** e **RPM**;
* Consultar repositórios, versões candidatas e dependências de pacotes;
* Compreender, em nível introdutório, quando a compilação de software pode aparecer em ambientes Linux;
* Praticar troubleshooting básico de instalação de pacotes;
* Usar o **Goose** de forma objetiva e controlada para interpretar erros de instalação e revisar hipóteses.

## Projeto da aula

Nesta aula, você vai preparar melhor o laboratório para a operação real, instalando, consultando e removendo pacotes nas duas VMs do ambiente.

A **instância de aplicações** usa Ubuntu Server e será administrada principalmente com **APT**. A **instância de operações** usa Oracle Linux e será administrada principalmente com **DNF**. Essa diferença é importante porque aproxima o Sysadmin de um cenário comum em infraestrutura: administrar distribuições Linux de famílias diferentes.

O foco da aula não é decorar comandos, mas entender o fluxo operacional:

* atualizar metadados;
* pesquisar pacotes;
* consultar detalhes;
* instalar software;
* verificar o que foi instalado;
* remover pacotes;
* interpretar erros;
* validar hipóteses antes de repetir comandos.

O **Goose** será usado apenas em checkpoints pontuais, como apoio à interpretação de erros e comparação entre os ecossistemas APT/DNF.

### Visão geral do laboratório nesta aula

Nesta aula, o laboratório trabalha com duas VMs:

* **instância de aplicações (`sysadmin-app-server`)**: baseada em **Ubuntu Server 24.04 LTS**, usando **APT** e pacotes `.deb`;
* **instância de operações (`sysadmin-ops-server`)**: baseada em **Oracle Linux 9**, usando **DNF** e pacotes `.rpm`.

Essa separação ajuda o Sysadmin a perceber que os comandos mudam, mas o raciocínio administrativo é parecido:

```text
Pesquisar -> Inspecionar -> Instalar -> Validar -> Remover -> Investigar erro
```

## O que é um gerenciador de pacotes

Um gerenciador de pacotes é a ferramenta responsável por instalar, atualizar, remover e consultar software no sistema operacional.

Na prática, ele ajuda a:

* localizar software disponível;
* baixar pacotes de repositórios configurados;
* resolver dependências;
* registrar o que foi instalado;
* atualizar programas com mais controle;
* remover pacotes de forma rastreável.

Sem gerenciador de pacotes, a administração fica mais frágil, porque o software passa a ser instalado manualmente, com menor controle de versões, origem e dependências.

#### Conceitos importantes

* **Pacote**: unidade de software distribuída pelo sistema;
* **Repositório**: origem organizada de pacotes;
* **Metadados**: informações sobre nome, versão, dependências e origem;
* **Dependência**: pacote necessário para outro pacote funcionar corretamente.

## Ferramentas de alto nível e ferramentas de base

No Linux, normalmente existem ferramentas de alto nível e ferramentas de base.

### Ferramentas de alto nível

São as ferramentas usadas no dia a dia para instalar, remover, atualizar e resolver dependências automaticamente.

| Distribuição                 | Ferramenta principal |
| ---------------------------- | -------------------- |
| Debian / Ubuntu              | `apt`                |
| Oracle Linux / RHEL / Fedora | `dnf`                |

### Ferramentas de base

São ferramentas mais próximas do formato do pacote. Elas são úteis para consulta, inspeção e instalação local, mas não são as melhores para resolver dependências automaticamente.

| Ecossistema            | Formato | Ferramenta de base |
| ---------------------- | ------- | ------------------ |
| Debian / Ubuntu        | `.deb`  | `dpkg`             |
| Oracle / RHEL / Fedora | `.rpm`  | `rpm`              |

Em resumo:

* use **APT** e **DNF** no dia a dia;
* use **DPKG** e **RPM** para inspeção, consulta e casos específicos.

### LAB 5.1 - Confirmar distribuição e gerenciadores em cada VM

Neste **laboratório**, você vai iniciar as duas instâncias e confirmar qual distribuição e qual gerenciador de pacotes está presente em cada uma.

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

6. Na **instância de aplicações**, execute:

```bash
hostname
cat /etc/os-release
command -v apt
command -v apt-get
command -v apt-cache
command -v dpkg
command -v dpkg-query
```

7. Abra uma nova guia no Cloud Shell, através do ícone **+**.

![Acessar a instância na GCP - ETAPA 4](images/login-gcp4.png)

8. Na nova guia, acesse a **instância de operações**:

```bash
gcloud compute ssh sysadmin-ops-server --zone=us-central1-c
```

9. Na **instância de operações**, execute:

```bash
hostname
cat /etc/os-release
command -v dnf
command -v rpm
```

#### Observe

* qual distribuição está em cada VM;
* qual ferramenta de alto nível está disponível;
* qual ferramenta de base está disponível;
* por que o Ubuntu usa APT/DPKG e o Oracle Linux usa DNF/RPM.

#### Objetivo

* Confirmar o papel de cada VM;
* Identificar o ecossistema de pacotes de cada distribuição;
* Preparar o ambiente para os próximos laboratórios.

## Trabalhando com APT na instância de aplicações

O **APT** é o gerenciador de pacotes usado em distribuições Debian-like, como Ubuntu.

Ele será usado na **instância de aplicações** para:

* atualizar metadados;
* pesquisar pacotes;
* consultar informações;
* instalar software;
* remover pacotes;
* verificar dependências.

### Comandos úteis com APT

Atualizar metadados:

```bash
sudo apt update
```

Listar pacotes com atualização disponível:

```bash
apt list --upgradable
```

Pesquisar pacote:

```bash
apt search nome-do-pacote
```

Mostrar detalhes:

```bash
apt show nome-do-pacote
```

Instalar pacote:

```bash
sudo apt install nome-do-pacote
```

Remover pacote:

```bash
sudo apt remove nome-do-pacote
```

Remover pacote e arquivos de configuração:

```bash
sudo apt purge nome-do-pacote
```

Remover dependências órfãs:

```bash
sudo apt autoremove
```

### Comandos úteis de apoio

Consultar versão instalada e candidata:

```bash
apt-cache policy nome-do-pacote
```

Consultar dependências:

```bash
apt-cache depends nome-do-pacote
```

Consultar pacotes instalados com DPKG:

```bash
dpkg -l
dpkg -s nome-do-pacote
dpkg -L nome-do-pacote
```

### LAB 5.2 - Pesquisar, instalar, inspecionar e remover pacotes com APT

Neste **laboratório**, você vai executar um fluxo básico de gerenciamento de pacotes na **instância de aplicações**.

> Execute os comandos abaixo na instância `sysadmin-app-server`.

1. Atualize os metadados:

```bash
sudo apt update
```

2. Veja se existem pacotes com atualização disponível:

```bash
apt list --upgradable
```

3. Pesquise o pacote `tree`:

```bash
apt search tree
apt show tree
apt-cache policy tree
apt-cache depends tree
```

4. Instale o pacote:

```bash
sudo apt install -y tree
```

5. Valide a instalação:

```bash
command -v tree
tree --version
dpkg -l tree
dpkg -s tree
dpkg -L tree | head
dpkg -S "$(command -v tree)"
```

6. Remova o pacote:

```bash
sudo apt remove -y tree
```

7. Remova arquivos de configuração, se existirem, e dependências órfãs:

```bash
sudo apt purge -y tree
sudo apt autoremove -y
```

8. Confirme a remoção:

```bash
dpkg -l tree
command -v tree
```

## Inspecionar repositórios APT

Ainda na **instância de aplicações**, execute:

```bash
ls -l /etc/apt/
ls -l /etc/apt/sources.list.d
grep -R "URIs:\|Suites:\|Components:\|deb " /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null
apt-cache policy | head -n 50
```

#### Observe

* de onde o Ubuntu busca pacotes;
* qual versão do pacote era candidata;
* quais dependências o pacote possuía;
* como o DPKG ajuda a consultar o que foi instalado.

#### Objetivo

* Praticar o fluxo básico com APT;
* Consultar pacote antes e depois da instalação;
* Usar DPKG como ferramenta de inspeção;
* Localizar repositórios configurados no Ubuntu.

## Trabalhando com DNF na instância de operações

O **DNF** é o gerenciador de pacotes usado em distribuições da família RPM, como Oracle Linux, RHEL e Fedora.

Ele será usado na **instância de operações** para:

* atualizar cache;
* pesquisar pacotes;
* consultar informações;
* instalar software;
* remover pacotes;
* consultar repositórios;
* usar o RPM como apoio de inspeção.

### Comandos úteis com DNF

Atualizar cache:

```bash
sudo dnf makecache
```

Pesquisar pacote:

```bash
dnf search nome-do-pacote
```

Mostrar detalhes:

```bash
dnf info nome-do-pacote
```

Instalar pacote:

```bash
sudo dnf install -y nome-do-pacote
```

Remover pacote:

```bash
sudo dnf remove -y nome-do-pacote
```

Listar atualizações:

```bash
dnf list updates
```

Listar repositórios:

```bash
dnf repolist
```

### Comandos úteis com RPM

Consultar se pacote está instalado:

```bash
rpm -q nome-do-pacote
```

Listar arquivos instalados pelo pacote:

```bash
rpm -ql nome-do-pacote
```

Descobrir a qual pacote pertence um arquivo:

```bash
rpm -qf /caminho/do/arquivo
```

Consultar informações do pacote:

```bash
rpm -qi nome-do-pacote
```

### LAB 5.3 - Pesquisar, instalar, inspecionar e remover pacotes com DNF

Neste **laboratório**, você vai executar um fluxo básico de gerenciamento de pacotes na **instância de operações**.

> Execute os comandos abaixo na instância `sysadmin-ops-server`.

1. Atualize o cache:

```bash
sudo dnf makecache
```

2. Liste atualizações disponíveis:

```bash
dnf list updates
```

3. Pesquise o pacote `tree`:

```bash
dnf search tree
dnf info tree
```

4. Se o `repoquery` estiver disponível, consulte dependências:

```bash
dnf repoquery --requires tree 2>/dev/null
```

> Se o comando não retornar nada ou não estiver disponível, siga normalmente.

5. Instale o pacote:

```bash
sudo dnf install -y tmux
```

6. Valide a instalação:

```bash
command -v tmux
rpm -q tmux
rpm -qi tmux
rpm -ql tmux | head
rpm -qf "$(command -v tmux)"
```

7. Remova o pacote:

```bash
sudo dnf remove -y tmux
```

8. Confirme a remoção:

```bash
rpm -q tmux
command -v tmux
```

### Inspecionar repositórios DNF

Ainda na **instância de operações**, execute:

```bash
dnf repolist
dnf repolist all
ls -l /etc/yum.repos.d
grep -E '^\[|^name=|^baseurl=|^mirrorlist=|^enabled=' /etc/yum.repos.d/*.repo
```

#### Observe

* quais repositórios estão habilitados;
* como o DNF apresenta informações dos pacotes;
* como o RPM ajuda a verificar o que foi instalado;
* como a lógica é parecida com APT, mesmo com comandos diferentes.

#### Objetivo

* Praticar o fluxo básico com DNF;
* Usar RPM como ferramenta de inspeção;
* Localizar repositórios configurados no Oracle Linux;
* Comparar o raciocínio com o fluxo feito no Ubuntu.

## Dependências e resolução automática

Uma das grandes vantagens dos gerenciadores de alto nível é a resolução automática de dependências.

Isso significa que, ao instalar um pacote, o sistema pode instalar também:

* bibliotecas necessárias;
* ferramentas auxiliares;
* componentes de runtime;
* pacotes exigidos pelo software principal.

O ponto importante é sempre ler o resumo antes de confirmar uma instalação.

### Comparação prática

Na **instância de aplicações**, com APT:

```bash
apt-cache depends curl
apt-cache policy curl
```

Na **instância de operações**, com DNF:

```bash
dnf info curl
dnf repoquery --requires curl 2>/dev/null
```

#### Leitura prática

Em operação real, não basta saber instalar. Você precisa entender:

* o que será instalado;
* de qual repositório virá;
* quais dependências serão adicionadas;
* qual impacto a instalação pode ter no sistema.

## Introdução à compilação em cenários específicos

Nem todo software precisa, ou deve, ser compilado manualmente.

Em administração Linux, a ordem preferencial costuma ser:

1. usar repositório oficial;
2. usar pacote confiável da distribuição;
3. usar repositório externo apenas com critério;
4. compilar manualmente somente quando houver motivo técnico claro.

#### Quando a compilação pode aparecer

* versão necessária não existe no repositório;
* software específico exige build local;
* laboratório ou fornecedor exige compilação;
* o time precisa validar um build de fonte em ambiente controlado.

#### Custos operacionais da compilação

Compilar manualmente pode trazer problemas como:

* mais dependências de build;
* atualização menos automática;
* remoção menos limpa;
* menor rastreabilidade;
* risco de divergência entre servidores.

### Ferramentas comuns de compilação

No Ubuntu:

```bash
apt-cache policy build-essential
```

No Oracle Linux:

```bash
dnf group list | grep -i "Development Tools"
```

Ferramentas comuns:

```bash
gcc --version
make --version
```

> Nesta aula, o objetivo é entender quando a compilação pode aparecer, não transformar compilação em prática principal.

## Troubleshooting de instalação

Ao instalar pacotes, alguns problemas são comuns.

#### Pacote não encontrado

Possíveis causas:

* nome digitado incorretamente;
* metadados desatualizados;
* pacote não existe no repositório habilitado;
* pacote tem nome diferente em outra distribuição.

#### Erro de repositório

Possíveis causas:

* mirror indisponível;
* problema de DNS;
* falha de conectividade;
* repositório externo mal configurado.

#### Dependência não resolvida

Possíveis causas:

* repositório incompleto;
* conflito de versões;
* instalação manual fora do fluxo recomendado;
* mistura de origens de pacotes.

#### Arquivo de lock

Possíveis causas:

* outro processo usando o gerenciador;
* atualização automática em andamento;
* comando anterior ainda em execução.

#### Biblioteca ou comando ausente

Possíveis causas:

* pacote não instalado;
* pacote instalado com nome diferente;
* dependência ausente;
* comando instalado fora do `PATH`.

### LAB 5.4 - Simular erro simples de instalação

Neste **laboratório**, você vai provocar um erro controlado e praticar a leitura da mensagem.

1. Na instância de **aplicações**.

Execute:

```bash
sudo apt install pacote-que-nao-existe-703
```

2. Depois investigue:

```bash
apt search tree
apt search curl
apt-cache policy tree
apt-cache policy curl
```

3. Na instância de **operações**.

Execute:

```bash
sudo dnf install pacote-que-nao-existe-703
```

4. Depois investigue:

```bash
dnf search tmux
dnf search curl
dnf info tmux
dnf info curl
```

## Registre

* qual mensagem de erro apareceu em cada sistema;
* qual trecho da mensagem ajudou mais;
* qual comando você usou para investigar;
* se o erro foi de nome, repositório, dependência ou disponibilidade do pacote.

#### Objetivo

* Praticar leitura de erro;
* Evitar repetição automática de comandos;
* Comparar mensagens de erro do APT e do DNF;
* Desenvolver raciocínio inicial de troubleshooting.

#### Checkpoint com Goose

Neste checkpoint, você vai usar o **Goose** para revisar uma saída real da aula.

1. Na **instância de aplicações** ou na **instância de operações**, copie uma das saídas abaixo:

* erro do APT;
* erro do DNF;
* saída de `apt-cache policy`;
* saída de `dnf info`;
* saída de `dpkg -s`;
* saída de `rpm -qi`.

2. Na **instância de operações**, inicie uma sessão com o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**: Erro de instalação

```text
Não execute comandos.

Explique de forma curta esta mensagem de erro de instalação.

Diga:
1. qual parece ser o problema;
2. qual comando eu deveria usar para investigar;
3. o que eu não devo fazer automaticamente.

Saída:

COLE_AQUI_A_SAÍDA_DO_ERRO
```

**Opção 2**: Comparar APT e DNF

```text
Não execute comandos.

Explique de forma curta a diferença entre APT, DNF, DPKG e RPM.

Use o contexto deste laboratório:
- Ubuntu na instância de aplicações;
- Oracle Linux na instância de operações.
```

**Opção 3**: Repositórios e dependências

```text
Não execute comandos.

Explique de forma curta o que são repositórios e dependências em gerenciadores de pacotes.

Depois explique por que devo ler o resumo antes de instalar um pacote.
```

> Compare a resposta do Goose com as saídas reais do terminal.


Exemplo de resposta para a **opção 3**:

```text
### Repositórios e Dependências

*   **Repositórios:** São servidores centrais onde ficam armazenados os pacotes de software. Funcionam como "lojas de aplicativos" oficiais ou comunitárias, de onde o gerenciador de pacotes baixa e instala o software de forma segura.
*   **Dependências:** São outros pacotes ou bibliotecas que um programa precisa para funcionar. Se o "Programa A" depende do "Pacote B", o gerenciador de pacotes instalará automaticamente o "Pacote B" para que o "Programa A" possa ser executado.

### Por que ler o resumo antes de instalar?

Você deve ler o resumo para garantir que o pacote é **exatamente o que você procura**.

Muitas vezes, pacotes diferentes possuem nomes semelhantes, mas funções completamente distintas. Ler a descrição evita que você instale a ferramenta errada, evite a instalação de softwares desnecessários (bloatware) ou instale versões obsoletas/experimentais por engano.
```

5. Para sair do Goose:

```bash
exit
```

> Se ocorrer erro de limite da API, siga normalmente. O objetivo principal é interpretar as saídas diretamente no terminal.

#### Encerramento do laboratório

1. Na **instância de aplicações**, saia da sessão SSH:

```bash
exit
```

2. Na **instância de operações**, saia da sessão SSH:

```bash
exit
```

3. No Cloud Shell, desligue as duas instâncias:

```bash
gcloud compute instances stop sysadmin-app-server sysadmin-ops-server --zone=us-central1-c
```

#### Resumo da aula

* Nesta aula, você entendeu o papel dos gerenciadores de pacotes na administração Linux;
* Confirmou que a **instância de aplicações** usa Ubuntu com **APT/DPKG** e que a **instância de operações** usa Oracle Linux com **DNF/RPM**;
* Praticou instalação, consulta, validação e remoção de pacotes com **APT**;
* Usou o **DPKG** para inspecionar pacotes instalados no Ubuntu;
* Praticou instalação, consulta, validação e remoção de pacotes com **DNF**;
* Usou o **RPM** para inspecionar pacotes instalados no Oracle Linux;
* Localizou repositórios e consultou versões, origens e dependências de pacotes;
* Compreendeu quando a compilação de software pode aparecer e por que ela deve ser usada com critério;
* Simulou erros simples de instalação e praticou a leitura das mensagens;
* Usou o **Goose** de forma pontual para revisar erros, comparar ferramentas e reforçar hipóteses de troubleshooting;
* Preparou o laboratório para as próximas aulas, com uma base melhor de gerenciamento de software e investigação de falhas de instalação.
