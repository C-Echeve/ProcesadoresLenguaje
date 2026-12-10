algoritmo sumaPara;
    ent limite: entero;
    sal suma: entero;
{Prec: limite >= 0}
    var
        i: entero;
    fvar;
    suma := 0;
    para i := 1 hasta limite hacer
        suma := suma + i
    fpara
{Post: suma contiene la suma de 1 hasta limite}
falgoritmo.