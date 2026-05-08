
# Pesquisa, leitura e tratamento de texto no terminal

**Competências da aula**

* Consultar ajuda local e documentação com `help`, `man`, `whatis`, `apropos` e comandos relacionados;
* Ler, pesquisar e acompanhar arquivos de texto com comandos como `cat`, `head`, `tail`, `less`, `grep`, `find` e `locate`;
* Criar e comparar links simbólicos e hard links;
* Usar redirecionamentos, pipes e filtros para tratar saídas do terminal;
* Manipular texto com comandos como `cut`, `awk`, `sort`, `uniq`, `tr`, `xargs`, `tee` e `dd`;
* Testar comandos sequenciais, códigos de retorno e monitoramento simples com `watch`;
* Usar o **Goose** de forma objetiva, opcional e controlada como apoio para revisar conceitos importantes;
* Preparar a base prática para troubleshooting, automação e administração Linux nas próximas aulas.

## Projeto da aula

Usar arquivos reais e arquivos de laboratório para praticar leitura, busca, filtros, redirecionamentos e pipelines, criando uma base sólida para troubleshooting e automação.

O foco principal da aula continua sendo a prática manual no terminal. O **Goose** será usado apenas em checkpoints específicos para revisar conceitos, explicar comandos e reforçar a interpretação das saídas, sem substituir a execução dos comandos pelo Sysadmin.

## Comandos de ajuda e documentação

Saber pesquisar ajuda local é uma habilidade essencial de administração.

### Ferramentas principais

* `help` -> ajuda de comandos internos do shell;
* `man` -> manual completo;
* `whatis` -> descrição curta;
* `apropos` -> busca por palavra-chave;
* `type` -> mostra como o shell interpreta o comando;
* `whereis` -> localiza binário, manual e fonte;
* `which` -> mostra o executável encontrado no `PATH`;
* `command -v` -> mostra a resolução do shell para o comando;
* `info` -> documentação adicional quando disponível.

#### Exemplos

```bash
sudo mandb
man ls
whatis grep
apropos compress
type cd
whereis ssh
which ls
command -v ls
info ls
```

> Algumas ferramentas de documentação podem não estar instaladas em todas as imagens. Se algum comando não estiver disponível, registre o comportamento e siga o laboratório normalmente.

## Leitura de arquivos de texto no terminal

Antes de filtrar dados, você precisa saber ler arquivos e saídas com segurança.

#### Comandos importantes

```bash
cat
tac
head
tail
wc
less
nl
```

### Leitura contínua com `tail -f`

O comando `tail -f` é muito usado em administração Linux para acompanhar arquivos em tempo real, principalmente logs.

Ele permite observar novas linhas sendo adicionadas a um arquivo sem precisar executar o comando várias vezes.

#### Exemplos

```bash
cat /etc/passwd | head
tac /etc/passwd | head
head /etc/passwd
head -n 5 /etc/passwd
tail /etc/passwd
tail -n 5 /etc/passwd
wc -l /etc/passwd
wc -w /etc/passwd
wc -c /etc/passwd
nl /etc/passwd | head
less /etc/passwd
```

### LAB 3.1 - Pesquisar ajuda local e ler arquivos de texto

Neste **laboratório** você vai consultar ajuda local do sistema e usar um arquivo real como base de estudo para leitura de texto no terminal.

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

6. Uma vez logado na instância, garanta que a estrutura base criada na aula anterior existe:

```bash
mkdir -p ~/curso703/{scripts,logs,tmp,docs,backup}
```

7. Consulte ajuda local e documentação:

```bash
man ssh
man -k passwd
whatis passwd
apropos archive
whereis bash
type pwd
which grep
command -v grep
info bash
```

> Caso o comando `info bash` não esteja disponível, registre o comportamento e siga normalmente.

8. Depois responda:

* Onde você encontrou explicação mais detalhada;
* Em qual caso a busca por palavra-chave foi mais útil;
* Qual a diferença entre `type`, `which`, `whereis` e `command -v`.

9. Agora use um arquivo real do sistema como base de leitura:

```bash
cd ~/curso703/tmp
cp /etc/passwd passwd-lab.txt
cat passwd-lab.txt | head
tac passwd-lab.txt | head
head -n 5 passwd-lab.txt
tail -n 5 passwd-lab.txt
wc -l passwd-lab.txt
wc -w passwd-lab.txt
wc -c passwd-lab.txt
nl passwd-lab.txt | head
less passwd-lab.txt
```

> Dentro do `less`, use as setas para navegar e pressione `q` para sair.

10. Extra prático:

Em um segundo terminal, abra uma nova guia no Cloud Shell e acesse novamente a instância via SSH:

```bash
gcloud compute ssh sysadmin-ops-server --zone=us-central1-c
```

Depois execute:

```bash
tail -f ~/curso703/logs/operacao.log
```

No primeiro terminal, execute:

```bash
echo "evento de teste" >> ~/curso703/logs/operacao.log
```

Retorne ao segundo terminal para acompanhar o resultado:

```text
evento de teste
```

> Use as teclas `Ctrl + C` para liberar o terminal.

#### Objetivo

* Consolidar o uso de ajuda local;
* Reforçar leitura de arquivos no terminal;
* Introduzir leitura contínua com `tail -f`;
* Garantir que a estrutura `~/curso703` esteja pronta para os próximos laboratórios.

## Pesquisa no sistema

Administrar Linux também significa localizar rapidamente arquivos, diretórios e padrões.

#### Ferramentas úteis

* `find`
* `grep`
* `locate`, quando disponível
* `whereis`
* `which`
* `command -v`

#### Exemplos iniciais

```bash
find /etc -name "*.conf" | head
grep root /etc/passwd
grep -R "PermitRootLogin" /etc/ssh 2>/dev/null
```

# `find` na prática

O `find` é um dos comandos mais importantes para administração Linux.

### Usos comuns

```bash
find /etc -name "*.conf" | head
find ~/curso703 -type f
find ~/curso703 -type d
find /tmp -maxdepth 2 -name "*.txt"
find /tmp -type f -empty
find /tmp -type d -empty
find /etc -perm 644 2>/dev/null | head
find /var/log -size +1M 2>/dev/null | head
find ~ -mtime -1
find . -type f -exec ls -l {} \;
```

## Demonstração controlada com `-delete`

O parâmetro `-delete` é poderoso e perigoso, porque remove os arquivos encontrados pelo `find`. Por isso, use apenas em diretórios e padrões controlados.

Exemplo seguro para laboratório:

```bash
touch ~/curso703/tmp/arquivo-temporario-1.log
touch ~/curso703/tmp/arquivo-temporario-2.log
find ~/curso703/tmp -type f -name "arquivo-temporario-*.log"
find ~/curso703/tmp -type f -name "arquivo-temporario-*.log" -delete
find ~/curso703/tmp -type f -name "arquivo-temporario-*.log"
```

> Nunca use `find` com `-delete` em diretórios amplos sem revisar cuidadosamente o caminho e o padrão de busca.

# `locate` e atualização da base

Quando disponível, o `locate` permite busca muito rápida com base indexada.

#### Exemplo

```bash
locate passwd
```

#### Observação importante

O `locate` depende de uma base atualizada. Quando necessário, atualize com:

```bash
sudo updatedb
```

#### Leitura prática

O comando `locate` continua útil, mas deve ser tratado como ferramenta complementar. Em troubleshooting e automação, `find` continua sendo mais confiável porque lê o estado atual do disco, não uma base indexada potencialmente desatualizada.

### LAB 3.2 - Pesquisar arquivos com `find` e `locate`

Neste **laboratório** você vai usar `find` em cenários práticos e testar `locate` quando ele estiver disponível no sistema.

1. Pesquise arquivos e diretórios no ambiente do curso:

```bash
find ~/curso703 -type f
find ~/curso703 -type d
find ~/curso703 -name "*.txt"
find ~/curso703 -maxdepth 2
find /etc -name "*.conf" | head
find /tmp -type f -empty 2>/dev/null | head
find . -type f -exec ls -l {} \;
find ~/curso703 -type f -mtime -1
find ~/curso703 -type f -size +0
```

2. Agora teste busca rápida com `locate`:

```bash
command -v locate
locate passwd | head
touch ~/curso703/tmp/novo-arquivo-locate.txt
locate novo-arquivo-locate.txt
sudo updatedb
locate novo-arquivo-locate.txt
```

> Caso o `locate` não esteja disponível, registre isso e siga normalmente. O foco principal deste laboratório é o uso do `find`, que consulta o estado atual do sistema de arquivos.

#### Objetivo

* Localizar arquivos por tipo, nome, tempo e tamanho;
* Limitar profundidade;
* Executar comando sobre resultados;
* Comparar busca em tempo real com busca indexada;
* Ganhar fluidez em inspeção do sistema.

# Links simbólicos e hard links

Links ajudam a criar referências para arquivos.

#### Link simbólico

Aponta para o caminho de outro arquivo.

```bash
ln -s origem link-simbolico
```

#### Hard link

Cria outra referência para o mesmo inode.

```bash
ln origem hard-link
```

### LAB 3.3 - Criar links simbólicos e hard links

Neste **laboratório** você vai comparar os dois tipos de link.

1. Crie um arquivo:

```bash
echo "Curso 703" > ~/curso703/docs/base.txt
```

2. Crie os links:

```bash
ln ~/curso703/docs/base.txt ~/curso703/docs/base-hard.txt
ln -s ~/curso703/docs/base.txt ~/curso703/docs/base-soft.txt
```

3. Inspecione:

```bash
ls -li ~/curso703/docs
stat ~/curso703/docs/base.txt
stat ~/curso703/docs/base-hard.txt
stat ~/curso703/docs/base-soft.txt
readlink -f ~/curso703/docs/base-soft.txt
```

4. Observe:

* Quais arquivos compartilham inode;
* Qual deles é apenas referência por caminho;
* Como `readlink -f` ajuda a resolver o destino real.

#### Objetivo

* Diferenciar link simbólico e hard link;
* Observar o papel do inode;
* Entender como links aparecem na prática.

## Redirecionamentos

Redirecionar saída é parte básica da operação no shell.

### Operadores principais

* `>` sobrescreve saída em arquivo;
* `>>` adiciona ao final;
* `1>` redireciona saída padrão;
* `2>` redireciona erro;
* `2>&1` une erro e saída padrão;
* `<` redireciona entrada.

## Uso do `tee`

O comando `tee` permite ver a saída na tela e gravá-la em arquivo ao mesmo tempo.

Isso é útil para registrar uma saída sem perder a visualização imediata no terminal.

#### Exemplos

```bash
ls /etc > ~/curso703/tmp/lista.txt
ls /var/log/*.log >> ~/curso703/tmp/lista.txt 2>/dev/null
ls /naoexiste 2> ~/curso703/tmp/erro.txt
ls /etc /naoexiste > ~/curso703/tmp/misturado.txt 2>&1
cat < ~/curso703/tmp/lista.txt | head
ls /etc | tee ~/curso703/tmp/lista-tee.txt | head
```

## Pipes e filtros

O pipe (`|`) envia a saída de um comando para a entrada do próximo.

Isso permite construir pipelines úteis para consulta e tratamento de dados.

#### Exemplos

```bash
cat /etc/passwd | head
ls /etc | sort | head
ps aux | grep ssh
```

Filtros que você vai usar bastante:

* `grep`
* `cut`
* `awk`
* `sort`
* `uniq`
* `tr`
* `paste`
* `nl`
* `split`
* `xargs`
* `tee`

#### Uso prático de `grep`, `cut`, `awk`, `sort`, `uniq`, `tr`, `paste`, `nl`, `split`, `dd`, `xargs` e `tee`

#### `grep`

Seleciona linhas por padrão.

```bash
grep bash /etc/passwd
grep nologin /etc/passwd
grep -R "PATH" /etc/profile* 2>/dev/null
grep -n root /etc/passwd
grep -v nologin /etc/passwd | head
```

#### `cut`

Recorta campos.

```bash
cut -d: -f1 /etc/passwd
cut -d: -f1,7 /etc/passwd
```

#### `awk`

Mais flexível para tratar colunas e condições.

```bash
awk -F: '{print $1,$7}' /etc/passwd
awk -F: '($3 >= 1000) {print $1}' /etc/passwd
```

#### `sort` e `uniq`

Ordenam e removem duplicidade.

```bash
cut -d: -f7 /etc/passwd | sort | uniq
cut -d: -f7 /etc/passwd | sort | uniq -d
```

#### `tr`

Substitui ou remove caracteres.

```bash
echo "curso linux" | tr ' ' '_'
echo "curso linux" | tr ' ' '\n'
```

#### `paste`

Mescla colunas de arquivos.

```bash
paste arquivo1.txt arquivo2.txt
```

#### `nl`

Numera linhas.

```bash
nl /etc/passwd | head
```

#### `split`

Divide arquivos em partes.

```bash
split -b 1M ~/curso703/tmp/teste-dd.bin ~/curso703/tmp/parte-
```

#### `dd`

Cria arquivos de tamanho definido, copia blocos e ajuda em testes simples.

```bash
dd if=/dev/zero of=~/curso703/tmp/arquivo.bin bs=1M count=5
```

#### `xargs`

Transforma entrada em argumentos para outro comando.

```bash
ls / | xargs -n 3
find ~/curso703 -type f | xargs ls -l
```

#### `tee`

Duplica a saída para tela e arquivo.

```bash
cut -d: -f1 /etc/passwd | tee ~/curso703/tmp/usuarios.txt | head
```

## `dd`, `/dev/null` e `/dev/zero`

Alguns pseudo-dispositivos são muito úteis em laboratório:

* `/dev/null` -> descarta tudo que recebe;
* `/dev/zero` -> fornece zeros contínuos.

#### Exemplos

Criar arquivo de teste:

```bash
dd if=/dev/zero of=~/curso703/tmp/arquivo-zero.bin bs=1M count=1
```

Descartar saída:

```bash
ls /etc > /dev/null
```

Descartar erros:

```bash
ls /naoexiste 2> /dev/null
```

#### Referências úteis de entrada e saída

Também existem pseudo-arquivos úteis para representar fluxos padrão:

* `/dev/stdin` -> entrada padrão;
* `/dev/stdout` -> saída padrão;
* `/dev/stderr` -> saída de erro.

Neste momento, basta reconhecer que eles representam canais de entrada e saída usados por comandos e scripts.

### `cat`, `tac`, `wc`, `head` e `tail` em arquivos de laboratório

Agora vamos usar arquivos pequenos para reforçar manipulação de texto.

### `tr` em transformação de conteúdo

O `tr` pode ser usado para substituir ou remover caracteres.

#### Exemplos

```bash
echo "Frase com espacos" | tr ' ' '_'
echo "Frase com espacos" | tr ' ' '\n'
tr -d '\000' < ~/curso703/tmp/arquivo-zero.bin > ~/curso703/tmp/arquivo-sem-nul.bin
```

> Em laboratório, o mais importante é entender a lógica de transformação. O uso com `\000` ajuda a conectar `tr` com arquivos criados por `dd`.

### `less` e paginação de saída

Quando a saída fica grande, você não precisa despejar tudo no terminal.

#### Exemplos

```bash
less /etc/passwd
ls -R /etc | less
```

> O `less` é mais confortável que `more` para navegação, porque permite ir e voltar na saída.

## Paginação e organização de saída

Quando `column` estiver disponível, ele ajuda bastante a tornar saídas mais legíveis em tabelas simples:

```bash
printf "nome shell\nadmin703 /bin/bash\n" | column -t
```

Isso não é central, mas é útil no dia a dia para melhorar a visualização de saídas simples.

### LAB 3.4 - Trabalhar com redirecionamentos, filtros, pipelines e arquivos de laboratório

Neste **laboratório** você vai separar saída padrão e erro, construir pipelines com dados reais do sistema e trabalhar com arquivos de texto pequenos para reforçar leitura e transformação de conteúdo.

#### Parte 1 - Redirecionamentos e `tee`

1. Execute:

```bash
ls /etc > ~/curso703/tmp/etc.txt
ls /naoexiste 2> ~/curso703/tmp/erro.txt
ls /etc /naoexiste > ~/curso703/tmp/misturado.txt 2>&1
ls /etc | tee ~/curso703/tmp/etc-tee.txt | head
cat ~/curso703/tmp/etc.txt
cat ~/curso703/tmp/erro.txt
cat ~/curso703/tmp/misturado.txt
cat ~/curso703/tmp/etc-tee.txt | head
cat < ~/curso703/tmp/etc.txt | head
```

2. Explique:

* A diferença entre os arquivos gerados;
* Quando faz sentido unir `stdout` e `stderr`;
* Como `<` se comporta como entrada redirecionada;
* Por que `tee` é útil para registrar saídas sem perder a visualização imediata.

#### Parte 2 - Filtros e pipelines administrativos

1. Liste apenas os nomes de usuários:

```bash
cut -d: -f1 /etc/passwd
```

2. Liste os shells usados no sistema, sem repetição:

```bash
cut -d: -f7 /etc/passwd | sort | uniq
```

3. Mostre apenas as linhas que contenham `nologin`:

```bash
grep nologin /etc/passwd
```

4. Use `awk` para mostrar usuário e shell:

```bash
awk -F: '{print $1,$7}' /etc/passwd | head
```

5. Use `awk` para mostrar usuários comuns:

```bash
awk -F: '($3 >= 1000) {print $1}' /etc/passwd
```

6. Numere a saída dos usuários:

```bash
cut -d: -f1 /etc/passwd | nl
```

7. Gere um arquivo de 5 MB:

```bash
dd if=/dev/zero of=~/curso703/tmp/teste-dd.bin bs=1M count=5
```

8. Verifique o tamanho do arquivo:

```bash
ls -lh ~/curso703/tmp/teste-dd.bin
du -h ~/curso703/tmp/teste-dd.bin
```

9. Divida o arquivo em partes menores:

```bash
split -b 1M ~/curso703/tmp/teste-dd.bin ~/curso703/tmp/parte-
ls -lh ~/curso703/tmp/parte-*
```

10. Use `xargs` em uma lista simples:

```bash
ls / | xargs -n 4
```

11. Registre um pipeline em arquivo com `tee`:

```bash
cut -d: -f1 /etc/passwd | tee ~/curso703/tmp/usuarios.txt | head
```

#### Checkpoint com Goose

1. Inicie ou retome uma sessão com o Goose:

```bash
goose session
```

2. Durante esta parte, escolha apenas **um** dos prompts abaixo para evitar consumo desnecessário da cota da API.

**Opção 1**:

```text
Não execute comandos.

Explique este pipeline em até 5 linhas:

cut -d: -f7 /etc/passwd | sort | uniq

Diga o que cada etapa faz e qual informação final ele mostra.
```

**Opção 2**:

```text
Não execute comandos.

Explique este comando em até 5 linhas:

awk -F: '($3 >= 1000) {print $1}' /etc/passwd

Diga o que significa -F:, o que representa $3 e qual é o objetivo do comando.
```

**Opção 3**:

```text
Não execute comandos.

Explique de forma curta a diferença entre >, >>, 2>, 2>&1 e tee.
Use exemplos simples.
```

> Use a resposta para revisar a lógica do pipeline, não apenas para copiar uma explicação pronta.

Exemplo de resposta para a **opção 1**:

```text
Este pipeline faz o seguinte:

1. `cut -d: -f7 /etc/passwd`: extrai apenas a 7ª coluna do arquivo `/etc/passwd`, usando `:` como separador. Essa coluna normalmente indica o shell do usuário.
2. `sort`: ordena a lista de shells, preparando a saída para remoção de duplicidades.
3. `uniq`: remove entradas repetidas que aparecem em sequência.

Resultado final: mostra a lista de shells únicos utilizados pelos usuários cadastrados no sistema.
```

3. Para sair da sessão interativa do Goose, use o comando `exit`.

```bash
exit
```

#### Parte 3 - Criar e inspecionar arquivos de texto

1. Crie arquivos de exemplo:

```bash
cd ~/curso703/docs
echo "Maca" > frutas.txt
echo "Banana" >> frutas.txt
echo "Laranja" >> frutas.txt
echo "Maracuja" >> frutas.txt
echo "Laranja" >> frutas.txt

echo "Couve" > verduras.txt
echo "Alface" >> verduras.txt
echo "Espinafre" >> verduras.txt
echo "Agriao" >> verduras.txt
echo "Rucula" >> verduras.txt
```

2. Depois execute:

```bash
cat frutas.txt
tac frutas.txt
cat -n frutas.txt
head -n 3 frutas.txt
tail -n 2 frutas.txt
wc -l frutas.txt
wc -w frutas.txt
wc -c frutas.txt
sort frutas.txt | uniq
sort frutas.txt | uniq -d
paste frutas.txt verduras.txt
nl verduras.txt
```

3. Faça também alguns testes simples com `tr` e `less`:

```bash
echo "Frase com espacos" | tr ' ' '_'
echo "Frase com espacos" | tr ' ' '\n'
less frutas.txt
```

> Tecle `q` para liberar o terminal.

#### Objetivo

* Consolidar redirecionamentos e uso de `tee`;
* Reforçar pipes e filtros administrativos;
* Trabalhar leitura, contagem, deduplicação e combinação de arquivos;
* Conectar tratamento de texto com uso real do terminal.

## Comandos sequenciais e códigos de retorno

Você pode encadear comandos de formas diferentes:

* `;` executa independentemente do resultado;
* `&&` executa o próximo só se o anterior funcionar;
* `||` executa o próximo só se o anterior falhar.

#### Exemplos

```bash
mkdir -p ~/curso703/teste ; ls ~/curso703/teste
mkdir -p ~/curso703/teste && echo "ok"
ls /naoexiste || echo "falhou"
```

## Variável `$?`

Mostra o código de retorno do último comando.

```bash
ls /etc
echo $?
ls /naoexiste
echo $?
```

## `watch`

`watch` continua extremamente útil para administração Linux, especialmente para observar alterações repetitivas sem ficar relançando o comando manualmente.

#### Exemplos

```bash
watch -n 2 "ip -br addr"
watch -n 2 "ss -lntp"
watch -n 5 "ls -lh ~/curso703/tmp"
```

#### Leitura prática

Ele é muito útil para:

* acompanhar criação de arquivos;
* observar porta em escuta;
* acompanhar mudanças em interface, diretório ou processo.

### LAB 3.5 - Testar comandos sequenciais, códigos de retorno e `watch`

Neste **laboratório** você vai validar o comportamento dos operadores de sequência, observar códigos de retorno e acompanhar mudanças repetitivas no sistema.

1. Execute:

```bash
ls /etc ; echo "fim"
ls /etc && echo "comando bem-sucedido"
ls /naoexiste || echo "houve falha"
```

2. Teste o retorno:

```bash
ls /etc
echo $?
ls /naoexiste
echo $?
```

3. Registre:

* Quando o código foi `0`;
* Quando foi diferente de `0`;
* Em que situação `&&` e `||` foram úteis.

4. Agora use `watch` em um cenário simples.

Em um terminal:

```bash
watch -n 2 "ls -lh ~/curso703/tmp"
```

Em outro terminal, abra uma nova guia no Cloud Shell, acesse novamente a instância e execute:

```bash
gcloud compute ssh sysadmin-ops-server --zone=us-central1-c
```

```bash
touch ~/curso703/tmp/watch1.txt
sleep 3
touch ~/curso703/tmp/watch2.txt
sleep 3
rm -f ~/curso703/tmp/watch1.txt
```

> Use `Ctrl + C` para encerrar o `watch`.

#### Objetivo

* Validar sucesso e falha de comandos;
* Reforçar leitura de código de retorno;
* Introduzir monitoramento rápido e visual com `watch`;
* Preparar terreno mental para troubleshooting futuro.

#### Checkpoint com Goose

1. Após concluir o LAB, inicie ou retome uma sessão com o Goose:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1**:

```text
Não execute comandos.

Explique de forma curta a diferença entre ;, && e || no Bash.

Depois explique o papel do código de retorno $?.
```

**Opção 2**:

```text
Não execute comandos.

Explique em poucas linhas para que serve o comando watch e por que ele é útil em troubleshooting Linux.
```

> Se ocorrer erro de limite de uso da API, siga normalmente. O uso do Goose aqui é complementar.

Exemplo de resposta para a **opção 2**:

```text
O comando `watch` executa um comando repetidamente em intervalos regulares, exibindo a saída atualizada na tela.

Ele é útil em troubleshooting porque permite acompanhar mudanças sem repetir o comando manualmente.

Exemplos de uso:
- acompanhar arquivos sendo criados em um diretório;
- observar mudanças em interfaces de rede;
- verificar portas em escuta;
- acompanhar alterações em processos ou uso de recursos.
```

3. Para sair da sessão interativa do Goose, use o comando `exit`.

```bash
exit
```

4. Para desconectar da instância e voltar ao Cloud Shell, execute o comando `exit`.

```bash
exit
```

5. Já de volta ao Cloud Shell, desligue a instância de operações.

```bash
gcloud compute instances stop sysadmin-ops-server --zone=us-central1-c
```

#### Resumo da aula

* Nesta aula, você consultou ajuda local e documentação usando comandos como `help`, `man`, `whatis`, `apropos`, `type`, `whereis`, `which` e `command -v`;
* Leu e acompanhou arquivos de texto com comandos como `cat`, `tac`, `head`, `tail`, `wc`, `nl`, `less` e `tail -f`;
* Pesquisou arquivos, diretórios e padrões com `find`, `grep` e `locate`;
* Criou e comparou links simbólicos e hard links;
* Praticou redirecionamentos, pipes e filtros para tratar saídas do terminal;
* Usou comandos de tratamento de texto como `grep`, `cut`, `awk`, `sort`, `uniq`, `tr`, `paste`, `xargs`, `tee`, `split` e `dd`;
* Testou códigos de retorno, comandos sequenciais e monitoramento simples com `watch`;
* Usou o **Goose** de forma pontual para revisar pipelines, redirecionamentos, códigos de retorno e `watch`;
* Preparou uma base sólida para troubleshooting, leitura de logs e automação nas próximas aulas.
