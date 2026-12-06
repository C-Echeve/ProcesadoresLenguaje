compilador: parser.tab.o lex.yy.o listaDeIdentificadores.o literal.o tablaDeSimbolos.o tablaDeCuadruplas.o nombresDeTipos.o nombresDeSimbolos.o
	gcc parser.tab.o lex.yy.o listaDeIdentificadores.o literal.o tablaDeSimbolos.o tablaDeCuadruplas.o nombresDeTipos.o nombresDeSimbolos.o -lfl -o compilador

all: compilador

parser.tab.c parser.tab.h: parser.y
	bison -d -v -t parser.y

parser.tab.o: parser.tab.c parser.tab.h listaDeIdentificadores.h literal.h tablaDeSimbolos.h tipo.h nombresDeTipos.h nombresDeSimbolos.h tradExpresiones.h tablaDeCuadruplas.h
	gcc -c parser.tab.c

lex.yy.o: scanner.l parser.tab.h literal.h nombresDeTipos.h tipo.h listaDeIdentificadores.h tradExpresiones.h tablaDeCuadruplas.h tablaDeSimbolos.h nombresDeSimbolos.h
	flex scanner.l
	gcc -c lex.yy.c

listaDeIdentificadores.o: listaDeIdentificadores.c listaDeIdentificadores.h
	gcc -c listaDeIdentificadores.c

literal.o: literal.c literal.h nombresDeTipos.h
	gcc -c literal.c

tablaDeSimbolos.o: tablaDeSimbolos.c tablaDeSimbolos.h literal.h tipo.h nombresDeTipos.h nombresDeSimbolos.h
	gcc -c tablaDeSimbolos.c

tablaDeCuadruplas.o: tablaDeCuadruplas.c tablaDeCuadruplas.h tablaDeSimbolos.h tipo.h literal.h nombresDeTipos.h nombresDeSimbolos.h
	gcc -c tablaDeCuadruplas.c

nombresDeTipos.o: nombresDeTipos.c nombresDeTipos.h
	gcc -c nombresDeTipos.c

nombresDeSimbolos.o: nombresDeSimbolos.c nombresDeSimbolos.h literal.h nombresDeTipos.h
	gcc -c nombresDeSimbolos.c

scanner: lex.yy.o

clean:
	rm -f compilador parser.tab.c parser.tab.h parser.output lex.yy.c parser.tab.o lex.yy.o listaDeIdentificadores.o literal.o tablaDeSimbolos.o tablaDeCuadruplas.o nombresDeTipos.o nombresDeSimbolos.o
