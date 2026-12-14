algoritmo pruebaContinuar;
    ent i: entero;
    sal j: entero;
{Prec: i < 5}
    var
        j: entero;
    fvar;

    j := 0;
    mientras i < 5 hacer
        i := i + 1;

        si i = 3 ->
            continuar
        fsi;

        j := i + j
    fmientras
{Post: i = 5 y j modificado}
falgoritmo.