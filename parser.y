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
%right UMINUS UPLUS
%left suma_TK resta_TK
%left producto_TK division_TK div_TK mod_TK


 //PARTE 2.3: Creamos el union necesario para valores de flex y traducciones de bison

%union{
	char* cadena;
	Tipo tipo;
	ListaIdentificadores lista_id;
	LiteralT literal;
	int entero;
	TradExpresiones expresion;
}

 //PARTE 2.4: Asignacion de traducciones a las variables

%type <lista_id> lista_id
%type <tipo> d_tipo
%type <expresion> expresion
%type <expresion> operando

%%

desc_algoritmo : algoritmo_TK identificador_TK composicion_secuencial_TK cabecera_alg bloque_alg falgoritmo_TK punto_TK {

		}
	;
cabecera_alg : decl_globales decl_a_f decl_ent_sal comentario_TK {

		}
	;
bloque_alg : bloque comentario_TK {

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
			$$.clase = TIPO_SIMPLE;
			$$.nombre = ENTERO;
		}
	| booleano_TK {
			$$.clase = TIPO_SIMPLE;
			$$.nombre = BOOLEANO;
		}
	| caracter_TK {
			$$.clase = TIPO_SIMPLE;
			$$.nombre = CARACTER;
		}
	| real_TK {
			$$.clase = TIPO_SIMPLE;
			$$.nombre = REAL;
		}
	| cadena_TK {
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
	| identificador_TK igual_TK literal_TK {

		}
	;
lista_d_var : /*empty*/ {

		}
	| lista_id definicion_tipo_var_TK d_tipo composicion_secuencial_TK lista_d_var {
			// Asignar $3 (tipo) a todos los identificadores de $1 e incluirlos en la tabla de simbolos
			for (int i = 0; i < $1.numIds; i++) {
				insertaVariable(&ts, $1.ids[i], $3);
			}
		}
	;
lista_id : identificador_TK separador_TK lista_id {
			// Insertar identificador en TS
			$$ = $3;
			insertarLista(&$$, $1);
		}
	| identificador_TK {
			// Insertar identificador en TS
			$$.numIds = 0;
			insertarLista(&$$, $1);
		}
	;

decl_ent_sal : decl_ent {

		}
	| decl_ent decl_sal {

		}
	| decl_sal {

		}
	;
decl_ent : ent_TK lista_d_var {
			// inputVariable(&ts, $_);
		}
	;
decl_sal : sal_TK lista_d_var {
			// inputVariable(&ts, $_);
		}
	;

expresion : expresion suma_TK expresion {
			Tipo tipo1 = $1.type;
			Tipo tipo2 = $3.type;
			Tipo tipo;

			NombreDeTipoT nTipo1 = tipo1.nombre;
			NombreDeTipoT nTipo2 = tipo2.nombre;

			tipo.clase = TIPO_SIMPLE;
			if ((nTipo1 == ENTERO) && (nTipo2 == ENTERO)) {
				tipo.nombre = ENTERO;
			} else {
				tipo.nombre = REAL;
			}

			T = nuevoTemporal(&ts, tipo);

			$$.place = T;
			$$.type = tipo;

			if (tipo.nombre == ENTERO) {
				gen(&tc, OP_SUMA_ENTERA, $1.place, $3.place, T);
			} else {
				gen(&tc, OP_SUMA_REAL, $1.place, $3.place, T);
			}
		}
	| expresion resta_TK expresion {
			Tipo tipo1 = $1.type;
			Tipo tipo2 = $3.type;
			Tipo tipo;

			NombreDeTipoT nTipo1 = tipo1.nombre;
			NombreDeTipoT nTipo2 = tipo2.nombre;

			tipo.clase = TIPO_SIMPLE;
			if ((nTipo1 == ENTERO) && (nTipo2 == ENTERO)) {
				tipo.nombre = ENTERO;
			} else {
				tipo.nombre = REAL;
			}

			T = nuevoTemporal(&ts, tipo);

			$$.place = T;
			$$.type = tipo;

			if (tipo.nombre == ENTERO) {
				gen(&tc, OP_RESTA_ENTERA, $1.place, $3.place, T);
			} else {
				gen(&tc, OP_RESTA_REAL, $1.place, $3.place, T);
			}
		}
	| expresion producto_TK expresion {
			Tipo tipo1 = $1.type;
			Tipo tipo2 = $3.type;
			Tipo tipo;

			NombreDeTipoT nTipo1 = tipo1.nombre;
			NombreDeTipoT nTipo2 = tipo2.nombre;

			tipo.clase = TIPO_SIMPLE;
			if ((nTipo1 == ENTERO) && (nTipo2 == ENTERO)) {
				tipo.nombre = ENTERO;
			} else {
				tipo.nombre = REAL;
			}

			T = nuevoTemporal(&ts, tipo);

			$$.place = T;
			$$.type = tipo;

			if (tipo.nombre == ENTERO) {
				gen(&tc, OP_PRODUCTO_ENTERO, $1.place, $3.place, T);
			} else {
				gen(&tc, OP_PRODUCTO_REAL, $1.place, $3.place, T);
			}
		}
	| expresion division_TK expresion {
			Tipo tipo;
			tipo.clase = TIPO_SIMPLE;
			tipo.nombre = REAL;

			T = nuevoTemporal(&ts, tipo);

			$$.place = T;
			$$.type = tipo;

			gen(&tc, OP_DIVISION_REAL, $1.place, $3.place, T);

		}
	| expresion mod_TK expresion {
			Tipo tipo;
			tipo.clase = TIPO_SIMPLE;
			tipo.nombre = ENTERO;

			T = nuevoTemporal(&ts, tipo);

			$$.place = T;
			$$.type = tipo;

			gen(&tc, OP_MODULO_ENTERO, $1.place, $3.place, T);
		}
	| expresion div_TK expresion {
			Tipo tipo;
			tipo.clase = TIPO_SIMPLE;
			tipo.nombre = ENTERO;

			T = nuevoTemporal(&ts, tipo);

			$$.place = T;
			$$.type = tipo;

			gen(&tc, OP_DIVISION_ENTERA, $1.place, $3.place, T);
		}
	| parentesis_apertura_TK expresion parentesis_cierre_TK {
			$$ = $2;
		}
	| operando {
			$$ = $1;
		}
	| literal_TK {
			NombreDeTipoT tipoDelValor = literal.tipoDelValor;
			LiteralT nuevoLiteral;

			if (tipoDelValor == BOOLEANO) {
				nuevoLiteral = nuevoLiteralBooleano(literal.valor.valorBooleano);
			} else if (tipoDelValor == CADENA) {
				nuevoLiteral = nuevoLiteralCadena(literal.valor);
			} else if (tipoDelValor == CARACTER) {
				nuevoLiteral = nuevoLiteralCaracter(literal.valor);
			} else if (tipoDelValor == ENTERO) {
				nuevoLiteral = nuevoLiteralEntero(literal.valor);
			} else {
				nuevoLiteral = nuevoLiteralReal(literal.valor);
			}
			
			char * nombreLiteral = "literal";

			insertaConstante(&ts, nombreLiteral, newLiteral);

			$$.type.clase = TIPO_SIMPLE;
			$$.type.nombre = literal.tipoDelValor;

			int posIdentificador = buscaSimbolo(&ts, nombreLiteral);
			$$.place = posLiteral;

		}
	| resta_TK expresion %prec UMINUS {
			Tipo tipo;
			tipo.clase = TIPO_SIMPLE;
			tipo.nombre = $2.tipo.nombre;

			T = nuevoTemporal(&ts, tipo);

			$$.place = T;
			$$.type = tipo;

			if (tipo.nombre == ENTERO) {
				gen(&tc, OP_NEGACION_ENTERA, $1.place, $3.place, T);
			} else {
				gen(&tc, OP_NEGACION_REAL, $1.place, $3.place, T);
			}
		}
	| suma_TK expresion %prec UPLUS {
			$$ = $2;
		}
 	| expresion y_TK expresion {

		}
	| expresion o_TK expresion {

		}
	| no_TK expresion {

		}
	| expresion menor_estricto_TK expresion {

		}
	| expresion mayor_estricto_TK expresion {

		}
	| expresion igual_TK expresion {

		}
	| expresion distinto_TK expresion {

		}
	| expresion mayor_igual_TK expresion {

		}
	| expresion menor_igual_TK expresion {

		}
	| funcion_ll {

		}
	;

operando : identificador_TK {
			int posIdentificador = buscaSimbolo(&ts, $1);
			$$.place = posIdentificador;
			$$.type = ts.tabla[posIdentificador].tipo;
		}
	| operando punto_TK operando {

		}
	| operando inicio_array_TK expresion fin_array_TK {

		}
	| operando ref_TK {

		}
	;

instrucciones : instruccion composicion_secuencial_TK instrucciones {

		}
	| instruccion {

		}
	;
instruccion : continuar_TK {

		}
	| asignacion {

		}
	| alternativa {

		}
	| iteracion {

		}
	| accion_ll {

		}
	;
asignacion : operando asignacion_TK expresion {

		}
	;
alternativa : si_TK expresion entonces_TK instrucciones lista_opciones fsi_TK {

		}
	;
lista_opciones : /*empty*/ {

		}
	| si_no_si_TK expresion entonces_TK instrucciones lista_opciones {

		}
	;
iteracion : it_cota_fija {

		}
	| it_cota_exp {

		}
	;
it_cota_exp : mientras_TK expresion hacer_TK instrucciones fmientras_TK {

		}
	;
it_cota_fija : para_TK identificador_TK asignacion_TK expresion hasta_TK expresion hacer_TK instrucciones fpara_TK {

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
	#if defined YYDEBUG
	yydebug=1;
	#endif
	++argv, --argc;
	if (argc > 0)
		yyin = fopen(argv[0], "r");
	else
		yyin = stdin;
	nuevaTablaDeSimbolos(&ts);
	nuevaTablaDeCuadruplas(&tc);
	yyparse();
	imprimeTablaDeSimbolos(ts);

}

void yyerror(char * s){
	printf("\tBISON: ERROR, %s\n", s);
}
