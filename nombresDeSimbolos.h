#ifndef NOMBRESDESIMBOLOS_H
#define NOMBRESDESIMBOLOS_H

#include "literal.h"

typedef enum nombreDeSimbolo {
	CONSTANTE,
    VARIABLE,
    TEMPORAL
} NombreDeSimbolo;

extern const char* stringNombreSimbolo[];

#endif
