#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include "tablaDeSimbolos.h"


void nuevaTablaDeSimbolos(TablaDeSimbolos * pts) {
    pts->numSimbolos = 0;
}

bool insertaVariable(TablaDeSimbolos * pts, char * pidentificador, Tipo tipo) {
    Celda c = {0};
    int i = 0;
    while (i < pts->numSimbolos && strcmp(pidentificador, pts->tabla[i].nombre)) {
        i += 1;
    }
    if (i < pts->numSimbolos) {
        printf("Ya existe una variable llamada %s\n", pidentificador);
        return false;
    }
    else {
        size_t capacidad = sizeof(pts->tabla) / sizeof(pts->tabla[0]);
        if (i >= capacidad) {
            printf("No hay memoria para una celda de la tabla de simbolos");
            exit(1);
        } 
        c.nombre = pidentificador;
        c.tipo = tipo;
        c.simb = VARIABLE;

        pts->tabla[i] = c;
        pts->numSimbolos += 1;
        return true;
    }
}

bool insertaConstante(TablaDeSimbolos * pts, char * pnombre, LiteralT literal) {
    Celda c = {0};
    int i = 0;
    while (i < pts->numSimbolos && strcmp(pnombre, pts->tabla[i].nombre)) {
        i += 1;
    }
    if (i < pts->numSimbolos) {
        printf("Ya existe una constante llamada %s\n", pnombre);
        return false;
    }
    else {
        size_t capacidad = sizeof(pts->tabla) / sizeof(pts->tabla[0]);
        if (i >= capacidad) {
            printf("No hay memoria para una celda de la tabla de simbolos");
            exit(1);
        } 
        c.nombre = pnombre;
        c.valor = literal;
        c.simb = CONSTANTE;

        pts->tabla[i] = c;
        pts->numSimbolos += 1;
        return true;
    }
}

int contadorTemporales = 0;

int nuevoTemporal(TablaDeSimbolos *pts, Tipo tipo) {
    char nombre[30];
    contadorTemporales += 1;
    snprintf(nombre, sizeof nombre, "#T%d", contadorTemporales);
    char *nombreTemporal = strdup(nombre);
    if (nombreTemporal == NULL) {
        return -1;
    }

    if (!insertaVariable(pts, nombreTemporal, tipo)) {
        free(nombreTemporal);
        return -1;
    }

    int index = pts->numSimbolos - 1;
    pts->tabla[index].simb = TEMPORAL;
    return index;
}

int contadorLiterales = 0;

void generaNombreLiteral(char *nombre, size_t tam) {
    snprintf(nombre, tam, "#literal%d", contadorLiterales);
    contadorLiterales += 1;
}

bool comparaLiterales(LiteralT a, LiteralT b) {
    if (a.tipoDelValor != b.tipoDelValor) {
        return false;
    }

    if (a.tipoDelValor == BOOLEANO) {
        return a.valor.valorBooleano == b.valor.valorBooleano;
    }
    else if (a.tipoDelValor == CADENA) {
        if ((a.valor.valorCadena == NULL) || (b.valor.valorCadena == NULL)){
            return a.valor.valorCadena == b.valor.valorCadena;
        }
        return strcmp(a.valor.valorCadena, b.valor.valorCadena) == 0;
    }
    else if (a.tipoDelValor == CARACTER) {
        return a.valor.valorCaracter == b.valor.valorCaracter;
    }
    else if (a.tipoDelValor == ENTERO) {
        return a.valor.valorEntero == b.valor.valorEntero;
    }
    else if (a.tipoDelValor == REAL) {
        return a.valor.valorReal == b.valor.valorReal;
    }
    return false;
}

int buscaLiteral(TablaDeSimbolos *pts, LiteralT literal) {
    int i = 0;
    while (i < pts->numSimbolos) {
        if ((pts->tabla[i].simb == CONSTANTE) && (strncmp(pts->tabla[i].nombre, "#literal", 8) == 0)) {
            if (comparaLiterales(pts->tabla[i].valor, literal)) {
                return i;
            }
        }
        i += 1;
    }  
    return -1;
}

int buscaSimbolo(TablaDeSimbolos *pts, char *pnombre) {
    int i = 0;
    while (i < pts->numSimbolos && strcmp(pnombre, pts->tabla[i].nombre)) {
        i += 1;
    }
    if (i < pts->numSimbolos) {
        return i;
    }    
    else {
        printf("No se ha declarado ningun simbolo llamada %s\n", pnombre);
        return -1;
    }
}

void modificaTipo(TablaDeSimbolos *pts, int posicion, Tipo newTipo) {
    if ((posicion < 0) || (posicion >= pts->numSimbolos)) {
        printf("Posicion del simbolo a modificar incorrecta %d\n", posicion);
        return;
    }
    pts->tabla[posicion].tipo = newTipo;
}

void imprimeTablaDeSimbolos(TablaDeSimbolos ts){
    if (ts.numSimbolos == 0) { 
        printf("La tabla de simbolos está vacía\n");
    }
    else {
        printf("El contenido de la tabla de simbolos es:\n");
        printf("%-15s %-15s %-15s %s\n", "Nombre", "TipoSimbolo", "Tipo", "Valor");
        int i = 0;
        while (i < ts.numSimbolos){
            int enumNombreSimbolo = ts.tabla[i].simb;
            const char* nombreSimbolo = stringNombreSimbolo[enumNombreSimbolo];

            const char* nombreTipo;
            int enumNombreTipo;
            if (enumNombreSimbolo == CONSTANTE) {
                enumNombreTipo = ts.tabla[i].valor.tipoDelValor;
                nombreTipo = stringNombreTipo[enumNombreTipo];
            }
            else {
                if (ts.tabla[i].tipo.clase == TIPO_SIMPLE) {
                    enumNombreTipo = ts.tabla[i].tipo.nombre;
                    nombreTipo = stringNombreTipo[enumNombreTipo];
                } else {
                    nombreTipo = ts.tabla[i].tipo.nombreTipo;
                } 
            }

            const char *nombre = ts.tabla[i].nombre;
            char nombreTemporal[32];
            if (enumNombreSimbolo == TEMPORAL && strncmp(nombre, "#T", 2) == 0) {
                snprintf(nombreTemporal, sizeof nombreTemporal, "t%s", nombre + 2);
                nombre = nombreTemporal;
            }
            printf("%-15s %-15s %-15s ", nombre, nombreSimbolo, nombreTipo);

            if (enumNombreSimbolo == CONSTANTE) {
                escribeLiteral(ts.tabla[i].valor);
            }
            else {
                printf("-----");
            }
            printf("\n");
            i += 1;
        }
    }
}
