#ifndef TABLA_DE_SIMBOLOS_H
#define TABLA_DE_SIMBOLOS_H

#include <stdbool.h>
#include "tipo.h"
#include "nombresDeSimbolos.h"
#include "literal.h"

typedef struct celda {
	char * nombre;
	Tipo tipo;
	NombreDeSimbolo simb;
	LiteralT valor;
} Celda;

typedef struct tablaDeSimbolos {
	int numSimbolos;
	Celda tabla[100];
} TablaDeSimbolos;

void nuevaTablaDeSimbolos(TablaDeSimbolos *);
bool insertaVariable(TablaDeSimbolos *, char *, Tipo);
bool insertaConstante(TablaDeSimbolos *, char *, LiteralT);
int nuevoTemporal(TablaDeSimbolos *, Tipo);
void generaNombreLiteral(char *, size_t);
int buscaLiteral(TablaDeSimbolos *, LiteralT);
int buscaSimbolo(TablaDeSimbolos *, char *);
void modificaTipo(TablaDeSimbolos *, int, Tipo);
void imprimeTablaDeSimbolos(TablaDeSimbolos);

#endif
