
# Editores de texto, shell e ambiente operacional

**Competências da aula**

* Editar arquivos com mais segurança usando **nano** e **vim**;
* Compreender o uso básico do `vim`, seus modos de operação, comandos de navegação, edição, busca, salvamento e saída;
* Criar uma configuração inicial do editor com `~/.vimrc`;
* Comparar versões de arquivos com `diff -u` e conhecer o uso do `vimdiff`;
* Aplicar boas práticas de edição segura em arquivos de configuração;
* Entender variáveis básicas do shell, variáveis locais, variáveis exportadas e o uso de `export` e `unset`;
* Ajustar o ambiente de trabalho com aliases, função simples, prompt e arquivos como `~/.bashrc`;
* Personalizar o terminal de forma simples, produtiva e legível;
* Usar o **Goose** de forma objetiva, opcional e controlada para revisar sintaxe, comandos, aliases, prompt e arquivos de configuração.

## Projeto da aula

Nesta aula, você vai preparar melhor o seu ambiente de trabalho como administrador Linux. Isso inclui editar arquivos com **nano** e **vim**, ajustar variáveis e aliases do shell, personalizar o terminal e aplicar boas práticas antes de alterar arquivos de configuração.

O foco principal da aula continua sendo a prática manual no terminal. O **Goose** será usado apenas em checkpoints específicos para revisar conceitos, explicar comandos e reforçar a interpretação das configurações.

> A criação de scripts Bash, parâmetros, testes condicionais, validações e automações será aprofundada na aula de **Backup, automação e agendamento**, quando o Shell Script será usado para resolver uma tarefa operacional real.

## Editores de texto no GNU/Linux

Em administração Linux, editar arquivos é uma atividade constante. Você vai alterar arquivos de configuração, revisar logs, ajustar variáveis, documentar procedimentos e preparar o ambiente de trabalho.

Por isso, dominar pelo menos dois editores é extremamente útil:

* um editor simples e direto, para edição rápida;
* um editor mais poderoso, voltado para produtividade.

Neste curso, você vai trabalhar com:

* **nano**: editor simples e prático;
* **vim**: editor mais poderoso e muito usado por administradores Linux.

## Editor Nano

O **nano** é um editor de texto baseado em terminal, simples de usar e com modo de edição direto. Ele é muito útil quando você precisa alterar rapidamente um arquivo sem entrar na lógica modal do `vim`.

#### Abrindo um arquivo com o nano

```bash
nano arquivo.txt
```

Se o arquivo não existir, ele será criado.

#### Atalhos importantes do nano

* `Ctrl + O` -> salva o arquivo;
* `Ctrl + X` -> sai do editor;
* `Ctrl + K` -> recorta a linha atual;
* `Ctrl + U` -> cola a linha recortada;
* `Ctrl + W` -> busca texto;
* `Ctrl + G` -> ajuda do editor;
* `Ctrl + C` -> mostra posição do cursor;
* `Ctrl + R` -> abre outro arquivo ou insere conteúdo de outro arquivo;
* `Ctrl + Y` -> sobe uma página;
* `Ctrl + V` -> desce uma página.

#### Quando usar o nano

Use o **nano** quando você precisar:

* editar algo rapidamente;
* alterar um arquivo pequeno;
* trabalhar com menos atrito no terminal;
* fazer uma correção simples sem depender de recursos mais avançados.

### LAB 4.1 - Criar e editar um arquivo com nano

Neste **laboratório** você vai usar o **nano** para criar e editar um arquivo simples na **instância de operações**.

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

6. Uma vez logado na instância, garanta que a estrutura base do curso existe:

```bash
mkdir -p ~/curso703/{logs,tmp,docs,backup,config}
```

7. Crie um arquivo de anotações:

```bash
nano ~/curso703/docs/anotacoes-aula04.txt
```

8. Digite um conteúdo como este:

```text
Curso 703
Aula 04
Primeiros testes com nano
```

9. Salve com `Ctrl + O`.

10. Saia com `Ctrl + X`.

11. Verifique o conteúdo:

```bash
cat ~/curso703/docs/anotacoes-aula04.txt
```

#### Objetivo

* Criar e editar um arquivo simples com `nano`;
* Praticar salvamento e saída do editor;
* Registrar uma anotação inicial da Aula 04.

## Editor Vim

O **vim** é um dos editores mais usados por administradores Linux. Ele é poderoso, rápido e extremamente eficiente quando você domina seus modos de operação.

Ao contrário do nano, o vim funciona principalmente com dois modos:

* **modo de comandos**;
* **modo de edição**.

#### Abrindo um arquivo com o vim

```bash
vim arquivo.txt
```

Ou diretamente um arquivo de configuração real:

```bash
vim /etc/arquivo.conf
```

## Modos do vim

#### Modo de comandos

É o modo padrão ao abrir o editor. Nele, as teclas executam ações sobre o arquivo.

#### Modo de edição

É o modo em que você digita e altera o conteúdo do texto.

#### Entrando no modo de edição

* `i` -> entra no modo de edição na posição atual;
* `a` -> entra no modo de edição após o cursor;
* `o` -> cria nova linha abaixo e entra em edição;
* `O` -> cria nova linha acima e entra em edição;
* `A` -> vai ao fim da linha e entra em edição.

#### Voltando ao modo de comandos

* `Esc`

#### Comandos básicos para salvar e sair

No modo de comandos:

* `:w` -> salva;
* `:q` -> sai;
* `:wq` -> salva e sai;
* `:q!` -> sai sem salvar.

#### Comandos úteis de edição

* `yy` -> copia a linha atual;
* `dd` -> apaga a linha atual;
* `p` -> cola;
* `u` -> desfaz;
* `x` -> apaga um caractere.

#### Comandos úteis de navegação e busca

* `gg` -> vai ao início do arquivo;
* `G` -> vai ao final;
* `0` -> vai ao início da linha;
* `$` -> vai ao fim da linha;
* `/texto` -> busca texto;
* `n` -> próximo resultado da busca;
* `N` -> resultado anterior da busca.

#### Comandos úteis de visualização

* `:set number` -> mostra números de linha;
* `:set nonumber` -> oculta números de linha;
* `:help` -> ajuda do vim;
* `Ctrl + G` -> mostra nome do arquivo e posição atual.

#### Quando usar o vim

Use o **vim** quando você precisar:

* editar arquivos de configuração com mais eficiência;
* navegar rapidamente por arquivos maiores;
* copiar, apagar ou repetir ações com mais produtividade;
* ganhar fluidez na operação por terminal.

### LAB 4.2 - Criar, explorar comandos do vim e configurar um `.vimrc` simples

Neste **laboratório** você vai usar o **vim** para editar um arquivo simples, praticar comandos úteis e aplicar uma configuração básica no editor.

1. Execute:

```bash
vim ~/curso703/docs/teste-vim.txt
```

2. Pressione `i` para entrar em edição.

3. Digite:

```text
Primeiros testes com vim
Curso Linux System Administrator
Aula 04
```

4. Pressione `Esc`.

5. Digite:

```vim
:wq
```

6. Verifique o arquivo:

```bash
cat ~/curso703/docs/teste-vim.txt
```

### Explorar comandos úteis do vim

Neste trecho do **laboratório** você vai praticar alguns comandos típicos do vim.

1. Abra o arquivo:

```bash
vim ~/curso703/docs/teste-vim.txt
```

2. Dentro do vim, teste:

* `gg`;
* `G`;
* `yy`;
* `p`;
* `dd`;
* `u`;
* `/Curso`;
* `n`;
* `:set number`;
* `:set nonumber`.

3. Salve e saia com:

```vim
:wq
```

## O arquivo de configuração do vim

O vim pode ser personalizado por arquivos de configuração.

Em muitos sistemas, há um arquivo global como:

```bash
/etc/vim/vimrc
```

E o usuário também pode ter um arquivo pessoal:

```bash
~/.vimrc
```

Esse arquivo permite definir preferências como:

* habilitar coloração de sintaxe;
* ativar números de linha;
* ajustar indentação;
* definir comportamento do editor.

### Exemplo simples de `~/.vimrc`

```bash
set number
syntax on
set expandtab
set tabstop=2
set shiftwidth=2
```

## Indentação no vim

As opções `expandtab`, `tabstop` e `shiftwidth` ajudam quando você passa a editar arquivos de configuração com indentação consistente.

* `expandtab` -> converte tabulações em espaços;
* `tabstop=2` -> define como uma tabulação será exibida;
* `shiftwidth=2` -> define o tamanho da indentação usada pelo editor.

### Criar um `.vimrc` simples no usuário

Neste trecho do **laboratório** você vai criar uma personalização básica do vim.

```bash
cat > ~/.vimrc <<'EOF'
set number
syntax on
set expandtab
set tabstop=2
set shiftwidth=2
EOF
```

Depois teste:

```bash
vim ~/curso703/docs/teste-vim.txt
```

Observe se a numeração de linhas, a coloração e a indentação mais previsível foram aplicadas.

#### Objetivo

* Criar e editar um arquivo com `vim`;
* Praticar comandos básicos de navegação, edição e busca;
* Criar uma configuração inicial no arquivo `~/.vimrc`.

## Comparação de arquivos com `diff -u` e `vimdiff`

Para um sysadmin, comparar configuração antiga e nova é uma habilidade muito útil.

#### `diff -u`

Mostra diferenças em formato unificado:

```bash
diff -u arquivo-antigo.conf arquivo-novo.conf
```

Esse formato é bastante usado porque deixa claro o que foi removido, adicionado ou alterado.

#### `vimdiff`

Abre duas ou mais versões em comparação visual:

```bash
vimdiff arquivo-antigo.conf arquivo-novo.conf
```

O `vimdiff` é útil, mas nesta aula ele será tratado como recurso complementar. O comando principal será o `diff -u`.

#### Quando isso ajuda

* antes e depois de alterar um arquivo de configuração;
* comparação de backup com versão atual;
* revisão rápida de mudanças locais.

#### Boas práticas de edição de arquivos de configuração

Ao editar arquivos de configuração, a maior parte dos problemas não acontece porque o comando é difícil, mas porque a edição foi feita sem método.

### Práticas recomendadas

* leia o arquivo antes de alterar;
* entenda o contexto da configuração;
* faça backup antes da mudança;
* altere o mínimo necessário;
* compare antes e depois;
* valide o arquivo quando houver comando de teste;
* só então recarregue ou reinicie o serviço.

### Exemplo simples de backup antes de editar

```bash
sudo cp /etc/arquivo.conf /etc/arquivo.conf.bkp
```

### Edição segura

```bash
sudo nano /etc/arquivo.conf
```

ou:

```bash
sudo vim /etc/arquivo.conf
```

### Comparar antes e depois

Comparar o backup com a versão alterada ajuda muito:

```bash
diff -u /etc/arquivo.conf.bkp /etc/arquivo.conf
```

### LAB 4.3 - Comparar arquivos e editar configuração com segurança

Neste **laboratório** você vai comparar versões de arquivos e simular uma edição segura de configuração local.

1. Crie dois arquivos de configuração de exemplo:

```bash
cat > ~/curso703/config1.conf <<'EOF'
PORT=8080
MODE=dev
LOG_LEVEL=info
EOF

cat > ~/curso703/config2.conf <<'EOF'
PORT=8081
MODE=prod
LOG_LEVEL=warning
EOF
```

2. Compare com `diff`:

```bash
diff -u ~/curso703/config1.conf ~/curso703/config2.conf
```

3. Opcionalmente, compare com `vimdiff`:

```bash
vimdiff ~/curso703/config1.conf ~/curso703/config2.conf
```

> Para sair do `vimdiff`, use `:qa` e pressione `Enter`.

### Editar um arquivo de configuração com segurança

Neste trecho do laboratório você vai simular a edição segura de um arquivo de configuração local.

1. Crie um arquivo de exemplo:

```bash
mkdir -p ~/curso703/config
cat > ~/curso703/config/app.conf <<'EOF'
PORT=8080
MODE=dev
LOG_LEVEL=info
EOF
```

2. Faça backup:

```bash
cp ~/curso703/config/app.conf ~/curso703/config/app.conf.bkp
```

3. Edite com nano ou vim:

```bash
vim ~/curso703/config/app.conf
```

4. Altere o conteúdo para:

```text
PORT=8081
MODE=prod
LOG_LEVEL=warning
```

> Tecle ESC e depois :x para salvar e sair.

5. Compare os arquivos:

```bash
cat ~/curso703/config/app.conf
cat ~/curso703/config/app.conf.bkp
diff -u ~/curso703/config/app.conf.bkp ~/curso703/config/app.conf
```

#### Objetivo

* Introduzir comparação estruturada de configuração;
* Praticar backup antes de alteração;
* Comparar antes e depois de modificar um arquivo;
* Preparar-se para edição segura nas próximas aulas.

#### Checkpoint com Goose

1. Inicie ou retome uma sessão com o Goose:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1:**

```text
Não execute comandos.

Explique de forma curta a diferença entre nano, vim, diff -u e vimdiff no contexto de administração Linux.
```

**Opção 2:**

```text
Não execute comandos.

Revise esta sequência de edição segura e explique por que ela é importante:

1. Fazer backup do arquivo.
2. Editar com cuidado.
3. Comparar antes e depois com diff -u.
4. Validar antes de reiniciar um serviço.
```

**Opção 3:**

```text
Não execute comandos.

Explique em poucas linhas o que fazem estas opções do .vimrc:

set number
syntax on
set expandtab
set tabstop=2
set shiftwidth=2
```

> Se ocorrer erro de limite de uso da API, siga normalmente. O uso do Goose aqui é complementar.

Exemplo de resposta para a **opção 3**:

```text
Aqui está a explicação de cada opção:

*   **`set number`**: Exibe a numeração das linhas na lateral esquerda.
*   **`syntax on`**: Ativa o realce de sintaxe (coloração do código conforme a linguagem).
*   **`set expandtab`**: Converte a tecla Tab em espaços.
*   **`set tabstop=2`**: Define que um caractere de tabulação visualmente equivale a 2 espaços.
*   **`set shiftwidth=2`**: Define que a indentação automática (e os comandos de deslocamento) use 2 espaços.
```

3. Para sair da sessão interativa do Goose, use o comando `exit`.

```bash
exit
```

## Variáveis de ambiente

Variáveis são nomes associados a valores. Elas ajudam a armazenar informações que podem ser usadas pelo shell, por comandos e por programas.

#### Exemplos comuns

* `HOME`;
* `USER`;
* `SHELL`;
* `PATH`;
* `HOSTNAME`;
* `PWD`;
* `PS1`.

#### Consultando variáveis

```bash
echo $HOME
echo $USER
echo $SHELL
echo $PATH
echo $PWD
echo $PS1
```

## Variáveis locais e variáveis de ambiente

* **Variável local**: existe apenas no shell atual;
* **Variável de ambiente**: fica disponível para comandos e processos filhos, depois de ser exportada.

#### Criando uma variável local

```bash
MINHA_VARIAVEL="curso703"
echo $MINHA_VARIAVEL
```

#### Criando uma variável de ambiente

```bash
export AMBIENTE_CURSO="linux-admin"
echo $AMBIENTE_CURSO
```

#### Removendo variáveis

```bash
unset MINHA_VARIAVEL
unset AMBIENTE_CURSO
```

#### Visualizando variáveis de ambiente

O comando `env` mostra variáveis exportadas para o ambiente:

```bash
env | head
env | grep HOME
env | grep USER
env | grep SHELL
```

### LAB 4.4 - Trabalhar com variáveis básicas do shell

Neste **laboratório** você vai criar, exportar, consultar e remover variáveis simples no shell.

1. Consulte algumas variáveis já existentes:

```bash
echo $HOME
echo $USER
echo $SHELL
echo $PATH
echo $PWD
echo $PS1
```

2. Crie uma variável local:

```bash
AULA="aula04"
echo $AULA
```

3. Crie uma variável de ambiente:

```bash
export CURSO="703"
echo $CURSO
```

4. Verifique variáveis exportadas:

```bash
env | grep CURSO
env | grep HOME
```

5. Remova as variáveis criadas:

```bash
unset AULA
unset CURSO
```

6. Confirme a remoção:

```bash
echo $AULA
echo $CURSO
env | grep CURSO
```

#### Objetivo

* Consultar variáveis comuns do shell;
* Diferenciar variável local e variável exportada;
* Usar `export` e `unset`;
* Entender que variáveis influenciam o comportamento da sessão.

## Configurações do shell

Configurar o shell significa adaptar o ambiente de terminal para o seu modo de trabalho.

Entre os pontos mais comuns de configuração, estão:

* aliases;
* funções simples;
* prompt;
* variáveis de ambiente;
* caminhos adicionais no `PATH`.

### Arquivos comuns de configuração

Dependendo da distribuição e do contexto, você encontrará arquivos como:

* `~/.bashrc`;
* `~/.profile`;
* `~/.bash_profile`;
* `/etc/profile`.

Neste curso, para personalizações do usuário, vamos priorizar o uso de:

```bash
~/.bashrc
```

Quando necessário, o recarregamento do ambiente pode ser feito com:

```bash
source ~/.bashrc
```

ou:

```bash
. ~/.bashrc
```

### `source` e `.`

`source arquivo` e `. arquivo` fazem a mesma coisa no shell: carregam o conteúdo do arquivo na sessão atual, em vez de abrir um subprocesso novo.

## Aliases e funções úteis

Um **alias** permite criar um atalho para um comando.

Uma **função** permite definir um pequeno bloco reutilizável de comandos.

#### Exemplos de aliases

```bash
alias ll='ls -lh'
alias la='ls -la'
alias gs='grep -n --color=auto'
```

#### Exemplo de função simples

```bash
mkcd () {
  mkdir -p "$1" && cd "$1"
}
```

#### Remover aliases

```bash
unalias ll
```

## Tornando permanente

Para manter aliases e funções nas próximas sessões, adicione-os ao `~/.bashrc`.

### Personalização básica do terminal

Além de aliases, você pode ajustar o prompt do terminal para exibir informações úteis.

#### Valores úteis em `PS1`

* `\u` -> usuário;
* `\h` -> hostname;
* `\w` -> caminho completo do diretório atual;
* `\W` -> apenas o diretório atual;
* `\t` -> hora;
* `\d` -> data;
* `\$` -> mostra `$` para usuário comum e `#` para root.

#### Exemplo de prompt simples

```bash
export PS1='[\u@\h \W]\$ '
```

#### Exemplo com hora

```bash
export PS1='[\u@\h-\t \W]\$ '
```

#### Leitura prática

Prompt útil ajuda muito; prompt excessivamente enfeitado atrapalha. Em ambiente administrativo, legibilidade é mais importante do que estética.

### LAB 4.5 - Criar aliases, função simples e personalizar o prompt

Neste **laboratório** você vai adicionar aliases e uma função simples ao seu shell, além de testar personalizações temporárias no prompt.

1. Antes de editar, faça backup do arquivo `~/.bashrc`:

```bash
cp ~/.bashrc ~/.bashrc.bkp-aula04
```

2. Abra o arquivo:

```bash
nano ~/.bashrc
```

3. Adicione ao final:

```bash
alias ll='ls -lh'
alias la='ls -la'
alias c703='cd ~/curso703'

mkcd () {
  mkdir -p "$1" && cd "$1"
}
```

4. Salve o arquivo.

5. Compare com o backup:

```bash
diff -u ~/.bashrc.bkp-aula04 ~/.bashrc
```

6. Recarregue a configuração:

```bash
source ~/.bashrc
```

7. Teste os atalhos:

```bash
ll
la
c703
mkcd ~/curso703/teste-funcao
pwd
```

### Personalizar temporariamente o prompt

Neste trecho do laboratório você vai alterar o prompt apenas na sessão atual.

1. Execute:

```bash
export PS1='[\u@\h \W]\$ '
```

2. Navegue por alguns diretórios e observe a mudança:

```bash
cd ~
cd ~/curso703
cd ~/curso703/docs
```

3. Depois teste:

```bash
export PS1='[\u@\h-\t \W]\$ '
```

4. Restaure o ambiente recarregando o shell:

```bash
source ~/.bashrc
```

#### Objetivo

* Criar aliases úteis para o dia a dia;
* Criar uma função simples;
* Editar o `~/.bashrc` com backup;
* Comparar alterações com `diff -u`;
* Testar personalização temporária do prompt.

#### Checkpoint com Goose

1. Inicie ou retome uma sessão com o Goose:

```bash
goose session
```

2. Escolha apenas **um** dos prompts abaixo.

**Opção 1:**

```text
Não execute comandos.

Revise estes aliases e diga se fazem sentido para um ambiente de administração Linux:

alias ll='ls -lh'
alias la='ls -la'
alias c703='cd ~/curso703'
```

**Opção 2:**

```text
Não execute comandos.

Explique esta função linha por linha:

mkcd () {
  mkdir -p "$1" && cd "$1"
}
```

**Opção 3:**

```text
Não execute comandos.

Explique o que faz este prompt e quais informações ele mostra:

export PS1='[\u@\h \W]\$ '
```

> Se ocorrer erro de limite de uso da API, siga normalmente. O uso do Goose aqui é complementar.

Exemplo de resposta para a **opção 2**:

```text
Aqui está a explicação linha por linha:

1.  **`mkcd () {`**: Define a criação de uma função chamada `mkcd` (provavelmente uma abreviação de *make directory and cd*).
2.  **`mkdir -p "$1" && cd "$1"`**: Esta linha executa dois comandos em sequência:
    *   **`mkdir -p "$1"`**: Cria o diretório especificado no primeiro argumento (`$1`) passado para a função. A opção `-p` garante que pastas "pai" sejam criadas se não existirem e evita que o comando retorne erro caso a pasta já exista.
    *   **`&&`**: É um operador lógico. Ele garante que o segundo comando (`cd`) **só seja executado se** o primeiro (`mkdir`) for concluído com sucesso.
    *   **`cd "$1"`**: Entra no diretório que acabou de ser criado.
3.  **`}`**: Fecha o bloco de definição da função.

**Resumo:** A função serve para criar uma pasta e entrar nela imediatamente com um único comando.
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

* Nesta aula, você preparou melhor o ambiente de trabalho na **instância de operações**;
* Editou arquivos com **nano** e **vim**, entendendo a diferença entre um editor direto e um editor modal;
* Praticou comandos básicos do `vim`, como navegação, edição, busca, cópia, exclusão, salvamento e saída;
* Criou uma configuração inicial no `~/.vimrc`;
* Comparou arquivos com `diff -u` e conheceu o uso complementar do `vimdiff`;
* Simulou uma edição segura de configuração com backup e comparação antes/depois;
* Trabalhou com variáveis básicas do shell, variáveis locais, variáveis exportadas, `export` e `unset`;
* Ajustou o ambiente do usuário usando `~/.bashrc`;
* Criou aliases e uma função simples para aumentar a produtividade no terminal;
* Personalizou temporariamente o prompt com `PS1`;
* Usou o **Goose** de forma pontual para revisar comandos, configurações, aliases, prompt e boas práticas de edição;
* Preparou uma base mais produtiva e segura para as próximas aulas de administração Linux.
