#ifndef TRADEXPRESIONES_H
#define TRADEXPRESIONES_H

#include "tipo.h"
#include "tablaDeCuadruplas.h"

typedef struct tradExpresiones {
    int place;
    Tipo type;
    ListaSaltos verdaderos;
    ListaSaltos falsos;
} TradExpresiones;

#endif
