%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "mat_raw.h"

void yyerror(const char *s);
int yylex();

// Structure to hold matrix with dimensions
typedef struct {
    double **data;
    int rows;
    int cols;
} MatrixInfo;

// Symbol Table
typedef struct {
    char *name;
    double **data;
    int rows;
    int cols;
} MatrixVar;

MatrixVar symbol_table[100];
int symbol_count = 0;

MatrixVar* find_var(char *name) {
    for (int i = 0; i < symbol_count; i++) {
        if (strcmp(symbol_table[i].name, name) == 0) {
            return &symbol_table[i];
        }
    }
    return NULL;
}

void add_var(char *name, double **data, int rows, int cols) {
    symbol_table[symbol_count].name = strdup(name);
    symbol_table[symbol_count].data = data;
    symbol_table[symbol_count].rows = rows;
    symbol_table[symbol_count].cols = cols;
    symbol_count++;
}

%}

%union {
    double val;
    char *str;
    double **matrix;
    struct { double **data; int rows; int cols; } mat_info;
}

%token <val> NUMBER
%token <str> IDENT
%token EIGENVAL EIGENVEC INVERSE PRINT

%type <mat_info> matrix_expr matrix_literal row_list row

%left '+' '-'
%left '*'
%nonassoc UMINUS

%%

program: 
    program statement '\n'
    | program '\n'
    | ;

statement:
    assignment
    | print_statement
    | eigenvalue_statement
    | eigenvector_statement
    | inverse_statement
    | expr_statement
    | help_statement
    ;

help_statement:
    '?' {
        printf("\n");
        printf("================================================================================\n");
        printf("                        MATRIX OPERATIONS COMPILER - HELP\n");
        printf("================================================================================\n");
        printf("\n");
        printf("  [BASIC OPERATIONS]\n");
        printf("  ------------------------------------------------------------------------------\n");
        printf("  1. Matrix Literal      : [1,2,3;4,5,6;7,8,9]\n");
        printf("  2. Addition            : A + B\n");
        printf("  3. Subtraction         : A - B\n");
        printf("  4. Multiplication      : A * B\n");
        printf("  5. Transpose           : A'\n");
        printf("  6. Determinant         : |A|\n");
        printf("\n");
        printf("  [ADVANCED OPERATIONS]\n");
        printf("  ------------------------------------------------------------------------------\n");
        printf("  7. Eigenvalue (2x2)    : EIGENVAL(A)  or  EIGENVAL([1,2;3,4])\n");
        printf("  8. Eigenvector (2x2)   : EIGENVEC(A)  or  EIGENVEC([1,2;3,4])\n");
        printf("  9. Inverse             : INVERSE(A)  or  INVERSE([1,2;3,4])\n");
        printf("\n");
        printf("  [VARIABLE MANAGEMENT]\n");
        printf("  ------------------------------------------------------------------------------\n");
        printf(" 10. Assignment          : A = [1,2;3,4]\n");
        printf(" 11. Print Matrix        : print(A)  or  print A\n");
        printf("\n");
        printf("  [MATRIX SIZE SUPPORT]\n");
        printf("  ------------------------------------------------------------------------------\n");
        printf("  [OK] 2x2 Matrices      : All operations fully supported\n");
        printf("  [OK] 3x3 Matrices      : All operations fully supported\n");
        printf("  [!]  4x4+ Matrices     : Limited support (may cause errors)\n");
        printf("\n");
        printf("  [EXAMPLES]\n");
        printf("  ------------------------------------------------------------------------------\n");
        printf("  > [1,2;3,4]                          (Display a 2x2 matrix)\n");
        printf("  > [1,2,3;4,5,6;7,8,9]                (Display a 3x3 matrix)\n");
        printf("  > A = [1,2;3,4]                      (Assign to variable A)\n");
        printf("  > B = [5,6;7,8]                      (Assign to variable B)\n");
        printf("  > print(A)                           (Print matrix A)\n");
        printf("  > A + B                              (Matrix addition)\n");
        printf("  > A * B                              (Matrix multiplication)\n");
        printf("  > A'                                 (Matrix transpose)\n");
        printf("  > |A|                                (Matrix determinant)\n");
        printf("  > EIGENVAL(A)                        (Eigenvalues of A)\n");
        printf("  > EIGENVEC(A)                        (Eigenvectors of A)\n");
        printf("  > INVERSE(A)                         (Inverse of A)\n");
        printf("  > |[1,2,3;4,5,6;7,8,9]|              (Determinant of 3x3 matrix)\n");
        printf("\n");
        printf("  [TIPS]\n");
        printf("  ------------------------------------------------------------------------------\n");
        printf("  - Type '?' at any time to see this help message\n");
        printf("  - Press Ctrl + C to exit the program\n");
        printf("  - All matrices must have consistent row lengths (same number of columns)\n");
        printf("  - For eigenvalues/eigenvectors/inverse, matrix must be square\n");
        printf("  - Eigenvalues for 3x3 matrices show characteristic equation (cubic solving in development)\n");
        printf("\n");
        printf("================================================================================\n");
        printf("\n");
    }
    ;

assignment:
    IDENT '=' matrix_expr {
        add_var($1, $3.data, $3.rows, $3.cols);
        printf("[OK] Matrix '%s' stored (%dx%d)\n", $1, $3.rows, $3.cols);
        printf("\n");
    }
    ;

print_statement:
    PRINT '(' IDENT ')' {
        MatrixVar *var = find_var($3);
        if (var) {
            printf("Matrix '%s' (%dx%d):\n", $3, var->rows, var->cols);
            print_mat(var->data, var->rows, var->cols, NULL);
            printf("\n");
        } else {
            yyerror("Undefined matrix");
        }
    }
    | PRINT IDENT {
        MatrixVar *var = find_var($2);
        if (var) {
            printf("Matrix '%s' (%dx%d):\n", $2, var->rows, var->cols);
            print_mat(var->data, var->rows, var->cols, NULL);
            printf("\n");
        } else {
            yyerror("Undefined matrix");
        }
    }
    ;

eigenvalue_statement:
    EIGENVAL '(' IDENT ')' {
        MatrixVar *var = find_var($3);
        if (var) {
            if (var->rows == var->cols) {
                printf("Eigenvalues of '%s':\n", $3);
                print_eigen_mat_raw(var->data, var->rows, 1, NULL);
                printf("\n");
            } else {
                yyerror("Eigenvalues only for square matrices");
            }
        } else {
            yyerror("Undefined matrix");
        }
    }
    | EIGENVAL IDENT {
        MatrixVar *var = find_var($2);
        if (var) {
            if (var->rows == var->cols) {
                printf("Eigenvalues of '%s':\n", $2);
                print_eigen_mat_raw(var->data, var->rows, 1, NULL);
                printf("\n");
            } else {
                yyerror("Eigenvalues only for square matrices");
            }
        } else {
            yyerror("Undefined matrix");
        }
    }
    | EIGENVAL '(' matrix_expr ')' {
        printf("Eigenvalues of matrix:\n");
        print_eigen_mat_raw($3.data, $3.rows, 1, NULL);
        free_mat($3.data, $3.rows);
        printf("\n");
    }
    ;

eigenvector_statement:
    EIGENVEC '(' IDENT ')' {
        MatrixVar *var = find_var($3);
        if (var) {
            if (var->rows == var->cols) {
                printf("Eigenvectors of '%s':\n", $3);
                print_eigen_mat_raw(var->data, var->rows, 2, NULL);
                printf("\n");
            } else {
                yyerror("Eigenvectors only for square matrices");
            }
        } else {
            yyerror("Undefined matrix");
        }
    }
    | EIGENVEC IDENT {
        MatrixVar *var = find_var($2);
        if (var) {
            if (var->rows == var->cols) {
                printf("Eigenvectors of '%s':\n", $2);
                print_eigen_mat_raw(var->data, var->rows, 2, NULL);
                printf("\n");
            } else {
                yyerror("Eigenvectors only for square matrices");
            }
        } else {
            yyerror("Undefined matrix");
        }
    }
    | EIGENVEC '(' matrix_expr ')' {
        printf("Eigenvectors of matrix:\n");
        print_eigen_mat_raw($3.data, $3.rows, 2, NULL);
        free_mat($3.data, $3.rows);
        printf("\n");
    }
    ;

inverse_statement:
    INVERSE '(' IDENT ')' {
        MatrixVar *var = find_var($3);
        if (var) {
            if (var->rows == var->cols) {
                printf("Inverse of '%s':\n", $3);
                double **inv = inv_mat_raw(var->data, var->rows, NULL);
                if (inv) {
                    print_mat(inv, var->rows, var->cols, NULL);
                    free_mat(inv, var->rows);
                }
                printf("\n");
            } else {
                yyerror("Inverse only for square matrices");
            }
        } else {
            yyerror("Undefined matrix");
        }
    }
    | INVERSE IDENT {
        MatrixVar *var = find_var($2);
        if (var) {
            if (var->rows == var->cols) {
                printf("Inverse of '%s':\n", $2);
                double **inv = inv_mat_raw(var->data, var->rows, NULL);
                if (inv) {
                    print_mat(inv, var->rows, var->cols, NULL);
                    free_mat(inv, var->rows);
                }
                printf("\n");
            } else {
                yyerror("Inverse only for square matrices");
            }
        } else {
            yyerror("Undefined matrix");
        }
    }
    | INVERSE '(' matrix_expr ')' {
        if ($3.rows == $3.cols) {
            printf("Inverse of matrix:\n");
            double **inv = inv_mat_raw($3.data, $3.rows, NULL);
            if (inv) {
                print_mat(inv, $3.rows, $3.cols, NULL);
                free_mat(inv, $3.rows);
            }
            free_mat($3.data, $3.rows);
            printf("\n");
        } else {
            yyerror("Inverse only for square matrices");
        }
    }
    ;

expr_statement:
    matrix_expr {
        printf("Result Matrix (%dx%d):\n", $1.rows, $1.cols);
        print_mat($1.data, $1.rows, $1.cols, NULL);
        free_mat($1.data, $1.rows);
        printf("\n");
    }
    ;

matrix_expr:
    matrix_literal {
        $$.data = $1.data;
        $$.rows = $1.rows;
        $$.cols = $1.cols;
    }
    | IDENT {
        MatrixVar *var = find_var($1);
        if (var) {
            $$.data = cpy_mat(var->data, var->rows, var->cols, NULL);
            $$.rows = var->rows;
            $$.cols = var->cols;
        } else {
            yyerror("Undefined matrix");
            $$.data = NULL;
            $$.rows = 0;
            $$.cols = 0;
        }
    }
    | '(' matrix_expr ')' {
        $$.data = $2.data;
        $$.rows = $2.rows;
        $$.cols = $2.cols;
    }
    | matrix_expr '+' matrix_expr {
        int err = 0;
        if ($1.rows != $3.rows || $1.cols != $3.cols) {
            yyerror("Matrix dimensions do not match for addition");
            $$.data = NULL;
            $$.rows = 0;
            $$.cols = 0;
        } else {
            $$.data = add_mat_raw($1.data, $3.data, $1.rows, $1.cols, &err);
            $$.rows = $1.rows;
            $$.cols = $1.cols;
        }
        free_mat($1.data, $1.rows);
        free_mat($3.data, $3.rows);
    }
    | matrix_expr '-' matrix_expr {
        int err = 0;
        if ($1.rows != $3.rows || $1.cols != $3.cols) {
            yyerror("Matrix dimensions do not match for subtraction");
            $$.data = NULL;
            $$.rows = 0;
            $$.cols = 0;
        } else {
            $$.data = sub_mat_raw($1.data, $3.data, $1.rows, $1.cols, &err);
            $$.rows = $1.rows;
            $$.cols = $1.cols;
        }
        free_mat($1.data, $1.rows);
        free_mat($3.data, $3.rows);
    }
    | matrix_expr '*' matrix_expr {
        int err = 0;
        if ($1.cols != $3.rows) {
            yyerror("Matrix dimensions incompatible for multiplication");
            $$.data = NULL;
            $$.rows = 0;
            $$.cols = 0;
        } else {
            $$.data = mul_mat_raw($1.data, $3.data, $1.rows, $1.cols, $3.cols, &err);
            $$.rows = $1.rows;
            $$.cols = $3.cols;
        }
        free_mat($1.data, $1.rows);
        free_mat($3.data, $3.rows);
    }
    | '|' matrix_expr '|' {
        int err = 0;
        if ($2.rows != $2.cols) {
            yyerror("Determinant only for square matrices");
            $$.data = NULL;
            $$.rows = 0;
            $$.cols = 0;
        } else {
            double result = det_mat_raw($2.data, $2.rows, &err);
            printf("Determinant: %f\n", result);
            $$.data = $2.data;
            $$.rows = $2.rows;
            $$.cols = $2.cols;
        }
        printf("\n");
    }
    | matrix_expr '\'' {
        int err = 0;
        $$.data = trp_mat_raw($1.data, $1.rows, $1.cols, &err);
        $$.rows = $1.cols;
        $$.cols = $1.rows;
        free_mat($1.data, $1.rows);
    }
    ;

matrix_literal:
    '[' row_list ']' {
        $$.data = $2.data;
        $$.rows = $2.rows;
        $$.cols = $2.cols;
    }
    ;

row_list:
    row {
        $$.data = $1.data;
        $$.rows = 1;
        $$.cols = $1.cols;
    }
    | row_list ';' row {
        if ($1.cols != $3.cols) {
            yyerror("Rows have different number of columns");
            $$.data = NULL;
            $$.rows = 0;
            $$.cols = 0;
        } else {
            int total_rows = $1.rows + 1;
            int cols = $1.cols;
            double **new_mat = alloc_mat(total_rows, cols);
            
            for (int i = 0; i < $1.rows; i++) {
                for (int j = 0; j < cols; j++) {
                    new_mat[i][j] = $1.data[i][j];
                }
            }
            for (int j = 0; j < cols; j++) {
                new_mat[$1.rows][j] = $3.data[0][j];
            }
            
            free_mat($1.data, $1.rows);
            free_mat($3.data, 1);
            
            $$.data = new_mat;
            $$.rows = total_rows;
            $$.cols = cols;
        }
    }
    ;

row:
    NUMBER {
        double **mat = alloc_mat(1, 1);
        mat[0][0] = $1;
        $$.data = mat;
        $$.cols = 1;
    }
    | row ',' NUMBER {
        int new_cols = $1.cols + 1;
        double **new_mat = alloc_mat(1, new_cols);
        
        for (int j = 0; j < $1.cols; j++) {
            new_mat[0][j] = $1.data[0][j];
        }
        new_mat[0][$1.cols] = $3;
        
        free_mat($1.data, 1);
        $$.data = new_mat;
        $$.cols = new_cols;
    }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "\n[ERROR] %s\n\n", s);
}

int main() {
    printf("\n");
    printf("================================================================================\n");
    printf("                      MATRIX OPERATIONS COMPILER\n");
    printf("================================================================================\n");
    printf("\n");
    printf("  [1,2;3,4]                         -> Display a 2x2 matrix\n");
    printf("  [1,2,3;4,5,6;7,8,9]               -> Display a 3x3 matrix\n");
    printf("  A = [1,2;3,4]                     -> Store matrix in variable A\n");
    printf("  B = [5,6;7,8]                     -> Store matrix in variable B\n");
    printf("  print(A)                          -> Print matrix A\n");
    printf("  A + B                             -> Matrix addition\n");
    printf("  A * B                             -> Matrix multiplication\n");
    printf("  A'                                -> Matrix transpose\n");
    printf("  |A|                               -> Matrix determinant\n");
    printf("  EIGENVAL(A)                       -> Eigenvalues of A (2x2 only)\n");
    printf("  EIGENVEC(A)                       -> Eigenvectors of A (2x2 only)\n");
    printf("  INVERSE(A)                        -> Inverse of A\n");
    printf("  ?                                 -> Show detailed help\n");
    printf("\n");
    printf("================================================================================\n");
    printf("  Type '?' for detailed help   |   Press Ctrl + C to exit\n");
    printf("================================================================================\n");
    printf("\n");
    printf("> ");
    return yyparse();
}