#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tablaDeCuadruplas.h"

void nuevaTablaDeCuadruplas(TablaDeCuadruplas *tabla) {
    tabla->numCuadruplas = 0;
}

int gen(TablaDeCuadruplas *tabla, char *operador, int operando1, int operando2, int resultado) {
    int indice = tabla->numCuadruplas;
    if (indice >= MAX_CUADRUPLAS) {
        fprintf(stderr, "Se ha superado el límite de %d cuádruplas.\n", MAX_CUADRUPLAS);
        exit(EXIT_FAILURE);
    }

    tabla->tabla[indice] = (Cuadrupla){operador, operando1, operando2, resultado};
    tabla->numCuadruplas++;
    return indice;
}

void backpatch(TablaDeCuadruplas *tabla, const int posiciones[], int cantidad, int destino) {
    for (int i = 0; i < cantidad; i++) {
        tabla->tabla[posiciones[i]].resultado = destino;
    }
}

ListaSaltos makelist(int posicion) {
    ListaSaltos lista = {0};
    if (posicion >= 0) {
        lista.posiciones[0] = posicion;
        lista.cantidad = 1;
    }
    return lista;
}

ListaSaltos merge(ListaSaltos primera, ListaSaltos segunda) {
    for (int i = 0; i < segunda.cantidad; i++) {
        if (primera.cantidad < MAX_CUADRUPLAS) {
            primera.posiciones[primera.cantidad++] = segunda.posiciones[i];
        }
    }
    for (int i = 0; i < segunda.cantContinuar; i++) {
        if (primera.cantContinuar < MAX_CUADRUPLAS) {
            primera.posContinuar[primera.cantContinuar++] = segunda.posContinuar[i];
        }
    }
    return primera;
}

static const char *textoOperando(int posicion, const TablaDeSimbolos *simbolos,
        char texto[], size_t capacidad) {
    if (posicion < 0 || posicion >= simbolos->numSimbolos) {
        return "-";
    }
    const Celda *simbolo = &simbolos->tabla[posicion];
    if (simbolo->simb == TEMPORAL && strncmp(simbolo->nombre, "#T", 2) == 0) {
        snprintf(texto, capacidad, "t%s", simbolo->nombre + 2);
        return texto;
    }

    if (simbolo->simb == CONSTANTE && simbolo->nombre[0] == '#') {
        if (simbolo->valor.tipoDelValor == BOOLEANO) {
            if (simbolo->valor.valor.valorBooleano == VERDADERO) {
                return "verdadero";
            } else {
                return "falso";
            }
        }
        if (simbolo->valor.tipoDelValor == ENTERO) {
            snprintf(texto, capacidad, "%d", simbolo->valor.valor.valorEntero);
            return texto;
        }
        if (simbolo->valor.tipoDelValor == REAL) {
            snprintf(texto, capacidad, "%g", simbolo->valor.valor.valorReal);
            return texto;
        }
    }

    return simbolo->nombre;
}

static const char *textoOperador(const char *op) {
    if (strcmp(op, OP_SUMA_ENTERA) == 0 || strcmp(op, OP_SUMA_REAL) == 0) {
        return "+";
    }
    if (strcmp(op, OP_RESTA_ENTERA) == 0 || strcmp(op, OP_RESTA_REAL) == 0 ||
        strcmp(op, OP_NEGACION_ENTERA) == 0 || strcmp(op, OP_NEGACION_REAL) == 0) {
        return "-";
    }
    if (strcmp(op, OP_PRODUCTO_ENTERO) == 0 || strcmp(op, OP_PRODUCTO_REAL) == 0) {
        return "*";
    }
    if (strcmp(op, OP_DIVISION_REAL) == 0) {
        return "/";
    }
    return op;
}

static void muestraOperacion(int n, Cuadrupla c, const TablaDeSimbolos *simbolos) {
    const char *op = c.operador;
    char textoA[32], textoB[32], textoResultado[32];
    const char *a = textoOperando(c.operando1, simbolos, textoA, sizeof textoA);
    const char *b = textoOperando(c.operando2, simbolos, textoB, sizeof textoB);
    const char *resultado = textoOperando(c.resultado, simbolos,
        textoResultado, sizeof textoResultado);

    printf("%d ", n);
    if (strcmp(op, "goto") == 0 || strncmp(op, "if", 2) == 0) {
        if (strcmp(op, "goto") == 0) {
            printf("goto");
        } else {
            printf("if %s %s %s goto", a, op + 2, b);
        }
        if (c.resultado != SIN_OPERANDO) {
            printf(" %d", c.resultado + 1);
        }
        putchar('\n');
    } else if (strcmp(op, OP_INPUT) == 0 || strcmp(op, OP_OUTPUT) == 0) {
        const char *variable = a;
        if (strcmp(op, OP_INPUT) == 0) {
            variable = resultado;
        }
        printf("%s %s\n", op, variable);
    } else if (strcmp(op, "[]=") == 0) {
        printf("%s[%s] := %s\n", resultado, b, a);
    } else {
        printf("%s := ", resultado);
        if (strcmp(op, OP_COPIA) == 0) {
            printf("%s\n", a);
        } else if (strcmp(op, "=[]") == 0) {
            printf("%s[%s]\n", a, b);
        } else if (c.operando2 == SIN_OPERANDO) {
            printf("%s %s\n", textoOperador(op), a);
        } else {
            printf("%s %s %s\n", a, textoOperador(op), b);
        }
    }
}

void muestraCodigoTresDirecciones(const TablaDeCuadruplas *tabla, const TablaDeSimbolos *simbolos) {
    printf("\nCodigo de tres direcciones:\n");
    for (int i = 0; i < tabla->numCuadruplas; i++) {
        muestraOperacion(i + 1, tabla->tabla[i], simbolos);
    }
}
