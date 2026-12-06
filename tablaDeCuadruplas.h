#ifndef TABLA_DE_CUADRUPLAS_H
#define TABLA_DE_CUADRUPLAS_H

#include <stdio.h>
#include "tablaDeSimbolos.h"

#define MAX_CUADRUPLAS 100
#define SIN_OPERANDO (-1)

#define OP_COPIA ":="
#define OP_INPUT "input"
#define OP_OUTPUT "output"

#define OP_SUMA_ENTERA "+int"
#define OP_SUMA_REAL "+real"

#define OP_RESTA_ENTERA "-int"
#define OP_RESTA_REAL "-real"

#define OP_PRODUCTO_ENTERO "*int"
#define OP_PRODUCTO_REAL "*real"

#define OP_DIVISION_REAL "/real"
#define OP_DIVISION_ENTERA "div"
#define OP_MODULO_ENTERO "mod"

#define OP_NEGACION_ENTERA "uminus-int"
#define OP_NEGACION_REAL "uminus-real"

#define OP_ENTERO_A_REAL "inttoreal"

typedef struct {
    char *operador;
    int operando1;
    int operando2;
    int resultado;
} Cuadrupla;


typedef struct {
    int numCuadruplas;
    Cuadrupla tabla[MAX_CUADRUPLAS];
} TablaDeCuadruplas;

typedef struct {
    int posiciones[MAX_CUADRUPLAS];
    int cantidad;
} ListaSaltos;

void nuevaTablaDeCuadruplas(TablaDeCuadruplas *tabla);


int gen(TablaDeCuadruplas *tabla, char *operador,
        int operando1, int operando2, int resultado);

/* Las posiciones son indices de cuadruplas de salto pendientes. */
void backpatch(TablaDeCuadruplas *tabla, const int posiciones[], int cantidad, int destino);
ListaSaltos makelist(int posicion);
ListaSaltos merge(ListaSaltos primera, ListaSaltos segunda);

void escribeCodigoIntermedio(FILE *f, const TablaDeCuadruplas *tabla, const TablaDeSimbolos *simbolos);

#endif
