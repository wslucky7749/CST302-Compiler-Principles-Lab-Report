%{
#include <stdio.h>
#include <stdlib.h>
#include "mat_raw.h"

void yyerror(const char *s);
int yylex();
%}

%union {
    double val;
    double **matrix;
}

%token <val> NUMBER
%token EIGENVAL EIGENVEC
%type <matrix> matrix_expr

%left '+' '-'
%left '*'

%%

program: 
    program matrix_expr '\n' {
        int err = 0;
        printf("Result Matrix:\n");
        print_mat($2, 2 ,2 , &err);
        free_mat($2, 2);
        printf("\nEnter Next Operation or Ctrl + C to Exit:\n");
    }
    | program '\n'
    | ;

matrix_expr:
    '[' NUMBER ',' NUMBER ';' NUMBER ',' NUMBER ']' {
        int err = 0;
        double **m = zero_mat_raw(2, 2, &err);

        m[0][0]=$2;
        m[0][1]=$4;
        m[1][0]=$6;
        m[1][1]=$8;

        $$ = m;
    }
    
    | '(' matrix_expr ')' {
        $$ = $2; 
    }

    | matrix_expr '+' matrix_expr {
        int err = 0;
        $$ = add_mat_raw($1, $3, 2, 2, &err); 
        free_mat($1, 2);
        free_mat($3, 2);
    }

    | matrix_expr '-' matrix_expr {
        int err = 0;
        $$ = sub_mat_raw($1, $3, 2, 2, &err); 
        free_mat($1, 2);
        free_mat($3, 2);
    }

    | matrix_expr '*' matrix_expr {
        int err = 0;
        $$ = mul_mat_raw($1, $3, 2, 2, 2, &err); 
        free_mat($1, 2);
        free_mat($3, 2);
    }
    
    | '|' matrix_expr '|' {
        int err = 0;
        double result = det_mat_raw($2, 2, &err); 
        printf("\nDeterminant Evaluation: %f\n", result);
        $$ = $2;
    }
    | matrix_expr '\'' {
        int err = 0;
        $$ = trp_mat_raw($1, 2, 2, &err);
        free_mat($1, 2);
    }
    | EIGENVAL matrix_expr {
    int err = 0;
    print_eigen_mat_raw_2x2($2, 1, &err);
    $$=$2;
    }
    | EIGENVEC matrix_expr {
    int err = 0;
    print_eigen_mat_raw_2x2($2, 2, &err);
    $$=$2;
    };

%%

void yyerror(const char *s) {
    fprintf(stderr, "Grammar Error: %s\n",s);
}

int main() {
    printf("Welcome to Matrix Operation Compiler!\n");
    printf("This Compiler Currently Only Support 2x2 Matrix.\n");
    printf("Operation 1: Addition(+), Subtraction(-), Multiplication(*), Determinant(|[Matrix]|), Transpose([Matrix]')\n");
    printf("Operation 2: Eigenvalue(EIGENVAL[Matrix]), Eigenvector(EIGENVEC[Matrix])\n");
    printf("Enter Operation (Example: Addition: [1,2;3,4]+[5,6;7,8]):\n");
    return yyparse();
}