#ifndef NOMBRESDESIMBOLOS_H
#define NOMBRESDESIMBOLOS_H

#include "literal.h"

typedef enum nombreDeSimbolo {
	CONSTANTE,
    VARIABLE,
    TEMPORAL
} NombreDeSimbolo;

typedef struct variable {
    // Ambito
    // ...
} Variable;

typedef LiteralT Constante;

extern const char* stringNombreSimbolo[];

#endif
