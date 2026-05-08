#!/usr/bin/env/ python

""" Uma possível implementação de corretor ortográfico no idioma português brasileiro.
    
    O script requer um argumento via linha de comando (sys.argv[1]) que é o arquivo
    alvo a ser validado.

    O script realiza uma varredura palavra por palavra e verifica sua ortografia.

    Caso ele encontrar alguma inconsistência, será gerado um arquivo de saída
    chamado 'changes.txt' com as palavras encontradas e a sugestão para correção.

    O script dá suporte para palavras a serem ignoradas - o arquivo com a coleçao de 
    palavras deverá ter o nome 'hunspell.ignore'.

    Para fins da esteira, caso seja encontrado algum erro de ortografia, o exit code será 1. 
    
    Requisitos:
        - Arquivos do corretor ortográfico ptBR:  https://pt-br.libreoffice.org/assets/Uploads/PT-BR-Documents/VERO/ptBR-2013-10-30AOC-2.zip
        - Corretor ortográfico Hunspell: hunspell.github.io
        - Arquivo hunspell.ignore
        - pacotes python-dev e libhunspell-dev 
        
"""

import hunspell
import sys
from os import path

def main() :
    corretor_ortografico = hunspell.HunSpell('pt_BR.dic', 'pt_BR.aff')
    
    changes = ''
    line_counter = 0
    chars = '()[],.`<>|\/:^&*;'

    try:
        with open('hunspell.ignore', 'r') as i:
            ignore = i.read().split()
    
    except FileNotFoundError:
        print(" *** arquivo hunspell.ignore não encontrado ***")
    try:
        with open(sys.argv[1], 'r') as f:
            original = f.readlines()
    except FileNotFoundError as err:
        print(" *** arquivo {} não encontrado ***".format(sys.argv[1]))
    
    else:

        for linha in original:
            line_counter += 1
            for palavra in linha.split():
                if palavra not in ignore:
                    if corretor_ortografico.spell(palavra.strip(chars)) == False:
                        sugestao = corretor_ortografico.suggest(palavra)
                        if len(sugestao) != 0:
                            changes += "linha: {} - original: {} - sugestão: {}\n".format(line_counter,palavra,sugestao[0]) 
                        else:
                            changes += "linha: {} - original: {} - sugestão: sem sugestão\n".format(line_counter,palavra) 
    if len(changes) != 0:
        print('Arquivo:', path.abspath(sys.argv[1]))
        print(changes)
        exit(1)
    exit()

if __name__ == '__main__':
    main()

__author__ = "Guilherme Zanelato Corrêa"
__credits__ = ["Yago Ésquines", "William Welter", "Rauny", "Hector Vido"]
__license__ = "GPL"
__version__ = "0.1"
__maintainer__ = "Guilherme Zanelato Corrêa"
__email__ = "guilherme.zanelato@4linux.com.br"
__status__ = "em desenvolvimento"
    
