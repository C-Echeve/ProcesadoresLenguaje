algoritmo pruebaContinuar;
    ent i: entero;
{Prec: verdadero}
    var
        j: entero;
    fvar;

    i := 0;
    j := 0;
    mientras i < 5 hacer
        i := i + 1;

        si i = 3 ->
            continuar
        fsi;

        j := i + j
    fmientras
{Post: verdadero}
falgoritmo.