algoritmo pruebaAritmetica;
    ent a, b: entero;
    sal precedencia, parentesis, negativo, cociente, resto: entero;
        divisionReal, mezcla: real;
{Prec: b <> 0}
    var
        x: entero;
    fvar;
    x := a + 2 * b;
    precedencia := x;
    parentesis := (a + 2) * b;
    negativo := -a * b;
    cociente := a div b;
    resto := a mod b;
    divisionReal := a / b;
    mezcla := a + 2.5
{Post: las salidas contienen los resultados de las operaciones}
falgoritmo.
