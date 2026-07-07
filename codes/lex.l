%{
#include <stdio.h>
#include <stdlib.h>
#include "yacc.tab.h"
%}

%%
"EIGENVAL"             { return EIGENVAL; }
"EIGENVEC"             { return EIGENVEC; }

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
-?[0-9]+(\.[0-9]+)?    { yylval.val = atof(yytext); return NUMBER; }
[ \t]                  { }
"\n"                   { return '\n'; }
.                      { printf("Invalid Character: %s\n",yytext); }

%%

int yywrap() {
    return 1;
}
