
# Setup do ambiente, cloud e primeira validação operacional

**Competências da Aula**

* Entender a base de **cloud computing** no contexto da administração de servidores Linux;
* Reconhecer, em nível prático, as diferenças entre **IaaS**, **PaaS** e **SaaS**;
* Compreender o papel do profissional de infraestrutura/cloud na operação de servidores em nuvem;
* Criar e organizar o laboratório inicial na **Google Cloud Platform**;
* Criar a rede base do ambiente com **VPC**, **sub-rede**, **Cloud Router** e **Cloud NAT**;
* Compreender o papel do **IP interno**, **IP externo**, regras de firewall, rotas e acesso SSH;
* Gerar, proteger e utilizar chaves SSH para acesso seguro às instâncias Linux;
* Criar a instância de aplicações do curso no **Compute Engine**;
* Validar IP, rede, hostname, usuário, sistema operacional, rotas, permissões e portas iniciais;
* Realizar a primeira conexão com a instância via **SSH local** e via **Cloud Shell**;
* Criar e acessar uma segunda instância de operações por linha de comando usando o **Cloud Shell** e a **Google Cloud CLI**;
* Compreender o uso da IA como copiloto operacional em atividades de administração Linux;
* Gerar uma chave de API no **Google AI Studio** para uso com modelos Gemini;
* Instalar, configurar e testar o **Goose** na instância de operações;
* Parar as instâncias ao final do laboratório para evitar consumo desnecessário de recursos.

## Projeto da aula

Nesta aula, você vai montar o ambiente inicial do curso na **Google Cloud Platform**, criando a base de rede, acesso e computação necessária para os próximos laboratórios.

O projeto começa com a criação da rede do laboratório, incluindo **VPC**, **sub-rede**, regras básicas de firewall, **Cloud Router** e **Cloud NAT**. Em seguida, você vai gerar e cadastrar uma chave SSH para permitir o acesso seguro às instâncias Linux.

Na parte prática, será criada a instância de aplicações do curso, usada como servidor base para administração Linux, instalação de serviços, troubleshooting, automação e publicação de aplicações. Depois, você também criará uma segunda instância por linha de comando, usando o **Cloud Shell** e a Google Cloud CLI, simulando uma máquina de apoio operacional.

Máquinas do laboratório:

* **Instância de aplicações:** `sysadmin-app-server`
* **Instância de operações:** `sysadmin-ops-server`

Ao final da aula, o ambiente estará pronto com duas instâncias Linux, rede configurada, acesso SSH validado e uma base operacional consistente para as próximas etapas do curso.

## Cloud computing aplicada à administração de servidores

Cloud computing, para quem administra Linux, não é apenas "usar um servidor remoto". Na prática, significa consumir computação, armazenamento e rede sob demanda, por meio de console, API ou automação, sem precisar comprar, instalar e manter o hardware físico. Em um ambiente Cloud computing, a responsabilidade segue o modelo compartilhado: a Cloud protege a infraestrutura da nuvem, e você continua responsável por identidade, rede, workloads e regras de segurança que configurou.

Isso muda o ponto de partida do trabalho. Em vez de começar por instalação física ou virtual local, você começa por **provisionamento**, **rede**, **acesso**, **naming**, **políticas** e **operação contínua**. O Linux continua no centro, mas agora dentro de um contexto de nuvem.

## Modelos IaaS, PaaS e SaaS

### IaaS

**Infrastructure as a Service (IaaS)** entrega computação, armazenamento e rede sob demanda. O provedor mantém a infraestrutura física; você continua responsável por sistema operacional, serviços, aplicações e boa parte da configuração operacional. Esse é o modelo mais importante do curso.

**Exemplos no contexto do curso**:

* Criar uma instância;
* Escolher o sistema operacional;
* Definir IP público;
* Liberar SSH;
* Instalar NGINX;
* Administrar pacotes, usuários e serviços.

### PaaS

**Platform as a Service (PaaS)** entrega uma plataforma pronta para desenvolver e publicar aplicações sem administrar a infraestrutura subjacente diretamente. Nesse modelo, o foco sai do host e vai para a aplicação.

### SaaS

**Software as a Service (SaaS)** entrega uma aplicação pronta ao usuário final, normalmente via navegador ou API, com o menor nível de controle direto sobre infraestrutura.

### Comparando os três modelos

Quanto mais você se aproxima de **IaaS**, maior o controle e maior a responsabilidade operacional. Quanto mais você se aproxima de **SaaS**, menor o controle técnico direto sobre a infraestrutura. Neste curso, o foco está em **IaaS**, porque o objetivo é formar alguém que consiga administrar um servidor Linux real em cloud.

## Introdução à infraestrutura como código

**Infraestrutura como código (IaC)** é a prática de descrever infraestrutura em arquivos versionáveis, em vez de depender só de interface gráfica. Ferramentas como **Terraform** permitem definir recursos de cloud em arquivos declarativos, com mais repetibilidade, consistência e rastreabilidade. Nesta aula, o laboratório continua sendo montado via console para facilitar o entendimento conceitual, mas a mentalidade correta já começa aqui: recursos organizados, nomes consistentes, rede entendida e acesso validado.

### Papel do profissional de infraestrutura/cloud

O profissional de infraestrutura em cloud continua sendo responsável por garantir que o servidor esteja **disponível**, **acessível**, **seguro** e **operável**. O que muda é o escopo: além do sistema operacional, entram computação, identidade, rede virtual, políticas, automação e governança do ambiente. Subir uma instância não basta; é preciso revisar acesso, rota, exposição e documentação mínima do ambiente.

## Google Cloud Platform (GCP)

A Google Cloud Platform será utilizada de forma gratuita para realizar as aulas, mas é possível a sua escolha, outro provedor como a AWS, Azure, entre outros.

O Google Cloud Platform é uma plataforma de computação em nuvem da Google. É uma das principais ofertas de computação em nuvem do mercado e oferece serviços de armazenamento, processamento, análise de dados e gerenciamento de conteúdo.

A plataforma oferece uma variedade de serviços, incluindo hospedagem de sites, armazenamento de dados, execução de aplicativos e infraestrutura de rede.

### Teste gratuito com crédito

A **conta gratuita da GCP** permite que novos usuários testem os serviços do Google Cloud sem custo inicial. Ela oferece **US$ 300 em créditos**, válidos por **90 dias**, que podem ser usados em vários serviços, como máquinas virtuais, armazenamento, redes, bancos de dados e APIs.

Além do crédito inicial, a GCP também possui o **Free Tier**, que são recursos gratuitos com limites mensais. Esses limites permitem continuar usando alguns serviços mesmo depois do fim do teste, desde que o consumo fique dentro da faixa gratuita.

Durante o período de teste, a GCP normalmente pede um cartão ou forma de pagamento para verificação, mas **não cobra automaticamente** enquanto a conta ainda está no modo gratuito.

Quando os créditos acabam ou os 90 dias terminam, os recursos podem ser pausados. Para continuar usando os serviços sem interrupção, é necessário fazer upgrade para uma conta paga.

Em resumo: a conta gratuita da GCP é ideal para **estudar, praticar, testar projetos pequenos e conhecer os serviços da nuvem** antes de começar a pagar.

Durante o curso, o ambiente será organizado em duas funções bem definidas:

* uma **Instância de aplicações**, voltada aos serviços e à aplicação;
* uma **Instância de operações**, criada posteriormente, voltada a acesso administrativo, apoio operacional, troubleshooting e rotinas auxiliares.

### LAB 1.1 - Criar conta gratuita na Google Cloud Platform

Neste **laboratório** vamos aprender como criar uma conta gratuita no Google Cloud Platform.

1. Para começar, acesse o a página da GCP para iniciar o cadastro do nível gratuito, através no link abaixo:

https://cloud.google.com/free

2. Clique no link **Fazer login** ao lado de **Comece a usar sem custo financeiro** para iniciar o cadastro.

![Criar conta gratuita na GCP - ETAPA 1](images/aula1.1.png)

> Caso já esteja logado, clique em **Comece a usar gratuitamente**.

3. Em seguida, informe se endereço de e-mail e clique no botão **Avançar**.

> Caso não possua uma, crie uma conta no GMAIL!

![Criar conta gratuita na GCP- ETAPA 2](images/aula1.2.png)

4. Forneça sua senha e clique no botão **Avançar**.

![Criar conta gratuita na GCP- ETAPA 3](images/aula1.3.png)

5. Nesta primeira etapa, selecione o país e clique no botão **Concordas e Continuar**.

![Criar conta gratuita na GCP- ETAPA 4](images/aula1.4.png)

6. Nesta segunda etapa, clique no link **Adicionar nome e endereço**.

![Criar conta gratuita na GCP- ETAPA 5](images/aula1.5.png)

7. Vamos mudar para o perfil **Pessoa física** através do menu suspenso **Tipo de perfil**. Informe seu **CPF**, **data de nascimento** e clique no botão **Confirmar** para continuar o cadastro.

![Criar conta gratuita na GCP- ETAPA 6](images/aula1.6.png)

8. Em seguida preencha outras informações:

- CEP
- Endereço
- Nº do apto, sala etc.
- Bairro
- Estado (precisa selecionar)
- Cidade

E clique no botão **Salvar**.

![Criar conta gratuita na GCP- ETAPA 7](images/aula1.7.png)

9. O próximo passo é clicar no link **Adicionar forma de pagamento**.

![Criar conta gratuita na GCP- ETAPA 8](images/aula1.8.png)

10. Em seguida clique no link **+** em **Adicionar cartão de crédito ou débito**.

![Criar conta gratuita na GCP- ETAPA 9](images/aula1.9.png)

11. Preencha as informações de seu cartão de crédito ou débito e clique no botão **Salvar cartão**.

![Criar conta gratuita na GCP- ETAPA 10](images/aula1.10.png)

12. Após preencher as informações clique no botão **Comece gratuitamente** para concluir o cadastro.

![Criar conta gratuita na GCP - ETAPA 11](images/aula1.11.png)

13. Ao logar no painel, selecione uma das opções e clique no botão **Avançar**.

![Criar conta gratuita na GCP - ETAPA 12](images/aula1.12.png)

14. Selecione uma das opções e clique no botão **Concluído**.

![Criar conta gratuita na GCP - ETAPA 13](images/aula1.13.png)

15. Como resultado, será mostrado o **Painel de administração da GCP**.

![Painel de administração da GCP](images/aula1.14.png)

## Rede / VPC Network

Na GCP, a principal unidade de rede é a **VPC — Virtual Private Cloud**. Ela funciona como uma rede privada lógica dentro do Google Cloud, onde você conecta recursos como instâncias, clusters GKE, bancos privados e outros serviços.

Uma característica importante: a **VPC é global**, ou seja, ela pode conter sub-redes em várias regiões. Isso é diferente de muitas nuvens onde a rede costuma ser regional.

Exemplo:

```text
VPC: minha-vpc
 ├── Subrede em us-central1
 ├── Subrede em southamerica-east1
 └── Subrede em europe-west1
```

A VPC define o "ambiente de rede" onde os recursos vão se comunicar.

### Subrede / Subnet

A **subrede** é um intervalo de IP dentro de uma VPC. Enquanto a VPC é global, a **subrede é regional**. Cada subrede possui um bloco de endereços IP, como `10.0.1.0/24`, e as instâncias são criadas dentro de uma subrede específica.

Exemplo:

```text
VPC: rede-producao
 └── Subrede: subnet-sp
      Região: southamerica-east1
      CIDR: 10.10.0.0/24
```

Na prática, a subrede determina em qual região a instância vai estar e qual faixa de IP privado ela poderá usar.

### Router / Cloud Router

O **Cloud Router** é um serviço gerenciado da GCP usado para troca dinâmica de rotas, principalmente com **Cloud VPN**, **Cloud Interconnect** e ambientes on-premises. Ele usa **BGP**, que é um protocolo de roteamento dinâmico, para aprender e anunciar rotas entre redes.

Um ponto importante: o Cloud Router não é uma instância roteadora tradicional. Ele é um serviço gerenciado e distribuído. Ele atua no plano de controle, mantendo e propagando informações de rota.

Uso típico:

```text
Datacenter local
      │
   Cloud VPN / Interconnect
      │
 Cloud Router
      │
 VPC da GCP
```

Também é comum criar um **Cloud Router** para configurar **Cloud NAT**.

### NAT / Cloud NAT

O **Cloud NAT** permite que recursos sem IP público, como instâncias privadas, acessem a internet ou outros destinos externos usando tradução de endereços de rede. Ele é útil quando você quer que uma instância baixe pacotes, atualizações ou acesse APIs externas, mas sem expor essa instância diretamente à internet.

Exemplo:

```text
Instância privada sem IP público
      │
   Subrede privada
      │
   Cloud NAT
      │
   Internet
```

> Importante: o Cloud NAT é voltado principalmente para **tráfego de saída**. Ele não permite, por padrão, que alguém da internet inicie conexão diretamente com a instância privada.

### LAB 1.2 – Criar recursos de rede na GCP

Neste **laboratório** você vai criar os seguintes recursos de rede na GCP:

- Rede e sub-rede virtual
- Cloud Router
- Cloud NAT


#### ETAPA 1 - Rede e sub-rede virtual

1. Para começar, clique no **Menu de navegação**.

![Criar Rede e sub-rede virtual na GCP - ETAPA 1](images/aula1.15.png)

2. Em seguida, clique no menu **Rede VPC** e selecione a opção **Redes VPC**.

![Criar Rede e sub-rede virtual na GCP - ETAPA 2](images/aula1.16.png)

3. Como é a primeira vez que estamos acessando os recursos de computação na GCP, sera preciso **Ativar** ao Compute Engine API.

![Criar Rede e sub-rede virtual na GCP - ETAPA 3](images/aula1.17.png)

4. O próximo passo é clicar na opção **Criar rede VPC**.

![Criar Rede e sub-rede virtual na GCP - ETAPA 4](images/aula1.18.png)

5. Na caixa **Nome**, informe o nome `vpc-sysadmin`.

![Criar Rede e sub-rede virtual na GCP - ETAPA 5](images/aula1.19.png)

6. Em **Modo de criação da sub-rede**, deixe selecionado a opção **Automático**.

![Criar Rede e sub-rede virtual na GCP - ETAPA 6](images/aula1.20.png)

7. Role a página e selecione em **Regras de firewall**, as seguintes opções:

- `vpc-sysadmin-allow-icmp`
- `vpc-sysadmin-allow-ssh`

![Criar Rede e sub-rede virtual na GCP - ETAPA 7](images/aula1.21.png)

8. Role a página e deixe selecionado as opções padrão em **Configuração avançada de roteamento dinâmico**. Clique no botão **Criar** para finalizar a criação de rede e sub-rede.

![Criar Rede e sub-rede virtual na GCP - ETAPA 8](images/aula1.22.png)

9. Como resultado, será mostrado a nova rede criada.

![Criar Rede e sub-rede virtual na GCP - ETAPA 9](images/aula1.23.png)

#### ETAPA 2 - Cloud Router

1. Antes de criar o roteador, clique na caixa de **Pesquisa**.

![Criar Cloud Router na GCP - ETAPA 1](images/aula1.24.png)

2. Na caixa, digite e selecione **Cloud Router**.

![Criar Cloud Router na GCP - ETAPA 2](images/aula1.25.png)

3. O próximo passo é clicar na opção **Criar roteador**.

![Criar Cloud Router na GCP - ETAPA 3](images/aula1.26.png)

4. Selecione e preencha as seguintes informações:

- Associada a: `Rede VPC`
- Nome: `router-sysadmin`
- Rede: `vpc-sysadmin`
- Região: `us-central1 (lowa)`

![Criar Cloud Router na GCP - ETAPA 4](images/aula1.27.png)

5. Para finalizar a criação do roteador, role até o final da página e clique no botão **Criar**.

![Criar Cloud Router na GCP - ETAPA 5](images/aula1.28.png)

6. Como resultado, será mostrado o novo roteador criado.

![Criar Cloud Router na GCP - ETAPA 6](images/aula1.29.png)

#### ETAPA 3 - Cloud NAT

1. Antes de criar o NAT, clique na caixa de **Pesquisa**, digite e selecione **Cloud NAT**.

![Criar Cloud NAT na GCP - ETAPA 1](images/aula1.30.png)

2. Em seguida, clique no link **Vamos começar**.

![Criar Cloud NAT na GCP - ETAPA 2](images/aula1.31.png)

3. Na caixa **Nome do gateway**, informe `nat-sysadmin`.

![Criar Cloud NAT na GCP - ETAPA 3](images/aula1.32.png)

4. Role a página para selecionar as seguintes informações:

- Rede: `vpc-sysadmin`
- Região: `us-central1 (lowa)`
- Cloud Router: `router-sysadmin`

![Criar Cloud NAT na GCP - ETAPA 4](images/aula1.33.png)

5. Para finalizar a criação do NAT, role até o final da página e clique no botão **Criar**.

![Criar Cloud NAT na GCP - ETAPA 5](images/aula1.34.png)

6. Como resultado, será mostrado o novo NAT criado.

![Criar Cloud NAT na GCP - ETAPA 6](images/aula1.35.png)

#### Chave SSH

A **chave SSH** é usada para acessar instâncias Linux na GCP de forma segura, sem precisar usar senha.

Ela funciona com um par de chaves:

| Chave             | Função                                                     |
| ----------------- | ---------------------------------------------------------- |
| **Chave pública** | Fica cadastrada na GCP ou na instância                            |
| **Chave privada** | Fica no computador do usuário e não deve ser compartilhada |

Quando o usuário tenta acessar a instância, a GCP verifica se a chave privada combina com a chave pública autorizada. Se combinar, o acesso é liberado.

Na GCP, o acesso por SSH pode ser feito de algumas formas:

* pelo botão **SSH** no Console do Google Cloud;
* pelo comando `gcloud compute ssh`;
* por um terminal usando `ssh`;
* via **IAP**, quando a instância não tem IP público.

O Compute Engine pode criar e gerenciar as chaves automaticamente quando o acesso é feito pelo Console ou pela CLI `gcloud`. Também é possível cadastrar chaves manualmente nos metadados do projeto ou da instância, mas a própria documentação alerta que isso deve ser feito com cuidado, porque uma chave em metadados de projeto pode dar acesso a várias instâncias.

Exemplo simples de acesso por terminal:

```bash
ssh -i caminho/da/chave_privada usuario@IP_EXTERNO_DA_INSTANCIA
```

> Em resumo: **a chave SSH é a credencial que permite conectar com segurança a uma instância Linux na GCP**, garantindo que apenas usuários autorizados consigam acessar a instância.

### LAB 1.3 – Gerar uma chave SSH local para o laboratório

Neste **laboratório** você vai gerar uma chave SSH local, para realizar o acesso as instâncias da GCP de forma segura.

#### ETAPA 1 - Gerar par de chaves SSH

1. Em Linux, macOS ou WSL, crie a pasta `~/.ssh` no seu diretório pessoal, onde normalmente ficam as chaves SSH. O `-p` evita erro se a pasta já existir.
```bash
mkdir -p ~/.ssh
```

2. Em seguida, gere um par de chaves SSH:
```bash
ssh-keygen -t rsa -N "" -b 2048 -C 703-sysadmin -f .ssh/703-sysadmin.key
```

* **`-t rsa`**: Define o algoritmo como **RSA** (o mais comum e compatível).
* **`-N ""`**: Define uma senha (passphrase) vazia.
* **`-b 2048`**: Define o tamanho da chave como 2048 bits (padrão de segurança).
* **`-C "703-sysadmin"`**: É apenas um comentário para identificação.
* **`-f .ssh/703-sysadmin.key`**: Define o caminho e o nome do arquivo.

Isso cria:

* **chave privada**: `~/.ssh/703-sysadmin.key`
* **chave pública**: `~/.ssh/703-sysadmin.key.pub`

3. Defina a permissão da pasta `~/.ssh` para que **só o dono** possa acessar.
```bash
chmod 700 ~/.ssh
```

4. Depois, define permissão da **chave privada** para leitura e escrita **somente pelo dono**. Isso é importante porque chave privada precisa ficar protegida.
```bash
chmod 600 ~/.ssh/703-sysadmin.key
```

5. Em seguida, define permissão da **chave pública** para:

* dono: ler e escrever
* outros: apenas ler

```bash
chmod 644 ~/.ssh/703-sysadmin.key.pub
```

> Isso é normal porque a chave pública pode ser compartilhada.

6. Mostra o conteúdo da **chave pública** no terminal. É esse texto que você normalmente copia para cadastrar em um servidor ou serviço.
```bash
cat ~/.ssh/703-sysadmin.key.pub
```

> COPIE O CONTEÚDO!

7. Para finalizar, mostre o **fingerprint** da chave pública. Serve para conferir e identificar a chave de forma resumida.
```bash
ssh-keygen -lf ~/.ssh/703-sysadmin.key.pub
```

Resultado esperado:
```text
2048 SHA256:rGGMH5uLAgCtypmTrZKeqiHDa6PMPVuOrQt3vcL2qS8 703-sysadmin (RSA
```

#### ETAPA 2 - Cadastrar chave pública SSH na GCP

1. Para começar, clique no **Menu de navegação**, selecione a opção **Compute Engine** e a opção **Metadados**.

![Cadastrar chave pública SSH na GCP- ETAPA 1](images/aula1.36.png)

2. Em seguida clique na guia **Chaves SSH**.

![Cadastrar chave pública SSH na GCP- ETAPA 1](images/aula1.37.png)

3. O próximo passo é clicar na opção **Editar**.

![Cadastrar chave pública SSH na GCP- ETAPA 1](images/aula1.38.png)

4. E depois na opção **+ Adicionar item**.

![Cadastrar chave pública SSH na GCP- ETAPA 1](images/aula1.39.png)

5. Cole na caixa **Chave SSH 1** o conteúdo do arquivo `703-sysadmin.key.pub`. Clique no botão **Salvar** para finalizar.

![Cadastrar chave pública SSH na GCP- ETAPA 1](images/aula1.40.png)

6. Como resultado, será mostrado a chave pública SSH armazenada na GCP.

![Cadastrar chave pública SSH na GCP- ETAPA 1](images/aula1.41.png)

## Instâncias / Compute Engine Instances

As **instâncias** na GCP normalmente são instâncias do **Compute Engine**, embora a documentação também use o termo para bare metal em alguns casos. Uma instância roda na infraestrutura do Google e recebe configurações como tipo de máquina, disco, imagem do sistema operacional, zona, rede, subrede e regras de acesso.

Ao criar uma instância, você escolhe, por exemplo:

```text
Nome: instance-app-01
Zona: southamerica-east1-a
Tipo: e2-medium
VPC: rede-producao
Subrede: subnet-sp
IP interno: 10.10.0.5
IP externo: opcional
```

Se a instância tiver **IP externo**, ela pode acessar e ser acessada pela internet, dependendo das regras de firewall. Se ela tiver apenas **IP interno**, ela se comunica dentro da VPC e pode usar Cloud NAT para sair para a internet.

#### Como tudo se conecta

Uma arquitetura simples ficaria assim:

```text
VPC
 └── Subrede privada
      ├── Instance 1
      ├── Instance 2
      └── Instance 3
            │
         Cloud NAT
            │
        Internet
```

E uma arquitetura híbrida:

```text
Datacenter local
      │
 Cloud VPN ou Interconnect
      │
 Cloud Router
      │
 VPC da GCP
      └── Subredes
           └── Instâncias
```

### LAB 1.4 – Criar a instância Linux na GCP

Neste **laboratório** você vai criar a **Instância de aplicações** do curso.

1. Para começar, clique na opção **Instâncias de VM** ao lado esquerdo da tela.

![Criar a instância Linux na GCP - ETAPA 1](images/aula1.42.png)

2. Em seguida, clique no botão **Criar instância**.

![Criar a instância Linux na GCP - ETAPA 2](images/aula1.43.png)

3. Preencha e selecione as seguintes opções:

- Nome: `sysadmin-app-server`
- Região: `us-central1 (lowa)`
- Zona: `us-central1-c`

![Criar a instância Linux na GCP - ETAPA 3](images/aula1.44.png)

4. Role a página e clique no menu suspendo para escolher o tamanho de CPU e Memoria.

![Criar a instância Linux na GCP - ETAPA 4](images/aula1.45.png)

5. Selecione em **Padrão**, a opção **e2-standard-2**.

![Criar a instância Linux na GCP - ETAPA 5](images/aula1.46.png)

6. O próximo passo é clicar em **SO e armazenamento**, para selecionar o sistema operacional e tamanho do disco.

![Criar a instância Linux na GCP - ETAPA 6](images/aula1.47.png)

7. Em seguida, clique no botão **Alterar**.

![Criar a instância Linux na GCP - ETAPA 7](images/aula1.48.png)

8. Selecione e preencha as seguintes opções.

- Sistema operacional: `Ubuntu`
- Versão: Ubuntu 24.04 LTS`
- Tipo de disco de inicialização: `Disco permanente equilibrado`
- Tamanho (GB): `30`

Clique no botão **Selecionar** para continuar.

![Criar a instância Linux na GCP - ETAPA 8](images/aula1.49.png)

9. O próximo passo é clicar em **Rede**, para selecionar as configurações de rede.

![Criar a instância Linux na GCP - ETAPA 9](images/aula1.50.png)

10. Na área do Firewall, selecione as opções **Permitir o tráfego HTTP** para liberar a porta 80, e **Permitir tráfegos HTTPS** para liberar a porta 443.

![Criar a instância Linux na GCP - ETAPA 10](images/aula1.51.png)

11. Role a página e clique no menu suspenso para selecionar a rede.

![Criar a instância Linux na GCP - ETAPA 11](images/aula1.52.png)

12. Na lista selecione a rede **vpc-sysadmin**.

![Criar a instância Linux na GCP - ETAPA 12](images/aula1.53.png)

13. Selecione a placa de rede **VirtIO** para continuar.

![Criar a instância Linux na GCP - ETAPA 13](images/aula1.54.png)

14. Role a página e clique em **Concluir** para finalizar as configurações de rede.

![Criar a instância Linux na GCP - ETAPA 14](images/aula1.55.png)

15. Para finalizar a criação da instância, clique no botão **Criar** no final da página.

![Criar a instância Linux na GCP - ETAPA 15](images/aula1.56.png)

16. Como resultado, será mostrado a nova instância criada.

![Criar a instância Linux na GCP - ETAPA 16](images/aula1.57.png)

## Acessando a instância via SSH

Você poderá acessar a instância de duas formas:

* **Alternativa 1:** conexão remota via SSH a partir do seu computador;
* **Alternativa 2:** conexão via **Cloud Shell**, usando o terminal disponível no Console do Google Cloud.

#### Alternativa 1 – Conexão remota via SSH

Nesta alternativa, você acessa a instância diretamente a partir do seu computador, usando um terminal local, como Linux, macOS ou WSL no Windows.

Para realizar a conexão manual via SSH, você precisa de:

* IP público da instância;
* Usuário SSH autorizado;
* Chave privada correspondente à chave pública cadastrada na instância ou no projeto.

Antes de conectar, ajuste as permissões da chave privada:

```bash
chmod 600 caminho/da/chave_privada
```

Em seguida, utilize o comando:

```bash
ssh -i caminho/da/chave_privada usuario@IP_PUBLICO_DA_INSTANCIA
```

Essa opção é útil quando você deseja acessar a instância a partir do seu próprio ambiente de trabalho.

#### Alternativa 2 – Conexão via Cloud Shell

Nesta alternativa, você utiliza o **Cloud Shell**, que é um terminal disponível diretamente no Console do Google Cloud.

O Cloud Shell já vem com a ferramenta `gcloud` instalada e autenticada com a sua conta, facilitando o acesso à instância sem a necessidade de configurar o ambiente local.

Para acessar a instância, abra o **Cloud Shell** no Console do Google Cloud e execute:

```bash
gcloud compute ssh NOME_DA_INSTANCIA --zone=ZONA_DA_INSTANCIA
```

Exemplo:

```bash
gcloud compute ssh sysadmin-app-server --zone=us-central1-c
```

Quando o acesso é feito pelo Cloud Shell com `gcloud compute ssh`, o Google Cloud pode criar e gerenciar automaticamente as chaves SSH necessárias para a conexão.

Essa opção é recomendada, pois evita problemas com instalação de ferramentas, configuração de chaves locais ou permissões em seu computador.

> Em resumo, a primeira alternativa simula um acesso remoto tradicional via SSH, enquanto a segunda usa o ambiente integrado do Google Cloud para facilitar a conexão inicial com a instância.

### LAB 1.5 – Primeiro acesso ao servidor

Neste **laboratório**, você vai realizar a primeira conexão com a instância Linux criada no **Google Compute Engine**. Vamos testar a conexão remota via SSH e via Cloud Shell.

#### ETAPA 1 - Conexão remota via SSH

1. Localize o arquivo da sua **chave privada** em seu computador.

2. Abra um terminal local.

3. Se estiver em Linux, macOS ou WSL, ajuste a permissão da chave:
```bash
chmod 400 ~/.ssh/703-sysadmin.key ~/.ssh/703-sysadmin.key.pub
```

4. Alterne para o painel da GCP, e copie o **IP externo da instância**.

![Copiando o IP externo da instância na GCP](images/aula1.58.png)

5. Execute a conexão SSH usando o IP público da instância:
```bash
ssh -i ~/.ssh/703-sysadmin.key 703-sysadmin@IP_PUBLICO_DA_INSTANCIA
```

6. Na primeira conexão, aceite a fingerprint digitando `yes`:
```text
The authenticity of host '34.70.199.128 (34.70.199.128)' can't be established.
ED25519 key fingerprint is SHA256:old40KePPPiYiJ1mdHItiom26V6v+nG4DLqA6pyhe6I.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
```

7. Como resultado final, você esta conectado na instância `sysadmin-app-server`. Execute o comando `ip a` para exibir as informações das interfaces de rede.
```bash
703-sysadmin@sysadmin-app-server:~$ ip a
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute
       valid_lft forever preferred_lft forever
2: ens4: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1460 qdisc mq state UP group default qlen 1000
    link/ether 42:01:0a:80:00:02 brd ff:ff:ff:ff:ff:ff
    altname enp0s4
    inet 10.128.0.2/32 metric 100 scope global dynamic ens4
       valid_lft 1811sec preferred_lft 1811sec
    inet6 fe80::4001:aff:fe80:2/64 scope link
       valid_lft forever preferred_lft forever
```

8. Depois de conectado, execute:
```bash
whoami
id
hostname
hostnamectl
pwd
ip -br addr
ip route
```

**Explicação**:

* **`whoami`**: Exibe o nome do **usuário atual** logado no sistema (ex: `opc`).
* **`id`**: Mostra os detalhes do usuário, como o **UID** (ID do usuário) e os **GIDs** (grupos aos quais ele pertence).
* **`hostname`**: Exibe apenas o **nome da máquina** na rede.
* **`hostnamectl`**: Mostra e permite alterar o nome da máquina, além de exibir detalhes sobre o **sistema operacional e o kernel**.
* **`pwd`**: Mostra o **caminho completo** do diretório onde você está agora (*Print Working Directory*).
* **`ip -br addr`**: Exibe os **endereços de IP** de todas as interfaces de rede de forma resumida e fácil de ler.
* **`ip route`**: Mostra a **tabela de roteamento**, indicando por onde o tráfego de rede sai (útil para ver o *gateway* padrão).

9. Comandos recomendados.
```bash
cat /etc/os-release
uname -r
uptime
sudo -l
ss -lntp
```

**Explicação**:

* Qual sistema exatamente foi provisionado;
* Qual kernel está rodando;
* Há quanto tempo a máquina está de pé;
* Se o usuário tem sudo;
* Quais portas estão em escuta logo no início.

10. Para desconecta da instância, execute o comando `exit`.
```bash
exit
```

#### ETAPA 2 - Conexão via Cloud Shell

1. Para começar, clique no ícone **Ativar o Cloud Shell**.

![Realizar conexão via Cloud Shell na GCP - ETAPA 1](images/aula1.59.png)

2. Em seguida, clique no botão **Continuar**.

![Realizar conexão via Cloud Shell na GCP - ETAPA 2](images/aula1.60.png)

3. O próximo passo é clicar no botão **Verificar**.

![Realizar conexão via Cloud Shell na GCP - ETAPA 3](images/aula1.61.png)

4. E selecione a opção **Ler QR code**.

![Realizar conexão via Cloud Shell na GCP - ETAPA 4](images/aula1.62.png)

5. Siga as instruções para realizar a leitura do **QR code**.

![Realizar conexão via Cloud Shell na GCP - ETAPA 5](images/aula1.63.png)

6. Retorne a primeira guia e clique no link **Atualizar**.

![Realizar conexão via Cloud Shell na GCP - ETAPA 6](images/aula1.64.png)

7. Para finalizar clique no link **Autorizar**.

![Realizar conexão via Cloud Shell na GCP - ETAPA 7](images/aula1.65.png)

8. Ajuste o **Tamanho do texto**, através do link que é uma engrenagem.

![Realizar conexão via Cloud Shell na GCP - ETAPA 8](images/aula1.66.png)

9. Execute o comando necessário para conectar na instância `sysadmin-app-server`.
```bash
gcloud compute ssh sysadmin-app-server --zone=us-central1-c
```

10. Na primeira conexão, aceite a fingerprint digitando `yes`:
```bash
WARNING: The private SSH key file for gcloud does not exist.
WARNING: The public SSH key file for gcloud does not exist.
WARNING: You do not have an SSH key for gcloud.
WARNING: SSH keygen will be executed to generate a key.
This tool needs to create the directory [/home/linuxsystemadministrator/.ssh] before being able to generate SSH keys.

Do you want to continue (Y/n)?  y
```

11. Tecle **ENTER** nos dois prompts para gerar a chave SSH sem senha de proteção, também chamada de *passphrase*.
```bash
Enter passphrase (empty for no passphrase):
Enter same passphrase again:
```

12. Como resultado final, você esta conectado na instância `sysadmin-ops-server`.

![Realizar conexão via Cloud Shell na GCP - ETAPA 9](images/aula1.67.png)

13. Para desconecta da instância, execute o comando `exit`.
```bash
exit
```

## Cloud Shell da GCP e criação de recursos com CLI

O **Cloud Shell da GCP** é um terminal Linux executado diretamente no navegador, dentro do próprio Console do Google Cloud. Ele já vem com a **Google Cloud CLI**, incluindo o comando `gcloud`, além de outras ferramentas úteis para administração, desenvolvimento e automação. Isso permite consultar, criar e gerenciar recursos da nuvem sem instalar nada localmente no início do curso. O Cloud Shell também oferece um diretório home persistente de **5 GB**, o que ajuda a guardar scripts, arquivos de apoio e configurações utilizadas nos laboratórios.

Na prática, usar a **Google Cloud CLI** significa interagir com os mesmos serviços disponíveis no Console do Google Cloud, mas por meio de comandos. Isso é útil para repetir tarefas, padronizar procedimentos e começar a pensar desde cedo em automação e infraestrutura como código. Com a CLI, é possível gerenciar instâncias do Compute Engine, redes, discos, buckets, permissões e diversos outros serviços da GCP. Cloud][2])

### LAB 1.6 – Gerenciar instâncias através do Cloud Shell

Neste **laboratório** você vai usar o **Cloud Shell** para criar a nova instância `sysadmin-ops-server`.

1. A partir do Cloud Shell, execute o seguinte comando:
```bash
gcloud compute instances create sysadmin-ops-server \
  --zone=us-central1-c \
  --machine-type=e2-standard-2 \
  --subnet=vpc-sysadmin \
  --image-project=oracle-linux-cloud \
  --image-family=oracle-linux-9 \
  --boot-disk-size=30GB \
  --boot-disk-type=pd-balanced
```

Resultado esperado:
```text
Created [https://www.googleapis.com/compute/v1/projects/project-5d2e7f05-d40e-4163-ac9/zones/us-central1-c/instances/sysadmin-ops-server].
WARNING: Some requests generated warnings:
 - Disk size: '30 GB' is larger than image size: '20 GB'. You might need to resize the root repartition manually if the operating system does not support automatic resizing. See https://cloud.google.com/compute/docs/disks/add-persistent-disk#resize_pd for details.

NAME: sysadmin-ops-server
ZONE: us-central1-c
MACHINE_TYPE: e2-standard-2
PREEMPTIBLE:
INTERNAL_IP: 10.128.0.3
EXTERNAL_IP: 35.188.30.72
STATUS: RUNNING
```

> A instância foi criada com sucesso. O aviso sobre o disco informa apenas que o disco configurado possui 30 GB, enquanto a imagem base possui 20 GB. Caso o sistema operacional não expanda o disco automaticamente, o redimensionamento poderá ser feito manualmente depois.

**Explicação dos Parâmetros Utilizados**:

- `gcloud compute instances create` é usado para criar uma nova instância de máquina virtual no **Compute Engine**.
- O nome `sysadmin-ops-server` identifica a instância que será criada. Esse será o nome da instância dentro do projeto.
- `--zone=us-central1-c` define em qual zona da GCP a instância será criada. A zona faz parte de uma região e influencia onde fisicamente a instância ficará hospedada.
- `--machine-type=e2-standard-2` define o tipo da máquina. Nesse caso, a instância será criada com uma configuração da família E2, com 2 vCPUs e 8 GB de memória.
- `--subnet=vpc-sysadmin` informa em qual sub-rede a instância será conectada. É por essa sub-rede que a instância receberá seu endereço IP interno e se comunicará com outros recursos da rede.
- `--image-project=oracle-linux-cloud` indica o projeto público da GCP onde está armazenada a imagem do sistema operacional.
- `--image-family=oracle-linux-9` informa que a instância deve usar uma imagem da família **Oracle Linux 9**. Assim, a GCP seleciona uma imagem atual dessa família automaticamente.
- `--boot-disk-size=30GB` define o tamanho do disco de inicialização da instância.
- `--boot-disk-type=pd-balanced` define o tipo do disco. Nesse caso, será usado um disco balanceado, com boa relação entre custo e desempenho.

> Em resumo, esse comando cria uma instância chamada `sysadmin-ops-server`, na zona `us-central1-c`, usando Oracle Linux 9, conectada à sub-rede `vpc-sysadmin` e com um disco de inicialização de 30 GB.

2. Para acessar a instância pelo Cloud Shell, execute o seguinte comando:
```bash
gcloud compute ssh sysadmin-ops-server --zone=us-central1-c
```

3. Depois de conectado, execute:
```bash
whoami
id
hostname
hostnamectl
pwd
ip -br addr
ip route
```

4. Dentro da instância, dá para conferir o tamanho do disco com:
```bash
lsblk
```

Resultado esperado:
```text
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   30G  0 disk
├─sda1   8:1    0  200M  0 part /boot/efi
└─sda2   8:2    0 29.8G  0 part /
```

5. Para desconecta da instância, execute o comando `exit`.
```bash
exit
```

## Introdução à Inteligência Artificial em administração de sistemas

A partir desta aula, a IA passa a fazer parte do curso como **ferramenta de apoio ao raciocínio técnico**.

Ela não substitui:

* leitura de saída;
* coleta de evidências;
* validação de hipóteses;
* entendimento dos comandos;
* responsabilidade do administrador sobre o ambiente.

O papel dela aqui é ajudar você a:

* entender melhor um comando;
* interpretar uma saída;
* organizar uma investigação;
* revisar uma linha de raciocínio;
* sugerir formas mais claras de consultar dados;
* apoiar tarefas de troubleshooting e automação.

Em resumo: a IA entra como **copiloto operacional**.

### Agentes de IA no contexto operacional

Existem diferentes tipos de agentes de IA. Alguns são mais voltados para programação, outros para automação pessoal, atendimento, produtividade ou operação em terminal.

Ferramentas como **Claude Code**, **Codex CLI** e **Gemini CLI** são exemplos de agentes voltados ao uso técnico, com foco em terminal, código, arquivos, comandos e automação de tarefas. Claude Code roda em terminal e pode ler código, editar arquivos e executar comandos; Codex CLI também é um agente de código que roda localmente no terminal; e Gemini CLI leva os modelos Gemini para a linha de comando.

Já o **Goose** tem uma proposta diferente: ele atua mais como um assistente pessoal multi-canal, integrado a ambientes como WhatsApp, Telegram e outros aplicativos de conversa, com foco em tarefas como e-mails, agenda, mensagens e fluxos pessoais.

Essa diferença é importante: um agente pode ser excelente para produtividade pessoal, mas não necessariamente ser o mais adequado para um curso em que trabalhamos **100% no terminal**, analisando comandos, saídas, arquivos de configuração, serviços Linux e conectividade.

### Goose como copiloto operacional

Neste curso, o agente principal será o **Goose**.

O **Goose** é um agente de IA open source que pode rodar na máquina do usuário e oferece interface por **CLI**, além de desktop app e API. Ele é adequado para fluxos de trabalho em terminal, automação, análise de arquivos, investigação técnica e apoio a tarefas operacionais.

No contexto deste curso, o Goose será usado como copiloto operacional da **instância de operações**, principalmente porque o ambiente foi desenhado para ser trabalhado pela linha de comando.

Na prática, você vai usar o Goose para:

* explicar comandos Linux;
* interpretar saídas do terminal;
* revisar pipelines;
* apoiar troubleshooting;
* sugerir hipóteses de investigação;
* organizar comandos antes da execução;
* ajudar na leitura de logs e arquivos de configuração;
* apoiar tarefas de automação.

#### Por que Goose em vez de Goose neste curso?

O **Goose** é uma ferramenta relevante e será citado como exemplo de agente de IA, mas o foco do curso será o **Goose** porque o objetivo aqui é formar uma rotina de administração Linux baseada em terminal.

Como o curso trabalha com **SSH**, **Cloud Shell**, **comandos Linux**, **serviços**, **logs**, **rede**, **scripts** e **troubleshooting**, faz mais sentido usar um agente voltado ao ambiente operacional de linha de comando.

Em outras palavras:

* o **Goose** é mais adequado como assistente pessoal e multi-canal;
* o **Goose** é mais adequado para este curso por estar mais próximo do fluxo real de um sysadmin trabalhando no terminal.

> Em resumo: neste curso, a IA não entra como atalho para evitar o aprendizado. Ela entra como apoio para pensar melhor, investigar com mais clareza e operar Linux com mais consciência técnica.

## O "Cérebro" por trás do Copiloto: Google AI Studio

Para que o **Goose** funcione na instância de operações sem consumir recursos excessivos de CPU e memória, utilizaremos uma arquitetura baseada em **API externa**.

Isso significa que o Goose será executado no ambiente como **agente operacional em terminal**, mas o processamento pesado da inteligência artificial será feito fora da instância, nos servidores do provedor do modelo.

Neste curso, conectaremos o Goose ao **Google AI Studio**, utilizando a **Gemini API**. O Google AI Studio permite gerar uma chave de API e acessar modelos Gemini para uso em aplicações, scripts e ferramentas integradas ao terminal.

É importante entender essa separação:

* **Goose**: agente utilizado no terminal para interagir com arquivos, comandos, saídas e tarefas operacionais;
* **Google AI Studio / Gemini API**: serviço externo que fornece o modelo de inteligência artificial;
* **Instância de operações**: ambiente onde executamos os comandos e usa o Goose como apoio técnico.

#### Vantagens para este curso

* **Leveza:** a instância de operações não precisa executar um modelo de IA localmente;
* **Melhor desempenho:** o processamento pesado ocorre fora da instância;
* **Ambiente mais realista:** o Sysadmin trabalha com IA integrada ao terminal, como apoio à rotina de administração Linux;
* **Baixo custo para estudo:** o uso via API pode ser controlado e acompanhado pelo Sysadmin;
* **Foco operacional:** o Goose se encaixa melhor no curso por trabalhar diretamente no fluxo de linha de comando.

Em resumo: neste curso, o **Goose será o copiloto operacional**, enquanto o **Google AI Studio/Gemini API será o provedor do modelo de IA**. Essa arquitetura mantém a instância leve e permite que o Sysadmin use IA diretamente no terminal, sem transformar a aula em um laboratório de execução de modelos locais.

### LAB 1.7 - Obtendo sua API Key no Google AI Studio

Neste **laboratório**, você vai gerar a credencial necessária para que o Goose funcione. Sem esta chave, a ferramenta é apenas um terminal vazio; com ela, ela se torna um consultor técnico especializado.

1. Acesso ao Portal

Acesse o portal de desenvolvedores do Google:
**[https://aistudio.google.com/](https://aistudio.google.com/)**

![Obtendo sua API Key no Google AI Studio - ETAPA 1](images/api-key1.png)

> Use sua conta Google (Gmail) padrão. Se for o seu primeiro acesso, você precisará aceitar os termos de serviço.

2. Localizando o Gerenciador de Chaves

No menu lateral esquerdo, clique na opção **Get API key**.

![Obtendo sua API Key no Google AI Studio - ETAPA 2](images/api-key2.png)

3. Criando a Credencial

Agora, você verá uma lista de projetos (ou ela estará vazia). Clique no botão **Criar chave de API**.

![Obtendo sua API Key no Google AI Studio - ETAPA 3](images/api-key3.png)

Informe `sysadmin-key` no nome da chave e selecione o projeto **My First Project**. Clique no botão **Criar chave** para continuar.

![Obtendo sua API Key no Google AI Studio - ETAPA 4](images/api-key4.png)

 Clique no botão **Copiar chave** para finalizar.

![Obtendo sua API Key no Google AI Studio - ETAPA 5](images/api-key5.png)

> Cole a chave em um bloco de notas. Em breve vamos utilizar essa chave!

#### Regras de Segurança e Uso

* **Não compartilhe:** Esta chave é pessoal. Se alguém tiver acesso a ela, poderá usar sua cota de processamento.
* **Custo Zero:** No plano "Free of charge", você tem direito a uma quantidade generosa de requisições por minuto, o que é mais do que suficiente para todas as atividades deste curso.
* **Validade:** A chave não expira, mas se você a perder, basta voltar ao site e gerar uma nova (Create API key).

### LAB 1.8 – Instalar e testar o Goose na instância de operações

Neste **laboratório**, você vai instalar o **Goose** na instância `sysadmin-ops-server`, que será usada como instância de operações do curso.

O Goose será utilizado como **copiloto operacional em terminal**, ajudando na explicação de comandos, interpretação de saídas, revisão de pipelines e apoio em tarefas de troubleshooting.

> Neste curso, o Goose será executado dentro da instância de operações, mas o processamento de IA será feito por um provedor externo, como a Gemini API, configurada a partir de uma chave do Google AI Studio.

#### ETAPA 1 – Acessar a instância de operações

1. Acesse novamente a instância `sysadmin-ops-server` pelo Cloud Shell:
```bash
gcloud compute ssh sysadmin-ops-server --zone=us-central1-c
````

#### ETAPA 2 – Atualizar pacotes e instalar dependências

1. Atualize os metadados dos repositórios:
```bash
sudo dnf makecache
```

2. Instale os pacotes necessários para baixar e extrair o instalador do Goose:
```bash
sudo dnf install -y curl bzip2 tar ca-certificates
```

> Esses pacotes serão usados para fazer o download do instalador, validar certificados HTTPS e extrair os arquivos baixados.

#### ETAPA 3 – Instalar e Configurar o Goose

1. Execute o instalador oficial do Goose CLI:
```bash
curl -fsSL https://github.com/aaif-goose/goose/releases/download/stable/download_cli.sh | bash
```

2. Configurar o provedor de IA

Selecione a opção **Configure Providers** e tecle **ENTER**, para configurar qual modelo de IA o Goose vai utilizar.

```text
Configuring goose


This will update your existing config files
  if you prefer, you can edit them directly at /home/linuxsystemadministrator/.config/goose

┌   goose-configure
│
◆  What would you like to configure?
│  ● Configure Providers (Change provider or update credentials)
│  ○ Custom Providers
│  ○ Add Extension
│  ○ Toggle Extensions
│  ○ Remove Extension
│  ○ goose settings
└  
```

Na lista selecione a opção **Google Gemini**, acessado por meio de uma chave de API gerada no **Google AI Studio**.

```text
│  ○ Gemini (Sign in with your Google account to use Gemini models — no API key needed)
│  ○ Gemini CLI
│  ○ GitHub Copilot
│  ○ GitHub Copilot CLI (ACP)
│  ● Google Gemini (API Key)
│  ○ Groq (d)
│  ○ Inception
│  ○ Kimi Code
│  ○ LM Studio
│  ○ LiteLLM
│  ○ Llama Swap
│  ○ Local Inference
│  ○ MiniMax
```

Quando solicitado, cole a sua chave de API do **Google AI Studio** e tecle **ENTER**.

```text
◆  Provider Google Gemini (API Key) requires GOOGLE_API_KEY, please enter a value
│  ▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪▪
└  
```

Como estamos começando a usar o Goose, selecione **No** e tecle **ENTER**.

```text
◆  Would you like to configure advanced settings?
│  ○ Yes  / ● No
└  
```

3. Informar o modelo Gemini que será utilizado

Na lista, selecione a opção **Search all models...** e tecle **ENTER** para continuar.

```text
◆  Select a model:
│  ● Search all models...
│  ○ gemini-3-pro-preview
│  ○ gemini-2.5-pro (Recommended)
│  ○ gemini-2.5-flash
│  ○ gemini-2.5-flash-lite
│  ○ gemini-2.0-flash
│  ○ gemini-2.0-flash-lite
│  ○ Enter a model not listed...
└  
```

Digite o nome do modelo `gemma` e tecle **ENTER** para pesquisar.
```text
●  🔍 15 models available. Type to filter.
│  
◆  Filtering models, press Enter to search
│  gemma
└  
```

Selecione na lista o modelo **gemma-4-31b-it** e tecle **ENTER** para finalizar.
Texto
```text
◆  Select a model:
│  ○ Start a new search...
│  ○ gemma-4-26b-a4b-it
│  ● gemma-4-31b-it
│  ○ gemma-3-27b-it
└
```

Resultado esperado:
```text
◓  Checking your configuration...                                                                                                                                         └  Configuration saved successfully to /home/linuxsystemadministrator/.config/goose/config.yaml
```

#### ETAPA 4 – Iniciar uma sessão com o Goose

1. Inicie uma sessão interativa:
```bash
goose session
````

2. Quando pedir para você enviar metadados anônimos (como versão do sistema e quantos comandos foram usados) para os desenvolvedores, selecione a opção **No** e tecle **ENTER** para continuar.
```bash
◆  Share anonymous usage data to help improve goose?
│  ○ Yes  / ● No
└  
```

3. Quando o prompt do Goose aparecer, faça um primeiro teste simples:
```text
"Quem é você, em que diretório estamos e qual é o uptime deste servidor?
```

Exemplo:
```bash
__( O)>  ● new session · google gemini-2.5-flash
\____)    20260429_2 · /home/linuxsystemadministrator
 L L     goose is ready
╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌ 0% 0/1.0M
🪿 "Quem é você, em que diretório estamos e qual é o uptime deste servidor?"
```

Resultado esperado:
```text
I am Goose, a general-purpose AI agent created by AAIF (Agentic AI Foundation). I am currently in the `/home/linuxsystemadministrator` directory.

To get the server's uptime, I need to run a shell command.

  ────────────────────────────────────────
  ▸ shell
    command: uptime

     12:17:51 up 43 min,  1 user,  load average: 0.00, 0.00, 0.02
Eu sou Goose, um agente de IA de propósito geral criado pela AAIF (Agentic AI Foundation). Atualmente estou no diretório `/home/linuxsystemadministrator`.

O uptime deste servidor é de 43 minutos. A hora atual é 12:17:51.
  ⏱ 5.07s
  ╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌ 0% 3k/1.0M
```

4. Peça ao Goose para explicar a saída de um comando:
```text
"Mostre o uptime e resuma o load average em uma frase curta."
```

Resultado esperado:
```text
12:21:47 up 47 min,  1 user,  load average: 0.00, 0.00, 0.00
O uptime é de 47 minutos. A média de carga do sistema está extremamente baixa, indicando que o servidor está ocioso.
```

5. Para sair da sessão interativa do Goose, use o comando `exit`
```bash
exit
```

> O Goose roda localmente como agente de terminal, mas utiliza um modelo externo via API para gerar as respostas.

6. Para desconectar da instância, execute o comando `exit`.
```bash
exit
```

7. Para encerrar o laboratório, feche o **Cloud Shell**.

![Fechando o Cloud Shell na GCP](images/aula1.68.png)

#### Parando as instâncias na GCP

1. Antes de parar, selecione as duas instâncias.

![Parando as instâncias na GCP - ETAPA 1](images/aula1.69.png)

2. Em seguida, clique no botão **Parar**.

![Parando as instâncias na GCP - ETAPA 2](images/aula1.70.png)

3. Confirme através do botão **Interromper**.

![Parando as instâncias na GCP - ETAPA 2](images/aula1.71.png)

#### Resumo da aula

* Nesta aula, você montou o ambiente inicial do curso na **Google Cloud Platform**;
* Revisou os conceitos de **cloud computing**, **IaaS**, **PaaS** e **SaaS**;
* Configurou a rede base com **VPC**, **sub-rede**, **Cloud Router**, **Cloud NAT** e regras de firewall;
* Gerou e cadastrou uma chave SSH para acesso seguro às instâncias Linux;
* Criou e acessou a instância de aplicações `sysadmin-app-server` via **SSH local** e **Cloud Shell**;
* Usou o **Cloud Shell** e o comando `gcloud` para criar a instância de operações `sysadmin-ops-server`;
* Validou informações básicas das instâncias, como usuário, hostname, sistema operacional, rede, rotas, disco e permissões;
* Gerou uma chave de API no **Google AI Studio** para integração com modelos Gemini;
* Instalou, configurou e testou o **Goose* como copiloto operacional na instância de operações;
* Interrompeu as instâncias ao final do laboratório para evitar consumo desnecessário de recursos.
