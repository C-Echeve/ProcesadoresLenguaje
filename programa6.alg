algoritmo paraAnidado;
    ent n, m: entero;
    sal total: entero;
{Prec: n >= 0 y m >= 0}
    var
        i, j: entero;
    fvar;
    total := 0;
    para i := 1 hasta n hacer
        para j := 1 hasta m hacer
            total := total + 1
        fpara
    fpara
{Post: total = n * m}
falgoritmo.