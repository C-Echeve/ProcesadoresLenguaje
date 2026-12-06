#include <stdio.h>
#include <string.h>
#include "tablaDeCuadruplas.h"

void nuevaTablaDeCuadruplas(TablaDeCuadruplas *tabla) {
    tabla->numCuadruplas = 0;
}

int gen(TablaDeCuadruplas *tabla, char *operador,
        int operando1, int operando2, int resultado) {
    int indice = tabla->numCuadruplas;
    if (indice >= MAX_CUADRUPLAS) {
        return -1;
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
        primera.posiciones[primera.cantidad++] = segunda.posiciones[i];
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

static void escribeCuadrupla(FILE *f, int n, Cuadrupla c, const TablaDeSimbolos *simbolos) {
    const char *op = c.operador;
    char textoA[32], textoB[32], textoResultado[32];
    const char *a = textoOperando(c.operando1, simbolos, textoA, sizeof textoA);
    const char *b = textoOperando(c.operando2, simbolos, textoB, sizeof textoB);
    const char *resultado = textoOperando(c.resultado, simbolos,
        textoResultado, sizeof textoResultado);

    fprintf(f, "%d ", n);
    if (strcmp(op, OP_COPIA) == 0) {
        fprintf(f, "%s := %s\n", resultado, a);
    } else if (strcmp(op, "goto") == 0 || strncmp(op, "if", 2) == 0) {
        if (strcmp(op, "goto") == 0) {
            fprintf(f, "goto");
        } else {
            fprintf(f, "if %s %s %s goto", a, op + 2, b);
        }
        if (c.resultado != SIN_OPERANDO) {
            fprintf(f, " %d", c.resultado + 1);
        }
        fputc('\n', f);
    } else if (strcmp(op, "=[]") == 0) {
        fprintf(f, "%s := %s[%s]\n", resultado, a, b);
    } else if (strcmp(op, "[]=") == 0) {
        fprintf(f, "%s[%s] := %s\n", resultado, b, a);
    } else if (strcmp(op, OP_INPUT) == 0) {
        fprintf(f, "input %s\n", resultado);
    } else if (strcmp(op, OP_OUTPUT) == 0) {
        fprintf(f, "output %s\n", a);
    } else if (c.operando2 == SIN_OPERANDO) {
        fprintf(f, "%s := %s %s\n", resultado, textoOperador(op), a);
    } else {
        fprintf(f, "%s := %s %s %s\n", resultado, a, textoOperador(op), b);
    }
}

void escribeCodigoIntermedio(FILE *f, const TablaDeCuadruplas *tabla, const TablaDeSimbolos *simbolos) {
    fprintf(f, "\nCodigo de tres direcciones:\n");
    for (int i = 0; i < tabla->numCuadruplas; i++) {
        escribeCuadrupla(f, i + 1, tabla->tabla[i], simbolos);
    }
}
