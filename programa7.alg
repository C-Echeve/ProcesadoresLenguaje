algoritmo pruebasBooleanos;
    ent x, i: entero;
    sal b1, b2: entero; res: booleano;
{Prec: verdadero}
    var
        flag1, flag2: booleano;
    fvar;
    x := 1;
    i := 2;

    // Punto 2: asignaciones directas de literales booleanos
    flag1 := verdadero;
    flag2 := falso;

    // Punto 1: booleanos en expresiones logicas y bucles/condicionales
    si flag1 y no flag2 ->
        b1 := 10
    fsi;

    mientras flag1 o falso hacer
        flag1 := falso;
        b2 := 20
    fmientras;

    // Punto 3: literal booleano en contexto sin control de flujo (lee $$.place)
    res := verdadero
{Post: verdadero}
falgoritmo.