algoritmo prueba_completa;
	ent
		n: entero;
		activo: booleano;
	sal
		suma: entero;
		media: real;
		es_mayor: booleano;
{ Prec: n > 0 }
	const
		LIMITE = 10;
	fconst;
	var
		i: entero;
	fvar;
	i := 0;
	suma := 0;
	mientras i < n y activo hacer
		si i mod 2 = 0 ->
			suma := suma + i
		[] i mod 2 <> 0 ->
			suma := suma + 1
		fsi;
		i := i + 1
	fmientras;
	si n > 0 ->
		media := suma / n
	[] n <= 0 ->
		media := 0.0
	fsi;
	es_mayor := suma >= LIMITE
{ Post: cierto }
falgoritmo.