
# Armazenamento e sistema de arquivos

**Competências da aula**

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

## Projeto da aula

Nesta aula, você vai preparar armazenamento adicional real para o laboratório do curso.

A **instância de aplicações (`sysadmin-app-server`)** receberá um disco adicional na Google Cloud Platform. Esse disco será preparado no Linux e montado em:

```text
/srv/703/backup
```

Esse diretório será usado como base para as próximas aulas, principalmente nas rotinas de backup, automação e operação.

A **instância de operações (`sysadmin-ops-server`)** continuará sendo usada como ponto de apoio administrativo e será o local correto para uso do **Goose** nos checkpoints.

Ao final da aula, você terá:

* um disco adicional anexado à instância de aplicações;
* uma partição criada;
* um sistema de arquivos `ext4`;
* montagem temporária validada;
* persistência configurada em `/etc/fstab`;
* noção prática de swap, `fsck`, LUKS e LVM.

> Nesta aula, atenção vale ouro. O maior risco em storage não é o comando ser difícil; é executar o comando no dispositivo errado.

## Conceitos básicos de armazenamento no Linux

No Linux, o caminho mais comum para usar um novo disco segue esta lógica:

```text
dispositivo de bloco -> partição -> sistema de arquivos -> ponto de montagem -> dados
```

Exemplo:

```text
/dev/sdb       -> disco
/dev/sdb1      -> partição
ext4           -> sistema de arquivos
/srv/703/backup -> ponto de montagem
```

## Sistemas de arquivos desta aula

O laboratório usará **ext4** como padrão principal.

Você também encontrará **xfs** em ambientes corporativos, principalmente em distribuições da família Red Hat. Nesta aula, o foco será criar, montar, validar e persistir um filesystem, não comparar todos os tipos existentes.

### Dispositivos em `/dev`

Discos e partições aparecem como arquivos especiais em `/dev`.

Exemplos modernos:

* `/dev/sda`;
* `/dev/sdb`;
* `/dev/vda`;
* `/dev/nvme0n1`;
* `/dev/sdb1`.

Na GCP, também é comum encontrar identificadores estáveis em:

```text
/dev/disk/by-id/
```

Isso ajuda a confirmar qual disco foi anexado ao servidor.

### LAB 11.1 - Iniciar o ambiente e mapear o storage atual

Neste **laboratório**, você vai iniciar as instâncias e levantar a situação atual do armazenamento antes de qualquer alteração.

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
lsblk
lsblk -f
sudo fdisk -l
blkid
findmnt
df -Th
mount | head -n 30
ls -l /dev/disk/by-id/ 2>/dev/null
```

Observe:

* qual é o disco raiz;
* quais partições já existem;
* quais filesystems estão montados;
* qual dispositivo está associado ao `/`;
* se já existe algum disco adicional.

## Adicionando disco na GCP

Agora você vai criar e anexar um disco adicional à **instância de aplicações**.

O disco será usado para preparar a área:

```text
/srv/703/backup
```

### LAB 11.2 - Criar e anexar disco adicional na GCP

Neste **laboratório**, você vai aprender como criar e anexar disco adicional na GCP.

1. No **Cloud Shell**, fora das instâncias, crie um disco de 10 GB(execute em uma terceira guia):

```bash
gcloud compute disks create disk-703-backup \
  --zone=us-central1-c \
  --size=10GB \
  --type=pd-balanced
```

2. Anexe o disco à instância de aplicações:

```bash
gcloud compute instances attach-disk sysadmin-app-server \
  --zone=us-central1-c \
  --disk=disk-703-backup
```

3. Na **instância de aplicações**, valide se o disco apareceu:

```bash
lsblk
lsblk -f
sudo fdisk -l
sudo dmesg | tail -n 50
ls -l /dev/disk/by-id/ | grep google-persistent
```

Resultado final do comando `sudo dmesg`:

```text
[  444.515176] scsi 0:0:2:0: Direct-Access     Google   PersistentDisk   1    PQ: 0 ANSI: 6
[  444.518223] sd 0:0:2:0: Attached scsi generic sg1 type 0
[  444.518738] sd 0:0:2:0: [sdb] 20971520 512-byte logical blocks: (10.7 GB/10.0 GiB)
[  444.518745] sd 0:0:2:0: [sdb] 4096-byte physical blocks
[  444.518899] sd 0:0:2:0: [sdb] Write Protect is off
[  444.518906] sd 0:0:2:0: [sdb] Mode Sense: 1f 00 00 08
[  444.519744] sd 0:0:2:0: [sdb] Write cache: enabled, read cache: enabled, doesn't support DPO or FUA
[  444.556913] sd 0:0:2:0: [sdb] Attached SCSI disk
```

Observe:

* qual novo disco apareceu;
* se ele ainda está sem partição;
* se ele ainda está sem sistema de arquivos;
* qual nome o kernel atribuiu ao dispositivo.

> A partir daqui, substitua `DISCO_NOVO` pelo dispositivo correto, como `/dev/sdb`, ou pelo caminho correspondente em `/dev/disk/by-id/`.

## Verificação inicial com `wipefs`

Antes de particionar ou formatar, é útil verificar se o disco possui assinaturas antigas de filesystem, RAID ou tabela de partição.

```bash
sudo wipefs DISCO_NOVO
```

Usado sem opções de remoção, o `wipefs` apenas lista assinaturas encontradas.

### LAB 11.3 - Confirmar o disco correto

Neste **laboratório**, você vai aprender como confirmar o disco correto.

1. Na **instância de aplicações**, defina uma variável para facilitar os comandos:

```bash
DISCO_NOVO=/dev/sdb
```

> Ajuste `/dev/sdb` conforme o disco identificado no seu ambiente.

2. Confirme antes de continuar:

```bash
echo "$DISCO_NOVO"
lsblk "$DISCO_NOVO"
sudo fdisk -l "$DISCO_NOVO"
sudo wipefs "$DISCO_NOVO"
```

Objetivo:

* reduzir o risco de operar no disco errado;
* confirmar que o disco está vazio ou pronto para o laboratório;
* criar o hábito de validar antes de alterar.

## Particionamento com `fdisk`

O `fdisk` será usado para criar uma partição no disco adicional.

Fluxo esperado dentro do `fdisk`:

* `p`: exibir tabela atual;
* `n`: criar nova partição;
* aceitar os valores padrão;
* `p`: revisar o resultado;
* `w`: gravar e sair.

### LAB 11.4 - Criar partição no disco adicional

Neste **laboratório**, você vai aprender como criar partição no disco adicional.

1. Na **instância de aplicações**, execute:

```bash
sudo fdisk "$DISCO_NOVO"
```

2. Dentro do `fdisk`, use:

```text
p
n
```

3. Tecle **ENTER** para confirmar o tipo de partição, o numero da partição, primeiro e ultimo setor.

```bash
Partition type
   p   primary (0 primary, 0 extended, 4 free)
   e   extended (container for logical partitions)
Select (default p): ENTER

Using default response p.
Partition number (1-4, default 1): ENTER
First sector (2048-20971519, default 2048): ENTER
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-20971519, default 20971519):ENTER
```

4. Para finalizar e gravar as alterações, tecle `w`.

5. Depois valide:

```bash
lsblk
sudo fdisk -l "$DISCO_NOVO"
```

6. Se necessário, peça ao kernel para reler a tabela:

```bash
sudo partprobe "$DISCO_NOVO"
lsblk
```

Resultado esperado:

```text
NAME    MAJ:MIN RM   SIZE RO TYPE MOUNTPOINTS
loop0     7:0    0    74M  1 loop /snap/core22/2411
loop1     7:1    0 441.5M  1 loop /snap/google-cloud-cli/446
loop2     7:2    0 388.4M  1 loop /snap/google-cloud-cli/448
loop3     7:3    0  48.4M  1 loop /snap/snapd/26382
loop4     7:4    0  49.3M  1 loop /snap/snapd/26865
sda       8:0    0    30G  0 disk
├─sda1    8:1    0    29G  0 part /
├─sda14   8:14   0     4M  0 part
├─sda15   8:15   0   106M  0 part /boot/efi
└─sda16 259:0    0   913M  0 part /boot
sdb       8:16   0    10G  0 disk
└─sdb1    8:17   0    10G  0 part
```

7. Agora defina a variável da partição:

```bash
PARTICAO_NOVA=/dev/sdb1
```

> Ajuste `/dev/sdb1` conforme o nome real da partição no seu ambiente.

8. Valide:

```bash
echo "$PARTICAO_NOVA"
lsblk "$PARTICAO_NOVA"
sudo wipefs "$PARTICAO_NOVA"
```

## Criando sistema de arquivos com `mkfs.ext4`

Depois de criar a partição, ela ainda não está pronta para uso. Agora é necessário criar o sistema de arquivos.

```bash
sudo mkfs.ext4 "$PARTICAO_NOVA"
```

> Atenção: `mkfs` apaga o conteúdo existente da partição alvo. No laboratório isso é esperado. Em produção, esse comando exige confirmação absoluta do dispositivo.

### LAB 11.5 - Criar filesystem ext4

Neste **laboratório**, você vai aprender como criar filesystem ext4.

1. Na **instância de aplicações**, execute:

```bash
sudo wipefs "$PARTICAO_NOVA"
sudo mkfs.ext4 "$PARTICAO_NOVA"
```

2. Valide:

```bash
lsblk -f
sudo blkid "$PARTICAO_NOVA"
```

Observe:

* tipo do filesystem;
* UUID gerado;
* dispositivo associado à partição.

## UUID e identificação estável

O nome em `/dev`, como `/dev/sdb1`, pode variar em alguns cenários. Para montagem persistente, use **UUID**.

Comandos úteis:

```bash
blkid
sudo blkid "$PARTICAO_NOVA"
ls -l /dev/disk/by-uuid/
```

## Montagem com `mount`

Depois do `mkfs`, o próximo passo é montar o filesystem em um diretório.

Nesta aula, o ponto de montagem será:

```text
/srv/703/backup
```

### LAB 11.6 - Montar e validar o novo volume

Neste **laboratório**, você vai aprender como montar e validar o novo volume.

1. Na **instância de aplicações**, execute:

```bash
sudo mkdir -p /srv/703/backup
sudo mount "$PARTICAO_NOVA" /srv/703/backup
```

2. Valide:

```bash
findmnt /srv/703/backup
sudo df -Th /srv/703/backup
mount | grep /srv/703/backup
```

Resultado esperado:

```text
TARGET          SOURCE    FSTYPE OPTIONS
/srv/703/backup /dev/sdb1 ext4   rw,relatime
/dev/sdb1      ext4      9.8G   24K  9.3G   1% /srv/703/backup
/dev/sdb1 on /srv/703/backup type ext4 (rw,relatime)
```

3. Crie um arquivo de teste:

```bash
sudo touch /srv/703/backup/teste-montagem.txt
sudo ls -l /srv/703/backup
```

## Desmontagem com `umount`

Para liberar o ponto de montagem, use `umount`.

```bash
sudo umount /srv/703/backup
```

Se o dispositivo estiver ocupado, a desmontagem pode falhar. Causas comuns:

* terminal dentro do diretório;
* arquivo aberto;
* processo usando o mountpoint.

### LAB 11.7 - Desmontar e montar novamente

Neste **laboratório**, você vai aprender como desmontar e montar novamente.

1. Na **instância de aplicações**, execute:

```bash
cd ~
sudo umount /srv/703/backup
findmnt /srv/703/backup
```

2. Monte novamente:

```bash
sudo mount "$PARTICAO_NOVA" /srv/703/backup
findmnt /srv/703/backup
sudo ls -l /srv/703/backup
```

Objetivo:

* diferenciar montagem temporária de persistência;
* confirmar que o volume funciona após desmontar e montar novamente.

## Persistência com `/etc/fstab`

Para montar automaticamente no boot, o volume precisa ser registrado em `/etc/fstab`.

Formato básico:

```text
UUID=UUID_DA_PARTICAO /srv/703/backup ext4 defaults 0 2
```

Colunas principais:

1. origem do filesystem;
2. ponto de montagem;
3. tipo;
4. opções;
5. dump;
6. ordem de checagem com `fsck`.

### LAB 11.8 - Configurar montagem persistente

Neste **laboratório**, você vai aprender como configurar montagem persistente.

1. Na **instância de aplicações**, descubra o UUID:

```bash
sudo blkid "$PARTICAO_NOVA"
```

2. Faça backup do `fstab`:

```bash
sudo cp /etc/fstab /etc/fstab.bkp-aula11
```

3. Em seguida, vamos extrair apenas o código do UUID do comando blkid e armazená-lo na variável **ID**.

```bash
ID=$(blkid -s UUID -o value "$PARTICAO_NOVA")
echo $ID
```

4. Agora, utilizamos o comando `echo` com a variável e o redirecionador de acréscimo (>>). Como o /etc/fstab é um arquivo de sistema, você precisará de privilégios de root (sudo).

```bash
sudo sh -c "echo 'UUID=$ID /srv/703/backup ext4 defaults 0 2' >> /etc/fstab"
```

5. Valide o conteúdo do arquivo `/etc/fstab`.

```bash
cat /etc/fstab
```

Resultado esperado:

```text
LABEL=cloudimg-rootfs   /        ext4   discard,commit=30,errors=remount-ro     0 1
LABEL=BOOT      /boot   ext4    defaults        0 2
LABEL=UEFI      /boot/efi       vfat    umask=0077      0 1
UUID=2cf24b86-6662-45db-9822-c8b1aba801de /srv/703/backup ext4 defaults 0 2
```

6. Atualize o contexto do `systemd`:

```bash
sudo systemctl daemon-reload
```

7. Valide o arquivo antes de reiniciar:

```bash
sudo findmnt --verify --verbose
```

8. Teste a montagem pela entrada do `fstab`:

```bash
cd ~
sudo umount /srv/703/backup
sudo df -Th /srv/703/backup
sudo mount /srv/703/backup
sudo df -Th /srv/703/backup
findmnt /srv/703/backup
```

Resultado esperado:

```text
TARGET          SOURCE    FSTYPE OPTIONS
/srv/703/backup /dev/sdb1 ext4   rw,relatime
/dev/sdb1      ext4      9.8G   24K  9.3G   1% /srv/703/backup
```

Objetivo:

* usar UUID para montagem persistente;
* evitar reboot com `/etc/fstab` incorreto;
* validar a configuração antes de seguir.

## Leitura operacional de storage

Comandos essenciais:

```bash
findmnt
findmnt /srv/703/backup
df -Th
lsblk -f
mount | grep backup
```

Eles ajudam a responder:

* o volume está montado?
* onde está montado?
* qual é o tipo do filesystem?
* qual dispositivo está por trás?
* quanto espaço está disponível?

#### Checkpoint com Goose - montagem e fstab

Agora use o Goose para revisar uma saída real de storage.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Na **instância de aplicações**, copie uma das saídas abaixo:

```bash
lsblk -f
sudo blkid "$PARTICAO_NOVA"
findmnt /srv/703/backup
df -Th | grep /srv/703/backup
sudo findmnt --verify --verbose
```

2. Na **instância de operações**, inicie o Goose:

```bash
goose session
```

3. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta esta saída de armazenamento.

Diga:
1. qual disco ou partição está envolvido;
2. qual filesystem aparece;
3. se o volume parece montado;
4. quais comandos eu deveria usar para confirmar.

Saída:

COLE_AQUI_A_SAÍDA
```

**Opção 2**

```text
Não execute comandos.

Revise esta linha de /etc/fstab e explique se ela parece coerente.

Diga o papel de:
- UUID;
- ponto de montagem;
- tipo ext4;
- defaults;
- 0;
- 2.

Linha:

COLE_AQUI_A_LINHA
```

**Opção 3**

```text
Não execute comandos.

Monte um checklist curto para investigar erro de montagem no Linux.

Inclua:
lsblk -f
blkid
findmnt
df -Th
fstab
findmnt --verify
journalctl
```

Exemplo de resposta para a **opção 3**:

```text
Aqui está um checklist lógico e curto para investigar falhas de montagem de discos ou partições no Linux:

### Checklist: Investigação de Erros de Montagem

- [ ] **Verificar Montagens Atuais:**
  `findmnt` ou `df -Th`
  *(Confirma se o dispositivo já está montado, em qual ponto de montagem e com qual sistema de arquivos)*

- [ ] **Identificar Dispositivos e UUIDs:**
  `lsblk -f` ou `blkid`
  *(Lista todos os blocos, seus sistemas de arquivos e, principalmente, os **UUIDs**. Essencial para saber se o disco foi reconhecido pelo kernel e se o UUID coincide com o do fstab)*

- [ ] **Analisar Configuração de Montagem:**
  `cat /etc/fstab`
  *(Verifica se a linha de montagem está correta: UUID/dispositivo $\rightarrow$ ponto de montagem $\rightarrow$ tipo de FS $\rightarrow$ opções)*

- [ ] **Validar Sintaxe do fstab:**
  `findmnt --verify`
  *(Ferramenta poderosa que checa erros no `/etc/fstab`, como pontos de montagem inexistentes ou opções inválidas, evitando que o sistema trave no boot)*

- [ ] **Analisar Erros do Kernel e Sistema:**
  `journalctl -xe` ou `journalctl -u systemd-remount-fs`
```

4. Para sair do Goose:

```bash
exit
```

> Compare a resposta do Goose com o comportamento real do ambiente. A IA ajuda a revisar hipóteses, mas a confirmação vem dos comandos.

## Swap

Swap é uma área de disco usada como apoio à memória RAM.

Ela não substitui RAM, mas pode ajudar em situações de pressão de memória.

Nesta aula, você vai apenas:

* verificar swap atual;
* criar uma swapfile de teste;
* ativar;
* validar;
* desativar.

### LAB 11.9 - Inspecionar swap e criar swapfile de teste

Neste **laboratório**, você vai aprender como inspecionar swap e criar swapfile de teste.

1. Na **instância de aplicações**, observe a swap atual:

```bash
swapon --show
cat /proc/swaps
free -h
```

2. Crie uma swapfile de teste:

```bash
sudo fallocate -l 512M /swap703file
sudo chmod 600 /swap703file
sudo mkswap /swap703file
sudo swapon /swap703file
```

3. Valide:

```bash
swapon --show
free -h
cat /proc/swaps
```

Resultado esperado:

```text
NAME         TYPE SIZE USED PRIO
/swap703file file 512M   0B   -2
               total        used        free      shared  buff/cache   available
Mem:           7.8Gi       563Mi       6.4Gi       1.1Mi       1.0Gi       7.2Gi
Swap:          511Mi          0B       511Mi
Filename                                Type            Size            Used            Priority
/swap703file                            file            524284          0               -2
```

4. Desative ao final:

```bash
sudo swapoff /swap703file
sudo rm -f /swap703file
swapon --show
```

> Se quiser persistência de swap, a linha no `/etc/fstab` seria algo como `/swap703file none swap sw 0 0`. Para ativar entradas de swap declaradas no `fstab`, use `sudo swapon -a`.

## Verificação com `fsck`

O `fsck` verifica e pode reparar sistemas de arquivos.

Regra principal da aula:

> Não rode `fsck` de reparo em filesystem montado e em uso.

Para demonstração segura, use modo de simulação ou leitura.

### LAB 11.10 - Verificar filesystem sem reparar

Neste **laboratório**, você vai aprender como verificar filesystem sem reparar.

1. Na **instância de aplicações**, desmonte o volume:

```bash
cd ~
sudo umount /srv/703/backup
```

2. Execute verificação sem reparar:

```bash
sudo fsck.ext4 -n "$PARTICAO_NOVA"
```

3. Inspecione metadados:

```bash
sudo tune2fs -l "$PARTICAO_NOVA" | head -n 40
sudo dumpe2fs -h "$PARTICAO_NOVA" 2>/dev/null | head -n 40
```

4. Monte novamente:

```bash
sudo mount /srv/703/backup
findmnt /srv/703/backup
```

Objetivo:

* conhecer `fsck` com segurança;
* inspecionar metadados do filesystem;
* evitar reparos destrutivos sem necessidade.

## Introdução ao LUKS

LUKS permite criptografar dispositivos de bloco ou partições.

Ele é útil para:

* discos de dados;
* volumes de backup;
* proteção de dados em repouso.

Nesta aula, LUKS será apresentado como conceito e fluxo básico. Não será foco configurar abertura automática no boot.

#### Fluxo básico do LUKS

```text
partição -> luksFormat -> luksOpen -> /dev/mapper/... -> mkfs -> mount
```

### LAB 11.11 - Ciclo básico com LUKS em ambiente controlado

Neste **laboratório**, você vai aprender como funcionar o ciclo básico com LUKS em ambiente controlado.

1. Através do Cloud Shell, crie um novo disco e adicione na **instância de aplicações**.

```bash
gcloud compute disks create disk-703-luks \
  --zone=us-central1-c \
  --size=10GB \
  --type=pd-balanced

gcloud compute instances attach-disk sysadmin-app-server \
  --zone=us-central1-c \
  --disk=disk-703-luks
```

2. Na **instância de aplicações**, crie a partição `/dev/sdc1` rapidamente ocupando todo o espaço do disco sdc, através do comando `parted`.

```bash
lsblk
sudo parted /dev/sdc mklabel gpt mkpart primary ext4 0% 100%
```

> O comando `parted` é o método mais direto e "não interativo" (sem precisar entrar em menus).

3. Na **instância de aplicações**, valide o alvo:

```bash
lsblk -f
sudo blkid
sudo wipefs /dev/sdc1
```

4. Inicialize o volume criptografado:

```bash
sudo cryptsetup luksFormat --type luks2 /dev/sdc1
```

5. Digite `YES` em letras maiúsculas. Em seguida informe e confirme a senha `sysadmin703`.

```bash
WARNING!
========
This will overwrite data on /dev/sdc1 irrevocably.

Are you sure? (Type 'yes' in capital letters): YES
Enter passphrase for /dev/sdc1: sysadmin703
Verify passphrase: sysadmin703
```

5. Abra o volume:

```bash
sudo cryptsetup luksOpen /dev/sdc1 backup703crypt
```

6. Informe a senha `sysadmin703` para continuar.

```bash
Enter passphrase for /dev/sdc1: sysadmin703
```

7. Valide o mapper:

```bash
ls -l /dev/mapper/backup703crypt
sudo cryptsetup status backup703crypt
sudo cryptsetup luksDump /dev/sdc1 | head -n 40
```

8. Crie filesystem dentro do volume aberto:

```bash
sudo mkfs.ext4 /dev/mapper/backup703crypt
```

9. Monte:

```bash
sudo mkdir -p /mnt/backup703crypt
sudo mount /dev/mapper/backup703crypt /mnt/backup703crypt
sudo df -Th backup703crypt
```

Resultado esperado:

```text
/dev/mapper/backup703crypt ext4      9.8G   24K  9.3G   1% /mnt/backup703crypt
```

10. Crie arquivo de teste:

```bash
sudo touch /mnt/backup703crypt/arquivo-criptografado.txt
ls -l /mnt/backup703crypt
```

11. Feche corretamente:

```bash
sudo umount /mnt/backup703crypt
sudo cryptsetup luksClose backup703crypt
ls -l /dev/mapper
```

Objetivo:

* entender o ciclo básico de uso do LUKS;
* perceber que o filesystem fica dentro do volume aberto;
* reforçar que criptografia adiciona uma camada operacional.

## Introdução ao LVM

LVM é uma camada lógica de gerenciamento de volumes.

Conceitos principais:

| Sigla | Significado     |
| ----- | --------------- |
| PV    | Physical Volume |
| VG    | Volume Group    |
| LV    | Logical Volume  |

Leitura prática:

* PV representa discos ou partições usados pelo LVM;
* VG agrupa espaço disponível;
* LV é o volume lógico usado pelo sistema.

No curso 703, o foco será reconhecer a lógica e os comandos básicos de inspeção.

### LAB 11.12 - Inspecionar LVM

Neste **laboratório**, você vai aprender como inspecionar LVM.

1. Na **instância de aplicações**, instale as ferramentas se necessário:

```bash
sudo apt update
sudo apt install -y lvm2
```

2. Inspecione:

```bash
sudo pvs
sudo vgs
sudo lvs
sudo pvscan
sudo vgscan
sudo lvscan
```

> Se não houver LVM configurado, os comandos podem não listar volumes. Isso é esperado no laboratório.

Objetivo:

* reconhecer comandos de inspeção;
* entender a lógica PV, VG e LV;
* preparar o Sysadmin para ambientes que usam LVM.

#### Checkpoint com Goose - swap, fsck, LUKS e LVM

Agora use o Goose para revisar conceitos complementares de armazenamento.

> Execute este checkpoint na **instância de operações (`sysadmin-ops-server`)**.

1. Inicie o Goose:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1**

```text
Não execute comandos.

Explique de forma curta a diferença entre:

- disco;
- partição;
- filesystem;
- ponto de montagem;
- UUID;
- entrada no /etc/fstab.

Use como contexto /srv/703/backup.
```

**Opção 2**

```text
Não execute comandos.

Explique de forma curta o papel de swap, fsck, tune2fs e dumpe2fs.

Diga também qual cuidado devo ter antes de rodar fsck.
```

**Opção 3**

```text
Não execute comandos.

Explique de forma curta a diferença entre LUKS e LVM.

Use esta ideia:
- LUKS protege dados com criptografia;
- LVM organiza volumes de forma lógica.
```

Exemplo de resposta para a **opção 2**:

```text
Aqui estão as explicações breves:

*   **swap**: É um espaço no disco rígido usado como "memória virtual". Quando a memória RAM fica cheia, o sistema move dados menos utilizados para o swap para liberar espaço na RAM.
*   **fsck**: (File System Consistency ChecK) É a ferramenta usada para verificar a integridade do sistema de arquivos e reparar erros ou corrupções.
*   **tune2fs**: Permite ajustar parâmetros configuráveis de sistemas de arquivos ext2, ext3 ou ext4 (como alterar o tempo de montagem automática ou o rótulo do volume).
*   **dumpe2fs**: Exibe informações detalhadas e metadados de um sistema de arquivos ext2, ext3 ou ext4.

**Cuidado fundamental antes de rodar o `fsck`:**
**Nunca** execute o `fsck` em um sistema de arquivos que esteja **montado**. Fazer isso pode causar corrupção grave de dados. A partição deve estar desmontada (`umount`) ou o sistema deve estar em modo de recuperação/Live CD.
```

3. Para sair do Goose:

```bash
exit
```

### Troubleshooting comum

#### "O disco novo não apareceu"

Possíveis causas:

* disco não foi anexado corretamente na GCP;
* instância ainda não reconheceu o disco;
* dispositivo recebeu outro nome;
* você está olhando a instância errada.

Comandos úteis:

```bash
lsblk
sudo fdisk -l
dmesg | tail -n 50
ls -l /dev/disk/by-id/
```

#### "O mount falhou"

Possíveis causas:

* partição errada;
* filesystem inexistente;
* ponto de montagem ausente;
* tipo de filesystem incorreto;
* erro de digitação no comando.

Comandos úteis:

```bash
lsblk -f
sudo blkid
findmnt
df -Th
journalctl -xe --no-pager
```

#### "O sistema não montou pelo fstab"

Possíveis causas:

* UUID incorreto;
* mountpoint ausente;
* tipo errado;
* linha mal formatada;
* `systemd` ainda não recarregou a configuração.

Comandos úteis:

```bash
sudo findmnt --verify --verbose
sudo systemctl daemon-reload
findmnt /srv/703/backup
cat /etc/fstab
```

#### "O umount diz que o dispositivo está ocupado"

Possíveis causas:

* shell dentro do diretório montado;
* arquivo aberto;
* processo usando o mountpoint.

Comandos úteis:

```bash
pwd
findmnt /srv/703/backup
sudo lsof +f -- /srv/703/backup 2>/dev/null
```

#### "O cryptsetup não abre o volume"

Possíveis causas:

* partição errada;
* senha incorreta;
* volume não foi inicializado com LUKS;
* mapper já está em uso;
* nome incorreto no `luksOpen`.

Comandos úteis:

```bash
lsblk -f
sudo cryptsetup status backup703crypt
sudo cryptsetup luksDump PARTICAO_TESTE
ls -l /dev/mapper
```

#### Boas práticas

* Nunca opere em disco sem confirmar com `lsblk`, `fdisk -l` e `wipefs`;
* Faça backup do `/etc/fstab` antes de editar;
* Use UUID para mounts persistentes;
* Valide com `findmnt --verify` antes de reiniciar;
* Use `swapon -a` para testar swap declarada no `fstab`;
* Não rode `fsck` de reparo em filesystem montado;
* Confirme o alvo duas vezes antes de `mkfs` ou `cryptsetup luksFormat`;
* Separe conceito de prática: LUKS e LVM são importantes, mas não precisam dominar a aula;
* Use o Goose para revisar hipóteses, não para substituir validação manual.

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

* Nesta aula, você preparou armazenamento adicional real na **instância de aplicações**;
* Criou e anexou um disco na GCP para uso no laboratório;
* Identificou discos, partições, filesystems e montagens com `lsblk`, `blkid`, `fdisk`, `df` e `findmnt`;
* Criou uma partição, aplicou `ext4`, montou e validou o volume em `/srv/703/backup`;
* Configurou persistência no `/etc/fstab` usando UUID e validou com `findmnt --verify`;
* Inspecionou swap e criou uma swapfile de teste;
* Usou `fsck`, `tune2fs` e `dumpe2fs` de forma segura e não destrutiva;
* Conheceu o fluxo básico de LUKS e a lógica de PV, VG e LV no LVM;
* Usou o **Goose** na **instância de operações** em checkpoints pontuais para revisar saídas, comandos e hipóteses de troubleshooting de armazenamento;
* Preparou a base para a próxima aula, focada em backup, automação e agendamento.
