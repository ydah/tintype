%{
#include <stdio.h>
static int add(int a, int b) { return a + b; }
%}

%union {
    int val;
}
%token <val> NUM
%token LF
%type  <val> expr
%left '+' '-'

%rule separated_list(sep, X) <val>
    : X                          { $$ = $1; }
    | separated_list(sep, X) sep X { $$ = add($1, $3); }
    ;

%%

program : /* Allow empty input */ %empty
        | program expr LF { printf("=> %d\n", $2); }
        ;
expr    : NUM
        | expr[left] '+' expr[right] { $$ = $left + $right; }
        | '(' expr ')'  { $$ = $2; }
        ;
