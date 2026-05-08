
# Linux System Administrator

## Dados sobre o curso

* **Código do curso:** 703
* **Título:** Linux System Administrator

### Carga Horária

| Modalidade | Carga Horária |
| :--------: | :-----------: |
| Presencial |      40h      |
| Live Class |      40h      |

## Objetivo do Curso

Capacitar o aluno para atuar como **Linux System Administrator em ambiente real de cloud**, desenvolvendo competências práticas de administração, operação, automação, diagnóstico e manutenção de servidores Linux.

Ao longo do curso, o aluno constrói e administra um ambiente Linux na **Google Cloud Platform (GCP)**, composto por uma **instância de aplicações** e uma **instância de operações e apoio administrativo**. Esse ambiente é criado de forma progressiva, desde a preparação da rede com **VPC**, sub-rede, regras de firewall, **Cloud Router** e **Cloud NAT**, até a configuração de acesso seguro via SSH, instalação de serviços, publicação de aplicação, monitoramento, backup, troubleshooting e remoção dos recursos ao final do laboratório.

A formação percorre as principais rotinas de um administrador Linux: uso seguro do terminal, manipulação de arquivos e textos, editores, gerenciamento de pacotes em distribuições Debian-like e Red Hat-like, administração de usuários e permissões, configuração de serviços com **systemd**, análise de processos, investigação de logs, conectividade de rede, armazenamento, automação com Bash, agendamento com cron, hardening básico e publicação de uma aplicação simples com **NGINX**.

O curso também incorpora o uso de **IA como copiloto operacional**, sem tratar a IA como substituta do conhecimento técnico. O **Goose** será utilizado preferencialmente na **instância de operações** para apoiar interpretação de erros, análise de logs, revisão de comandos, geração e validação de scripts, organização de hipóteses e troubleshooting de falhas provocadas em laboratório.

A arquitetura de IA utilizada no curso combina o **Goose**, executado no ambiente operacional do aluno, com modelos externos acessados via API, como a **Gemini API**, por meio de uma chave criada no **Google AI Studio**. O aluno aprende a consultar a IA de forma crítica, validar respostas, testar hipóteses e avaliar riscos antes de aplicar qualquer comando em um servidor.

## Pré-Requisitos do aluno

* É necessário que o aluno possua computador com acesso à internet;
* Conta ativa na **Google Cloud Platform**, preferencialmente utilizando o teste gratuito ou recursos do Free Tier;
* Conhecimentos básicos de utilização do computador e navegadores de internet;
* Conhecimentos básicos de terminal são desejáveis, mas não obrigatórios;
* Acesso ao **Console da Google Cloud** pelo navegador;
* Acesso ao **Google Cloud Shell**, que fornece um terminal Linux diretamente no navegador, já integrado ao ambiente da Google Cloud;
* Acesso ao **Google AI Studio** para geração da chave de API utilizada na configuração do Goose;
* Em cenários com restrição de instalação local, o curso poderá ser executado com apoio do **Google Cloud Shell**, que fornece terminal Linux acessível via navegador e armazenamento persistente de 5 GB no diretório `$HOME`.

## Pré-Requisitos adicionais in Company

* Sala equipada com projetor, quadro branco ou flipchart;
* Acesso à internet por banda larga;
* Rede com liberação para acesso ao **Console da Google Cloud Platform**;
* Liberação para uso de navegador e acesso aos ambientes de laboratório em cloud;
* Liberação de acesso ao **Google Cloud Shell**;
* Liberação para acesso ao **Google AI Studio**, quando a geração da chave de API for feita durante o curso;
* Caso exista proxy, firewall corporativo ou bloqueios de navegação, a 4Linux deverá ser informada previamente;
* Liberação de acesso aos recursos necessários ao laboratório, incluindo Compute Engine, VPC Network, Cloud Router, Cloud NAT, regras de firewall, SSH e Google Cloud CLI.

## Após o curso você estará apto a

* Criar, organizar, operar e remover recursos básicos de laboratório na **Google Cloud Platform**;
* Criar e administrar instâncias Linux no **Compute Engine**;
* Estruturar uma rede base com **VPC**, sub-rede, regras de firewall, **Cloud Router** e **Cloud NAT**;
* Trabalhar com um ambiente composto por **instância de aplicações** e **instância de operações**;
* Acessar servidores Linux com segurança usando SSH, chaves criptográficas, Cloud Shell e Google Cloud CLI;
* Operar o Linux pela linha de comando com mais segurança e produtividade;
* Navegar, organizar, mover, remover, pesquisar e inspecionar arquivos e diretórios;
* Consultar documentação local, ajuda de comandos e páginas de manual;
* Tratar saídas de terminal com redirecionamentos, pipes, filtros e ferramentas de manipulação de texto;
* Editar arquivos de configuração com **nano** e **vim**, aplicando boas práticas de edição segura;
* Ajustar o ambiente de shell com variáveis, aliases, funções simples, prompt e arquivos como `~/.bashrc`;
* Instalar, consultar, atualizar e remover pacotes com **APT**, **DNF**, **DPKG** e **RPM**;
* Administrar usuários, grupos, senhas, sessões, permissões tradicionais, permissões especiais, ACLs, atributos de arquivo e sudo;
* Configurar acesso SSH por chave entre servidores e aplicar hardening básico sem perder conectividade;
* Gerenciar serviços com **systemd**, incluindo criação, validação, habilitação, reinício, diagnóstico e override de units;
* Relacionar serviços, processos, portas e consumo de recursos do sistema;
* Monitorar processos, CPU, memória, carga, prioridade e sessões de execução;
* Investigar falhas operacionais usando `/proc`, `journalctl`, logs em `/var/log`, `dmesg`, `rsyslog` e `logrotate`;
* Montar uma linha do tempo simples de incidente a partir de múltiplas fontes de evidência;
* Validar conectividade de rede, rotas, portas, resolução de nomes, comunicação entre hosts e acesso remoto;
* Transferir arquivos entre servidores com `scp` e `sftp`;
* Gerenciar discos, partições, sistemas de arquivos, pontos de montagem, `/etc/fstab`, swapfile e área de backup;
* Criar scripts Bash para tarefas administrativas, validações, backup e automação operacional;
* Implementar rotinas de backup com `tar`, `sha256sum`, `flock`, `cron`, `scp` e/ou `rsync`;
* Instalar, configurar e validar o **NGINX** como frontend de uma aplicação simples;
* Publicar a aplicação `app703` por proxy reverso e validar seu funcionamento localmente e a partir da instância de operações;
* Aplicar um checklist básico de hardening e prontidão operacional;
* Executar troubleshooting de falhas simuladas envolvendo serviço, porta, processo, log, rede, storage, backup e acesso remoto;
* Utilizar o **Goose** na **instância de operações** como apoio à análise de erros, logs, comandos, scripts e hipóteses técnicas;
* Integrar o Goose a um provedor externo de IA, como a **Gemini API**, usando chave criada no **Google AI Studio**;
* Trabalhar com IA de forma crítica, validando respostas, testando hipóteses e evitando copiar comandos sem entender impacto e risco.

## Diferenciais do curso

* Curso orientado a **operação real de servidores Linux em cloud**, e não apenas a comandos isolados;
* Projeto prático e progressivo do início ao fim, com criação, operação, diagnóstico, hardening e remoção do ambiente;
* Laboratório na **Google Cloud Platform**, aproximando o aluno de cenários atuais de infraestrutura e cloud computing;
* Ambiente estruturado com **duas instâncias Linux**: uma de aplicações e outra de operações e apoio administrativo;
* Uso prático de **VPC**, sub-rede, firewall, Cloud Router, Cloud NAT, Compute Engine, Cloud Shell e Google Cloud CLI;
* Compatibilidade com cenários em que o aluno tenha apenas navegador disponível, por meio do **Google Cloud Shell**;
* Prática com distribuições de famílias diferentes, usando ferramentas Debian-like e Red Hat-like, como **APT**, **DNF**, **DPKG** e **RPM**;
* Cobertura das rotinas essenciais de administração Linux: terminal, arquivos, pacotes, usuários, permissões, sudo, SSH, systemd, processos, logs, rede, storage, backup e automação;
* Publicação de serviço real com **NGINX** e aplicação simples, conectando administração Linux com operação de aplicações;
* Uso de falhas provocadas e capstone final para desenvolver raciocínio técnico, investigação e resolução de problemas;
* Uso do **Goose** como copiloto operacional e de troubleshooting na **instância de operações**;
* Integração com **Google AI Studio** e **Gemini API** para uso de IA via API em atividades práticas de laboratório;
* Método explícito para uso responsável da IA: observar o problema, coletar evidências, consultar a IA, validar a resposta e testar a solução;
* Ênfase em postura crítica diante da IA, evitando dependência cega, cópia automática de comandos e decisões sem validação técnica;
* Foco em prática, diagnóstico e tomada de decisão operacional, com teoria aplicada ao contexto de servidor;
* Continuidade natural para o curso 704, evoluindo da administração de servidores Linux para cenários mais amplos de redes e serviços integrados.

## Tecnologias e Versões

| Tecnologia              | Versão / Papel no curso                                |
| :---------------------- | :----------------------------------------------------- |
| Google Cloud Platform   | Ambiente cloud do laboratório                          |
| Google Cloud Free Trial | Créditos e recursos gratuitos conforme elegibilidade   |
| Compute Engine          | Criação das instâncias do laboratório                  |
| VPC Network             | Rede base do ambiente                                  |
| Cloud Router            | Roteamento gerenciado                                  |
| Cloud NAT               | Saída para internet para recursos sem exposição direta |
| Google Cloud Shell      | Terminal web via Console da Google Cloud               |
| Google Cloud CLI        | Administração de recursos via linha de comando         |
| Ubuntu Server           | 24.04 LTS                                              |
| Oracle Linux            | 9                                                      |
| NGINX                   | Versão estável da distribuição                         |
| Python                  | 3.x                                                    |
| MariaDB ou SQLite       | Conforme laboratório                                   |
| OpenSSH                 | Versão estável da distribuição                         |
| Bash                    | Shell padrão da distribuição                           |
| Goose                   | Copiloto operacional em terminal                       |
| Google AI Studio        | Geração da chave de API                                |
| Gemini API              | Provedor externo de modelo de IA                       |

As referências atualizadas de plataforma para esta proposta utilizam **Google Cloud Platform**, **Ubuntu 24.04 LTS**, **Oracle Linux 9**, **Google Cloud Shell**, **Goose** e **Gemini API**. O teste gratuito da Google Cloud oferece créditos iniciais de **US$ 300 válidos por 90 dias**, além de recursos gratuitos sujeitos aos limites mensais do Free Tier.

## Conteúdo Programático

### Projeto Integrador do Curso

**Projeto: Ambiente Linux em Produção na Cloud**

Ao longo do curso, o aluno irá:

* criar e administrar uma **instância de aplicações** na GCP;
* criar e administrar uma **instância de operações e apoio administrativo** na GCP;
* configurar rede base com VPC, sub-rede, firewall, Cloud Router e Cloud NAT;
* configurar acesso seguro via SSH;
* instalar e manter serviços reais;
* publicar uma aplicação simples com NGINX;
* automatizar tarefas administrativas;
* configurar backup e armazenamento;
* monitorar logs, processos e recursos;
* diagnosticar e corrigir falhas operacionais;
* utilizar **Goose** na **instância de operações** como apoio ao troubleshooting e à tomada de decisão técnica.

### Aula 01 - Setup do ambiente, cloud e primeira validação operacional

#### Conteúdo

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

### Aula 02 - Operação prática do Linux

#### Conteúdo

* Operar o Linux com mais segurança pela linha de comando;
* Acessar a **instância de operações** e validar usuário, hostname, shell e ambiente da sessão;
* Compreender o papel da **instância de aplicações** e da **instância de operações** na topologia do curso;
* Identificar comandos internos, externos, aliases, variáveis de ambiente e uso do `PATH`;
* Navegar pela estrutura básica do sistema de arquivos Linux;
* Trabalhar com caminhos absolutos, relativos e atalhos como `.`, `..`, `~` e `-`;
* Usar histórico, atalhos de terminal, autocompletar, curingas e variações do `ls`;
* Criar, organizar, mover, remover e inspecionar arquivos e diretórios;
* Organizar a estrutura inicial do ambiente.

### Aula 03 - Pesquisa, leitura e tratamento de texto no terminal

#### Conteúdo

* Consultar ajuda local e documentação com `help`, `man`, `whatis`, `apropos` e comandos relacionados;
* Ler, pesquisar e acompanhar arquivos de texto com comandos como `cat`, `head`, `tail`, `less`, `grep`, `find` e `locate`;
* Criar e comparar links simbólicos e hard links;
* Usar redirecionamentos, pipes e filtros para tratar saídas do terminal;
* Manipular texto com comandos como `cut`, `awk`, `sort`, `uniq`, `tr`, `xargs`, `tee` e `dd`;
* Testar comandos sequenciais, códigos de retorno e monitoramento simples com `watch`;
* Usar o **Goose** de forma objetiva, opcional e controlada como apoio para revisar conceitos importantes;
* Preparar a base prática para troubleshooting, automação e administração Linux nas próximas aulas.

### Aula 04 - Editores de texto, shell e ambiente operacional

#### Conteúdo

* Editar arquivos com mais segurança usando **nano** e **vim**;
* Compreender o uso básico do `vim`, seus modos de operação, comandos de navegação, edição, busca, salvamento e saída;
* Criar uma configuração inicial do editor com `~/.vimrc`;
* Comparar versões de arquivos com `diff -u` e conhecer o uso do `vimdiff`;
* Aplicar boas práticas de edição segura em arquivos de configuração;
* Entender variáveis básicas do shell, variáveis locais, variáveis exportadas e o uso de `export` e `unset`;
* Ajustar o ambiente de trabalho com aliases, função simples, prompt e arquivos como `~/.bashrc`;
* Personalizar o terminal de forma simples, produtiva e legível;
* Usar o **Goose** de forma objetiva, opcional e controlada para revisar sintaxe, comandos, aliases, prompt e arquivos de configuração.

### Aula 05 - Gerenciamento de pacotes e software

#### Conteúdo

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

### Aula 06 - Usuários, permissões e acesso seguro

#### Conteúdo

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

### Aula 07 - Serviços e systemd

#### Conteúdo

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

### Aula 08 - Processos, recursos e troubleshooting operacional

#### Conteúdo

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

### Aula 09 - Logs e diagnóstico avançado

#### Conteúdo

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

### Aula 10 - Rede e acesso remoto

#### Conteúdo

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

### Aula 11 - Armazenamento e sistema de arquivos

#### Conteúdo

* Entender a relação entre disco, partição, sistema de arquivos e ponto de montagem;
* Identificar dispositivos de bloco no Linux com `lsblk`, `blkid`, `fdisk`, `df` e `findmnt`;
* Criar, particionar, formatar, montar e desmontar um disco adicional com segurança;
* Persistir montagem em `/etc/fstab` usando UUID;
* Validar configurações de montagem antes de reiniciar o servidor;
* Criar uma área separada para dados e backup em `/srv/703/backup`;
* Inspecionar swap e criar uma swapfile de teste;
* Conhecer o uso seguro de `fsck`, `tune2fs` e `dumpe2fs`;
* Entender, em nível introdutório, o papel de LUKS e LVM;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar comandos, saídas e hipóteses de troubleshooting de armazenamento.

### Aula 12 - Backup, automação e agendamento

#### Conteúdo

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

### Aula 13 - Hardening básico e projeto final

#### Conteúdo

* Revisar manutenção, serviços, portas, logs, backup, storage e acesso remoto do servidor final;
* Aplicar um checklist básico de hardening e prontidão operacional;
* Instalar, configurar e validar o **NGINX** como frontend do ambiente;
* Publicar a aplicação `app703` por proxy reverso;
* Validar o serviço final localmente e a partir da **instância de operações**;
* Correlacionar sintomas com serviço, porta, processo, logs, backup e storage;
* Executar um capstone final com falhas simuladas;
* Usar o **Goose** de forma objetiva e controlada, na **instância de operações**, para revisar hipóteses, logs e causa raiz.

### Aula 14 - Removendo Recursos da Google Cloud

#### Conteúdo

* Remover instâncias e discos via Cloud Shell;
* Remover infraestrutura de rede (Firewall, NAT, Router e VPC).

## Como a IA será usada no curso

A IA não será tratada como objetivo do curso, e sim como **ferramenta de apoio ao raciocínio técnico do aluno**.

Seu uso começa de forma prática já na **Aula 01**, com a instalação, configuração e primeiro teste do **Goose** na **instância de operações**. A partir da Aula 02, o aluno passa a utilizar o Goose como apoio recorrente para interpretar comandos, revisar saídas, investigar problemas e estruturar hipóteses técnicas.

Em ambientes corporativos com restrições de instalação local, o acesso ao laboratório poderá ser realizado via **Google Cloud Shell**, mantendo o mesmo método pedagógico e permitindo operação via navegador. O Cloud Shell oferece um ambiente Linux integrado à Google Cloud e armazenamento persistente de 5 GB no diretório `$HOME`.

### Papel da IA no 703

* Explicar erros;
* Interpretar logs;
* Sugerir checklists de investigação;
* Ajudar na geração e revisão de scripts;
* Apoiar troubleshooting de falhas provocadas em laboratório;
* Apoiar a leitura de comandos, pipelines, saídas de terminal e mensagens operacionais;
* Funcionar como **copiloto de troubleshooting**, e não como substituto do conhecimento técnico.

### Papel do Goose no curso

O **Goose** será tratado como ferramenta preferencial de uso orientado em laboratório, instalado na **instância de operações** de cada aluno.

No contexto do curso, o Goose será utilizado para:

* explicar comandos e saídas;
* revisar scripts e automações;
* sugerir hipóteses de troubleshooting;
* organizar checklists de diagnóstico;
* apoiar a análise de logs, serviços, rede, processos e armazenamento;
* ajudar o aluno a estruturar o raciocínio técnico diante de falhas provocadas.

O Goose será configurado para utilizar um provedor externo de IA, como **Google Gemini**, por meio de uma chave de API criada no **Google AI Studio**. Esse desenho mantém a instância de operações leve, já que o processamento pesado do modelo ocorre fora da instância.

#### Método ensinado ao aluno

1. Observar o problema;
2. Coletar evidências;
3. Consultar a IA;
4. Validar a resposta;
5. Testar a solução.

#### O aluno não deve

* Copiar e colar comandos sem entender;
* Confiar cegamente na resposta da IA;
* Tratar a IA como fonte única de verdade;
* Aplicar sugestões sem verificar impacto técnico e risco operacional.

## Trilhas relacionadas ao curso

| Código | Nome do Curso                                       | Observação                                                                                     |
| :----: | :-------------------------------------------------- | :--------------------------------------------------------------------------------------------- |
|   704  | Linux Network Engineer                              | Continuidade natural do 703, evoluindo de um servidor único para múltiplos serviços integrados |
|   525  | Infraestrutura ágil com práticas DevOps             | Complementar após a base de administração Linux                                                |
|   507  | PenTest: Técnicas de Intrusão em Redes Corporativas | Sugestivo após consolidação da base de infraestrutura e segurança                              |
