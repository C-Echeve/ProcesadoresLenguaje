 //Archivo: parser.y
 //Autores: Carlos Echeverria Laborda y Jialiang Chen || Grupo 2.7
 //Fecha inicio: 19/10/2026
 //Fecha fin: -


 //PARTE 1: ZONA DE DECLARACIONES
 //PARTE 1.1: Constantes manifiestas y codigo necesario para el .c 

%{
	// Headers standard necesarios
	#include <stdio.h> //Para poder escribir en el terminal
	#include <stdlib.h> //Para usar exit()
	#include <string.h> //Para trabajar con cadenas de caracteres
	
	#include "nombresDeTipos.h"
	#include "tipo.h"
	#include "listaDeIdentificadores.h"
	#include "literal.h"
	#include "tablaDeSimbolos.h"
	#include "tradExpresiones.h"
	#include "tablaDeCuadruplas.h"

	int yylex(); // Usamos la funcion que se crea gracias a flex
	void yyerror(char *); // Prototipo de una funcion necesaria
	extern FILE* yyin; // Usamos la varible de Flex en la que viene la entrada
	TablaDeSimbolos ts; // Se guardan las constantes
	TablaDeCuadruplas tc;

	#define YYDEBUG 1 //Permite activar el modo Debugg de Bison
%}


 //PARTE 2.1: Declaracion de los tokens del lenguaje y declaracion de los tipos del
 // union en los que flex nos enviara el valor asociado a los tokens multivaluados

 // 2.1.1 Palabras reservadas
%token accion_TK
%token algoritmo_TK
%token booleano_TK
%token cadena_TK
%token caracter_TK
%token const_TK
%token continuar_TK
%token de_TK
%token dev_TK
%token ent_TK
%token entero_TK
%token e_s_TK
%token faccion_TK
%token falgoritmo_TK
%token fconst_TK
%token ffuncion_TK
%token fmientras_TK
%token fpara_TK
%token fsi_TK
%token ftipo_TK
%token ftupla_TK
%token funcion_TK
%token fvar_TK
%token hacer_TK
%token hasta_TK
%token mientras_TK
%token para_TK
%token real_TK
%token ref_TK
%token sal_TK
%token si_TK
%token tabla_TK
%token tipo_TK
%token tupla_TK
%token var_TK

 // 2.1.2 Literales
%token <literal> literal_TK

 // 2.1.3 Identificador
%token <cadena> identificador_TK

 // 2.1.4 Operadores aritméticos
%token suma_TK
%token resta_TK
%token producto_TK
%token division_TK
%token mod_TK
%token div_TK

 // 2.1.5 Operadores lógicos y relacionales
%token no_TK
%token o_TK
%token y_TK
%token igual_TK
%token distinto_TK
%token mayor_estricto_TK
%token menor_estricto_TK
%token mayor_igual_TK
%token menor_igual_TK

 // 2.1.6 Operadores de asignación y definición
%token asignacion_TK
%token definicion_tipo_var_TK
%token subrango_TK

 // 2.1.7 Símbolos delimitadores y separadores
%token composicion_secuencial_TK
%token separador_TK
%token punto_TK
%token parentesis_apertura_TK
%token parentesis_cierre_TK
%token inicio_array_TK
%token fin_array_TK

 // 2.1.8 Otros tokens
%token comentario_TK
%token entonces_TK
%token si_no_si_TK


 //PARTE 2.2: Definiciones de prioridades

 // 2.2.1 Operadores lógicos
%left o_TK
%left y_TK
%right no_TK

 // 2.2.2 Operadores relacionales
%left igual_TK
%left distinto_TK
%left mayor_estricto_TK
%left menor_estricto_TK
%left mayor_igual_TK
%left menor_igual_TK

 // 2.2.3 Operadores aritméticos
%left suma_TK resta_TK
%left producto_TK division_TK div_TK mod_TK
%right UMINUS UPLUS


 //PARTE 2.3: Creamos el union necesario para valores de flex y traducciones de bison

%union{
	char* cadena;
	Tipo tipo;
	ListaIdentificadores lista_id;
	LiteralT literal;
	int entero;
	TradExpresiones expresion;
	ListaSaltos saltos;
}

 //PARTE 2.4: Asignacion de traducciones a las variables

%type <lista_id> lista_id
%type <lista_id> lista_d_var
%type <lista_id> cabecera_alg decl_ent_sal decl_sal
%type <tipo> d_tipo
%type <expresion> expresion
%type <expresion> operando
%type <entero> M
%type <saltos> N
%type <saltos> bloque_alg bloque instrucciones instruccion alternativa lista_opciones iteracion it_cota_exp it_cota_fija

%%

desc_algoritmo : algoritmo_TK identificador_TK composicion_secuencial_TK cabecera_alg bloque_alg falgoritmo_TK punto_TK {
			backpatch(&tc, $5.posiciones, $5.cantidad, tc.numCuadruplas);
			for (int i = 0; i < $4.numIds; i++) {
				int pos = buscaSimbolo(&ts, $4.ids[i]);
				gen(&tc, OP_OUTPUT, pos, SIN_OPERANDO, SIN_OPERANDO);
			}
		}
	;
cabecera_alg : decl_globales decl_a_f decl_ent_sal comentario_TK {
			$$ = $3;
		}
	;
bloque_alg : bloque comentario_TK {
			$$ = $1;
		}
	;
decl_globales : /*empty*/ {}
	| declaracion_tipo decl_globales {

		}
	| declaracion_cte decl_globales {

		}
	;
decl_a_f : /*empty*/ {}
	| accion_d decl_a_f {

		}
	| funcion_d decl_a_f {

		}
	;
bloque : declaraciones instrucciones {
			$$ = $2;
		}
	;
declaraciones : /*empty*/ {}
	| declaracion_tipo declaraciones {

		}
	| declaracion_cte declaraciones {

		}
	| declaracion_var declaraciones {

		}
	;

declaracion_tipo : tipo_TK lista_d_tipo ftipo_TK composicion_secuencial_TK {

		}
	;
declaracion_cte : const_TK lista_d_cte fconst_TK composicion_secuencial_TK {
			printf("COMPILADOR: Se han añadido las constantes a la tabla de simbolos\n");
		}
	;
declaracion_var : var_TK lista_d_var fvar_TK composicion_secuencial_TK {
			printf("COMPILADOR: Se han añadido las variables a la tabla de simbolos\n");
		}
	;

lista_d_tipo : /*empty*/ {}
	| identificador_TK igual_TK d_tipo composicion_secuencial_TK lista_d_tipo{

		}
	;
d_tipo : tupla_TK lista_campos ftupla_TK {

		}
	| tabla_TK inicio_array_TK expresion_t subrango_TK expresion_t fin_array_TK de_TK d_tipo {

		}
	;
d_tipo : identificador_TK {

		}
	| expresion_t subrango_TK expresion_t {

		}
	| ref_TK d_tipo {

		}
	| entero_TK {
			$$ = (Tipo){0};
			$$.clase = TIPO_SIMPLE;
			$$.nombre = ENTERO;
		}
	| booleano_TK {
			$$ = (Tipo){0};
			$$.clase = TIPO_SIMPLE;
			$$.nombre = BOOLEANO;
		}
	| caracter_TK {
			$$ = (Tipo){0};
			$$.clase = TIPO_SIMPLE;
			$$.nombre = CARACTER;
		}
	| real_TK {
			$$ = (Tipo){0};
			$$.clase = TIPO_SIMPLE;
			$$.nombre = REAL;
		}
	| cadena_TK {
			$$ = (Tipo){0};
			$$.clase = TIPO_SIMPLE;
			$$.nombre = CADENA;
		}				
	;

expresion_t : expresion {

		}
	;
lista_campos : /*empty*/ {}
	| identificador_TK definicion_tipo_var_TK d_tipo composicion_secuencial_TK lista_campos {

		}
	;

lista_d_cte : /*empty*/ {
		} 
	| identificador_TK igual_TK literal_TK composicion_secuencial_TK lista_d_cte {
			insertaConstante(&ts, $1, $3);
		}
	;
lista_d_var : /*empty*/ {
			$$.numIds = 0;
		}
	| lista_id definicion_tipo_var_TK d_tipo composicion_secuencial_TK lista_d_var {
			$$ = $5;
			for (int i = 0; i < $1.numIds; i++) {
				int pos = 0;
				while (pos < ts.numSimbolos && strcmp(ts.tabla[pos].nombre, $1.ids[i]) != 0) {
					pos++;
				}

				if (pos == ts.numSimbolos) {
					insertaVariable(&ts, $1.ids[i], $3);
				}

				int j = 0;
				while (j < $$.numIds && $$.ids[j] != ts.tabla[pos].nombre) {
					j++;
				}
				if (j == $$.numIds) {
					$$.ids[$$.numIds++] = ts.tabla[pos].nombre;
				}
			}

			// La parte derecha se reduce primero. Se antepone la declaracion actual.
			for (int i = $1.numIds - 1; i >= 0; i--) {
				int j = 0;
				while (strcmp($$.ids[j], $1.ids[i]) != 0) {
					j++;
				}
				char *nombre = $$.ids[j];
				for (int k = j; k > 0; k--) {
					$$.ids[k] = $$.ids[k - 1];
				}
				$$.ids[0] = nombre;
			}
		}
	;
lista_id : identificador_TK separador_TK lista_id {
			$$ = $3;
			insertarLista(&$$, $1);
			if ($$.numIds > $3.numIds) {
				char *nombre = $$.ids[$3.numIds];
				for (int i = $3.numIds; i > 0; i--) {
					$$.ids[i] = $$.ids[i - 1];
				}
				$$.ids[0] = nombre;
			}
		}
	| identificador_TK {
			$$.numIds = 0;
			insertarLista(&$$, $1);
		}
	;

decl_ent_sal : decl_ent {
			$$.numIds = 0;
		}
	| decl_ent decl_sal {
			$$ = $2;
		}
	| decl_sal {
			$$ = $1;
		}
	;
decl_ent : ent_TK lista_d_var {
			for (int i = 0; i < $2.numIds; i++) {
				int pos = buscaSimbolo(&ts, $2.ids[i]);
				gen(&tc, OP_INPUT, SIN_OPERANDO, SIN_OPERANDO, pos);
			}
		}
	;
decl_sal : sal_TK lista_d_var {
			$$ = $2;
		}
	;

M : /*empty*/ {
			$$ = tc.numCuadruplas;
		}
	;
N : /*empty*/ {
			$$ = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
		}
	;

expresion : expresion suma_TK expresion {
			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;

			Tipo tipo1 = $1.type;
			Tipo tipo2 = $3.type;
			Tipo tipo = (Tipo){0};

			NombreDeTipoT nTipo1 = tipo1.nombre;
			NombreDeTipoT nTipo2 = tipo2.nombre;

			tipo.clase = TIPO_SIMPLE;
			if ((nTipo1 == ENTERO) && (nTipo2 == ENTERO)) {
				tipo.nombre = ENTERO;
				int T = nuevoTemporal(&ts, tipo);
				$$.place = T;
				$$.type = tipo;
				gen(&tc, OP_SUMA_ENTERA, $1.place, $3.place, T);
			} else {
				tipo.nombre = REAL;
				int op1 = $1.place;
				int op2 = $3.place;

				if (nTipo1 == ENTERO) {
					op1 = nuevoTemporal(&ts, tipo);
					gen(&tc, OP_ENTERO_A_REAL, $1.place, SIN_OPERANDO, op1);
				}
				if (nTipo2 == ENTERO) {
					op2 = nuevoTemporal(&ts, tipo);
					gen(&tc, OP_ENTERO_A_REAL, $3.place, SIN_OPERANDO, op2);
				}

				int T = nuevoTemporal(&ts, tipo);
				$$.place = T;
				$$.type = tipo;
				gen(&tc, OP_SUMA_REAL, op1, op2, T);
			}
		}
	| expresion resta_TK expresion {
			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;

			Tipo tipo1 = $1.type;
			Tipo tipo2 = $3.type;
			Tipo tipo = (Tipo){0};

			NombreDeTipoT nTipo1 = tipo1.nombre;
			NombreDeTipoT nTipo2 = tipo2.nombre;

			tipo.clase = TIPO_SIMPLE;
			if ((nTipo1 == ENTERO) && (nTipo2 == ENTERO)) {
				tipo.nombre = ENTERO;
				int T = nuevoTemporal(&ts, tipo);
				$$.place = T;
				$$.type = tipo;
				gen(&tc, OP_RESTA_ENTERA, $1.place, $3.place, T);
			} else {
				tipo.nombre = REAL;
				int op1 = $1.place;
				int op2 = $3.place;

				if (nTipo1 == ENTERO) {
					op1 = nuevoTemporal(&ts, tipo);
					gen(&tc, OP_ENTERO_A_REAL, $1.place, SIN_OPERANDO, op1);
				}
				if (nTipo2 == ENTERO) {
					op2 = nuevoTemporal(&ts, tipo);
					gen(&tc, OP_ENTERO_A_REAL, $3.place, SIN_OPERANDO, op2);
				}

				int T = nuevoTemporal(&ts, tipo);
				$$.place = T;
				$$.type = tipo;
				gen(&tc, OP_RESTA_REAL, op1, op2, T);
			}
		}
	| expresion producto_TK expresion {
			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;

			Tipo tipo1 = $1.type;
			Tipo tipo2 = $3.type;
			Tipo tipo = (Tipo){0};

			NombreDeTipoT nTipo1 = tipo1.nombre;
			NombreDeTipoT nTipo2 = tipo2.nombre;

			tipo.clase = TIPO_SIMPLE;
			if ((nTipo1 == ENTERO) && (nTipo2 == ENTERO)) {
				tipo.nombre = ENTERO;
				int T = nuevoTemporal(&ts, tipo);
				$$.place = T;
				$$.type = tipo;
				gen(&tc, OP_PRODUCTO_ENTERO, $1.place, $3.place, T);
			} else {
				tipo.nombre = REAL;
				int op1 = $1.place;
				int op2 = $3.place;

				if (nTipo1 == ENTERO) {
					op1 = nuevoTemporal(&ts, tipo);
					gen(&tc, OP_ENTERO_A_REAL, $1.place, SIN_OPERANDO, op1);
				}
				if (nTipo2 == ENTERO) {
					op2 = nuevoTemporal(&ts, tipo);
					gen(&tc, OP_ENTERO_A_REAL, $3.place, SIN_OPERANDO, op2);
				}

				int T = nuevoTemporal(&ts, tipo);
				$$.place = T;
				$$.type = tipo;
				gen(&tc, OP_PRODUCTO_REAL, op1, op2, T);
			}
		}
	| expresion division_TK expresion {
			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;

			Tipo tipo1 = $1.type;
			Tipo tipo2 = $3.type;
			Tipo tipo = (Tipo){0};

			NombreDeTipoT nTipo1 = tipo1.nombre;
			NombreDeTipoT nTipo2 = tipo2.nombre;

			tipo.clase = TIPO_SIMPLE;
			tipo.nombre = REAL;

			int op1 = $1.place;
			int op2 = $3.place;

			if (nTipo1 == ENTERO) {
				op1 = nuevoTemporal(&ts, tipo);
				gen(&tc, OP_ENTERO_A_REAL, $1.place, SIN_OPERANDO, op1);
			}
			if (nTipo2 == ENTERO) {
				op2 = nuevoTemporal(&ts, tipo);
				gen(&tc, OP_ENTERO_A_REAL, $3.place, SIN_OPERANDO, op2);
			}

			int T = nuevoTemporal(&ts, tipo);
			$$.place = T;
			$$.type = tipo;
			gen(&tc, OP_DIVISION_REAL, op1, op2, T);

		}
	| expresion mod_TK expresion {
			Tipo tipo = (Tipo){0};
			tipo.clase = TIPO_SIMPLE;
			tipo.nombre = ENTERO;

			int T = nuevoTemporal(&ts, tipo);

			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;
			$$.place = T;
			$$.type = tipo;

			gen(&tc, OP_MODULO_ENTERO, $1.place, $3.place, T);
		}
	| expresion div_TK expresion {
			Tipo tipo = (Tipo){0};
			tipo.clase = TIPO_SIMPLE;
			tipo.nombre = ENTERO;

			int T = nuevoTemporal(&ts, tipo);

			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;
			$$.place = T;
			$$.type = tipo;

			gen(&tc, OP_DIVISION_ENTERA, $1.place, $3.place, T);
		}
	| parentesis_apertura_TK expresion parentesis_cierre_TK {
			$$ = $2;
		}
	| operando {
			$$ = $1;
			// Si operando era booleano
			if (($$.type.nombre == BOOLEANO) && ($$.place >= 0) && ($$.verdaderos.cantidad == 0) && ($$.falsos.cantidad == 0)) {
				LiteralT literalTrue = nuevoLiteralBooleano(VERDADERO);
				int posLiteral = buscaLiteral(&ts, literalTrue);
				if(posLiteral == -1) {
					char nTrue[32];
					generaNombreLiteral(nTrue, sizeof nTrue);
					char *pTrue = strdup(nTrue);
					insertaConstante(&ts, pTrue, literalTrue);
					posLiteral = buscaSimbolo(&ts, pTrue);
				}
				$$.verdaderos = makelist(gen(&tc, "if=", $$.place, posLiteral, SIN_OPERANDO));
				$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
			}
		}
	| literal_TK {
			LiteralT literal = $1;
			NombreDeTipoT tipoDelValor = literal.tipoDelValor;
			LiteralT nuevoLiteral;

			if (tipoDelValor == BOOLEANO) {
				nuevoLiteral = nuevoLiteralBooleano(literal.valor.valorBooleano);
			} else if (tipoDelValor == CADENA) {
				nuevoLiteral = nuevoLiteralCadena(literal.valor.valorCadena);
			} else if (tipoDelValor == CARACTER) {
				nuevoLiteral = nuevoLiteralCaracter(literal.valor.valorCaracter);
			} else if (tipoDelValor == ENTERO) {
				nuevoLiteral = nuevoLiteralEntero(literal.valor.valorEntero);
			} else {
				nuevoLiteral = nuevoLiteralReal(literal.valor.valorReal);
			}

			int posLiteral = buscaLiteral(&ts, nuevoLiteral);
			if(posLiteral == -1) {
				char nombre[32];
				generaNombreLiteral(nombre, sizeof nombre);
				char *nombreLiteral = strdup(nombre);
				insertaConstante(&ts, nombreLiteral, nuevoLiteral);
				posLiteral = buscaSimbolo(&ts, nombreLiteral);
			}

			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;
			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = tipoDelValor;
			$$.place = posLiteral;

			if ($$.type.nombre == BOOLEANO) {
				LiteralT literalTrue = nuevoLiteralBooleano(VERDADERO);
				int posLiteral = buscaLiteral(&ts, literalTrue);
				if(posLiteral == -1) {
					char nTrue[32];
					generaNombreLiteral(nTrue, sizeof nTrue);
					char *pTrue = strdup(nTrue);
					insertaConstante(&ts, pTrue, literalTrue);
					posLiteral = buscaSimbolo(&ts, pTrue);
				}

				$$.verdaderos = makelist(gen(&tc, "if=", $$.place, posLiteral, SIN_OPERANDO));
				$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
			}
		}
	| resta_TK expresion %prec UMINUS {
			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;
			$$.type = $2.type;
			$$.place = nuevoTemporal(&ts, $$.type);
			char *op = OP_NEGACION_ENTERA;
			if ($$.type.nombre == REAL) {
				op = OP_NEGACION_REAL;
			}
			gen(&tc, op, $2.place, SIN_OPERANDO, $$.place);
		}
	| suma_TK expresion %prec UPLUS {
			$$ = $2;
		}
	| expresion y_TK M expresion {
			backpatch(&tc, $1.verdaderos.posiciones, $1.verdaderos.cantidad, $3);
			$$ = $4;
			$$.falsos = merge($1.falsos, $4.falsos);
		}
	| expresion o_TK M expresion {
			backpatch(&tc, $1.falsos.posiciones, $1.falsos.cantidad, $3);
			$$ = $4;
			$$.verdaderos = merge($1.verdaderos, $4.verdaderos);
		}
	| no_TK expresion {
			$$ = $2;
			$$.verdaderos = $2.falsos;
			$$.falsos = $2.verdaderos;
		}
	| expresion menor_estricto_TK expresion {
			$$.place = -1;
			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = BOOLEANO;
			$$.verdaderos = makelist(gen(&tc, "if<", $1.place, $3.place, SIN_OPERANDO));
			$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
		}
	| expresion mayor_estricto_TK expresion {
			$$.place = -1;
			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = BOOLEANO;
			$$.verdaderos = makelist(gen(&tc, "if>", $1.place, $3.place, SIN_OPERANDO));
			$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
		}
	| expresion igual_TK expresion {
			$$.place = -1;
			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = BOOLEANO;
			$$.verdaderos = makelist(gen(&tc, "if=", $1.place, $3.place, SIN_OPERANDO));
			$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
		}
	| expresion distinto_TK expresion {
			$$.place = -1;
			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = BOOLEANO;
			$$.verdaderos = makelist(gen(&tc, "if<>", $1.place, $3.place, SIN_OPERANDO));
			$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
		}
	| expresion mayor_igual_TK expresion {
			$$.place = -1;
			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = BOOLEANO;
			$$.verdaderos = makelist(gen(&tc, "if>=", $1.place, $3.place, SIN_OPERANDO));
			$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
		}
	| expresion menor_igual_TK expresion {
			$$.place = -1;
			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = BOOLEANO;
			$$.verdaderos = makelist(gen(&tc, "if<=", $1.place, $3.place, SIN_OPERANDO));
			$$.falsos = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));
		}
	| funcion_ll {
			TradExpresiones traduccion = {0};
			traduccion.place = -1;
			$$ = traduccion;
		}
	;

operando : identificador_TK {
			int posIdentificador = buscaSimbolo(&ts, $1);
			$$.verdaderos.cantidad = 0;
			$$.falsos.cantidad = 0;
			if (posIdentificador < 0) {
				$$.place = -1;
				$$.type = (Tipo){0};
			} else {
				$$.place = posIdentificador;
				$$.type = ts.tabla[posIdentificador].tipo;
				if (ts.tabla[posIdentificador].simb == CONSTANTE) {
					$$.type.clase = TIPO_SIMPLE;
					$$.type.nombre = ts.tabla[posIdentificador].valor.tipoDelValor;
				}
			}
		}
	| operando punto_TK identificador_TK {
			TradExpresiones traduccion = {0};
			traduccion.place = -1;
			$$ = traduccion;
		}
	| operando inicio_array_TK expresion fin_array_TK {
			TradExpresiones traduccion = {0};
			traduccion.place = -1;
			$$ = traduccion;
		}
	| operando ref_TK {
			TradExpresiones traduccion = {0};
			traduccion.place = -1;
			$$ = traduccion;
		}
	;

instrucciones : instruccion composicion_secuencial_TK M instrucciones {
			backpatch(&tc, $1.posiciones, $1.cantidad, $3);
			$$ = $4;
			for (int i = 0; i < $1.cantContinuar; i++) {
				$$.posContinuar[$$.cantContinuar++] = $1.posContinuar[i];
			}
		}
	| instruccion {
			$$ = $1;
		}
	;
instruccion : continuar_TK {
			ListaSaltos saltos = {0};
			saltos.posContinuar[0] = gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO);
			saltos.cantContinuar = 1;
			$$ = saltos;
		}
	| asignacion {
			$$ = (ListaSaltos){0};
		}
	| alternativa {
			$$ = $1;
		}
	| iteracion {
			$$ = $1;
		}
	| accion_ll {
			$$ = (ListaSaltos){0};
		}
	;
asignacion : operando asignacion_TK expresion {
			// Para expresiones booleanas
			if ($1.type.nombre == BOOLEANO && ($3.verdaderos.cantidad > 0 || $3.falsos.cantidad > 0)) {
				LiteralT literalTrue = nuevoLiteralBooleano(VERDADERO);
            	LiteralT literalFalse = nuevoLiteralBooleano(FALSO);

				int posTrue = buscaLiteral(&ts, literalTrue);
				if(posTrue == -1) {
					char nTrue[32];
					generaNombreLiteral(nTrue, sizeof nTrue);
					char *pTrue = strdup(nTrue);
					insertaConstante(&ts, pTrue, literalTrue);
					posTrue = buscaSimbolo(&ts, pTrue);
				}
				
				int posFalse = buscaLiteral(&ts, literalFalse);
				if(posFalse == -1) {
					char nFalse[32];
					generaNombreLiteral(nFalse, sizeof nFalse);
					char *pFalse = strdup(nFalse);
					insertaConstante(&ts, pFalse, literalFalse);
					posFalse = buscaSimbolo(&ts, pFalse);
				}

				backpatch(&tc, $3.verdaderos.posiciones, $3.verdaderos.cantidad, tc.numCuadruplas);
				gen(&tc, OP_COPIA, posTrue, SIN_OPERANDO, $1.place);
				gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, tc.numCuadruplas + 2);

				backpatch(&tc, $3.falsos.posiciones, $3.falsos.cantidad, tc.numCuadruplas);
				gen(&tc, OP_COPIA, posFalse, SIN_OPERANDO, $1.place);

			} else { // Para expresiones aritmeticas
				int origen = $3.place;
				if ($1.type.nombre == REAL && $3.type.nombre == ENTERO) {
					origen = nuevoTemporal(&ts, $1.type);
					gen(&tc, OP_ENTERO_A_REAL, $3.place, SIN_OPERANDO, origen);
				}
				gen(&tc, OP_COPIA, origen, SIN_OPERANDO, $1.place);
			}
		}
	;
alternativa : si_TK expresion entonces_TK M instrucciones N M lista_opciones fsi_TK {
			backpatch(&tc, $2.verdaderos.posiciones, $2.verdaderos.cantidad, $4);
			backpatch(&tc, $2.falsos.posiciones, $2.falsos.cantidad, $7);
			backpatch(&tc, $6.posiciones, $6.cantidad, tc.numCuadruplas);
			$$ = merge($5, $8);
		}
	;
lista_opciones : /*empty*/ {
			$$.cantidad = 0;
		}
	| si_no_si_TK expresion entonces_TK M instrucciones N M lista_opciones {
			backpatch(&tc, $2.verdaderos.posiciones, $2.verdaderos.cantidad, $4);
			backpatch(&tc, $2.falsos.posiciones, $2.falsos.cantidad, $7);
			backpatch(&tc, $6.posiciones, $6.cantidad, tc.numCuadruplas);
			$$ = merge($5, $8);
		}
	;
iteracion : it_cota_fija {
			$$ = $1;
		}
	| it_cota_exp {
			$$ = $1;
		}
	;
it_cota_exp : mientras_TK M expresion hacer_TK M instrucciones fmientras_TK {
			backpatch(&tc, $3.verdaderos.posiciones, $3.verdaderos.cantidad, $5);
			backpatch(&tc, $6.posContinuar, $6.cantContinuar, $2);
			if ($6.cantidad != 0) {
				backpatch(&tc, $6.posiciones, $6.cantidad, $2);
			} else {
				gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, $2);
			}
			$$ = $3.falsos;
			$$.cantContinuar = 0;
		}
	;
it_cota_fija : para_TK identificador_TK asignacion_TK expresion hasta_TK expresion N hacer_TK M instrucciones fpara_TK {
			int contador = buscaSimbolo(&ts, $2);
			int cota = nuevoTemporal(&ts, $6.type);

			LiteralT nuevoLiteral = nuevoLiteralEntero(1);
			int posLiteral = buscaLiteral(&ts, nuevoLiteral);
			if(posLiteral == -1) {
				char nombre[32];
				generaNombreLiteral(nombre, sizeof nombre);
				char *nombreUno = strdup(nombre);
				insertaConstante(&ts, nombreUno, nuevoLiteral);
				posLiteral = buscaSimbolo(&ts, nombreUno);
			}

			backpatch(&tc, $10.posiciones, $10.cantidad, tc.numCuadruplas);
			gen(&tc, OP_SUMA_ENTERA, contador, posLiteral, contador);
			ListaSaltos vuelta = makelist(gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, SIN_OPERANDO));

			backpatch(&tc, $7.posiciones, $7.cantidad, tc.numCuadruplas);
			gen(&tc, OP_COPIA, $6.place, SIN_OPERANDO, cota);
			gen(&tc, OP_COPIA, $4.place, SIN_OPERANDO, contador);

			backpatch(&tc, vuelta.posiciones, vuelta.cantidad, tc.numCuadruplas);
			$$ = makelist(gen(&tc, "if>", contador, cota, SIN_OPERANDO));
			$$.cantContinuar = 0;
			gen(&tc, "goto", SIN_OPERANDO, SIN_OPERANDO, $9);
		}
	;

accion_d : accion_TK a_cabecera bloque faccion_TK {

		}
	;
funcion_d : funcion_TK f_cabecera bloque dev_TK expresion ffuncion_TK {

		}
	;
a_cabecera : identificador_TK parentesis_apertura_TK d_par_form parentesis_cierre_TK composicion_secuencial_TK {

		}
	;
f_cabecera : identificador_TK parentesis_apertura_TK lista_d_var parentesis_cierre_TK dev_TK d_tipo composicion_secuencial_TK {

		}
	;
d_par_form : /*empty*/ {

		} 
	| d_p_form composicion_secuencial_TK d_par_form {

		}
	;
d_p_form : ent_TK lista_id definicion_tipo_var_TK d_tipo {

		}
	| sal_TK lista_id definicion_tipo_var_TK d_tipo {

		}
	| e_s_TK lista_id definicion_tipo_var_TK d_tipo {

		}
	;

accion_ll : identificador_TK parentesis_apertura_TK l_ll parentesis_cierre_TK {

		}
	;
funcion_ll : identificador_TK parentesis_apertura_TK l_ll parentesis_cierre_TK {

		}
	;
l_ll : expresion separador_TK l_ll {

		}
	| expresion {

		}
	;
%%


 //PARTE 3:  CODIGO ADICIONAL

int main(int argc, char **argv){
	++argv, --argc;
	if (argc > 0)
		yyin = fopen(argv[0], "r");
	else
		yyin = stdin;

	nuevaTablaDeSimbolos(&ts);
	nuevaTablaDeCuadruplas(&tc);

	int res = yyparse();
	if (res != 0) {
		return EXIT_FAILURE;
	}

	imprimeTablaDeSimbolos(ts);
	muestraCodigoTresDirecciones(&tc, &ts);

	return EXIT_SUCCESS;
}

void yyerror(char * s){
	printf("\tBISON: ERROR, %s\n", s);
}
