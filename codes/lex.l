%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "yacc.tab.h"
%}

%%

"EIGENVAL"             { return EIGENVAL; }
"EIGENVEC"             { return EIGENVEC; }
"INVERSE"              { return INVERSE; }
"print"                { return PRINT; }

"?"                    { return '?'; }

"["                    { return'['; }
"]"                    { return']'; }
"("                    { return'('; }  
")"                    { return')'; }
","                    { return','; }
";"                    { return';'; }
"+"                    { return'+'; }
"-"                    { return'-'; }
"*"                    { return'*'; }
"|"                    { return'|'; }
"'"                    { return'\''; }
"="                    { return'='; }

-?[0-9]+(\.[0-9]+)?    { yylval.val = atof(yytext); return NUMBER; }

[a-zA-Z_][a-zA-Z0-9_]* { 
    yylval.str = strdup(yytext); 
    return IDENT; 
}

[ \t]                  { }
"\n"                   { return '\n'; }
.                      { printf("Invalid Character: %s\n",yytext); }

%%

int yywrap() {
    return 1;
}