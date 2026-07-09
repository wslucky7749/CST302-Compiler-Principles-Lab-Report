#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include "mat_raw.h"

// ============ MEMORY MANAGEMENT ============

double **alloc_mat(int rows, int cols)
{
    double **mat = malloc(rows * sizeof(double*));
    for (int i = 0; i < rows; i++)
    {
        mat[i] = malloc(cols * sizeof(double));
    }
    return mat;
}

void free_mat(double **mat, int rows)
{
    for (int i = 0; i < rows; i++)
    {
        free(mat[i]);
    }
    free(mat);
}

double **cpy_mat(double **mat, int rows, int cols, int *err)
{
    double **new = alloc_mat(rows, cols);
    if (!new) {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return 0;
    }
    for (int i = 0; i < rows; i++)
    {
        for (int j = 0; j < cols; j++)
        {
            new[i][j] = mat[i][j];
        }
    }
    return new;
}

// ============ MATRIX CREATION ============

double **zero_mat_raw(int rows, int cols, int *err)
{
    if (rows <= 0 || cols <= 0) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **result = alloc_mat(rows, cols);
    if (!result) {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            result[i][j] = 0;
        }
    }
    return result;
}

double **ones_mat_raw(int rows, int cols, int *err)
{
    if (rows <= 0 || cols <= 0) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **result = alloc_mat(rows, cols);
    if (!result) {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            result[i][j] = 1;
        }
    }
    return result;
}

double **ident_mat_raw(int rows, int *err)
{
    if (rows <= 0) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **result = zero_mat_raw(rows, rows, err);
    if (!result) {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < rows; j++) {
            if (i == j) {
                result[i][j] = 1;
            }
        } 
    }
    return result;
}

// ============ PRINT FUNCTIONS ============

void print_mat(double **mat, int rows, int cols, int *err)
{
    if (!mat || rows <= 0 || cols <= 0) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return;
    }

    int max_width = 0;
    char buffer[64];

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            sprintf(buffer, "%g", mat[i][j]);
            int len = 0;
            while (buffer[len] != '\0') len++;
            if (len > max_width) max_width = len;
        }
    }

    printf("[\n");
    for (int i = 0; i < rows; i++) {
        printf("  ");
        for (int j = 0; j < cols; j++) {
            printf("%*g ", max_width, mat[i][j]);
        }
        printf("\n");
    }
    printf("]\n");
}

// ============ MATRIX OPERATIONS ============

double **add_mat_raw(double **mat_a, double **mat_b, int rows, int cols, int *err)
{
    if (!mat_a || !mat_b || rows < 0 || cols < 0){
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **result = alloc_mat(rows, cols);
    if(!result){
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            result[i][j] = mat_a[i][j] + mat_b[i][j];
        }
    } 
    return result;
}

double **sub_mat_raw(double **mat_a, double **mat_b, int rows, int cols, int *err)
{
    if (!mat_a || !mat_b || rows < 0 || cols < 0){
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **result = alloc_mat(rows, cols);
    if(!result){
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            result[i][j] = mat_a[i][j] - mat_b[i][j];
        }
    } 
    return result;
}

double **scalar_mat_raw(double **mat, double scalar, int rows, int cols, int *err)
{
    if (!mat || rows <= 0 || cols <= 0)
    {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }
    double **result = cpy_mat(mat, rows, cols, err);

    if (!result)
    {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < rows; i++)
    {
        for (int j = 0; j < cols; j++)
        {
            result[i][j] *= scalar;
        }
    }
    return result;
}

double **mul_mat_raw(double **mat_a, double **mat_b, int rows_a, int cols_a, int cols_b, int *err)
{
    if (!mat_a || !mat_b || rows_a <= 0 || cols_a <= 0 || cols_b <= 0)
    {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **result = alloc_mat(rows_a, cols_b);
    if (!result)
    {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < rows_a; i++)
    {
        for (int j = 0; j < cols_b; j++)
        {
            result[i][j] = 0;
            for (int k = 0; k < cols_a; k++)
            {
                result[i][j] += mat_a[i][k] * mat_b[k][j];
            }
        }
    }
    return result;
}

double **pow_mat_raw(double **mat, double power, int rows, int *err)
{
    if (!mat || power < 0 || rows <= 0) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }
    int n = rows;
    
    if (power == 0)
    {
        return ident_mat_raw(n, err);
    }
    
    double **base = cpy_mat(mat, n, n, err);
    if (!base) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **result = cpy_mat(mat, n, n, err);
    if (!base) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < power - 1; i++)
    {
        double **temp = result;
        result = mul_mat_raw(result, base, rows, rows, rows, err);
        free_mat(temp, rows);
    }
    return result;
}

double **trp_mat_raw(double **mat, int rows, int cols, int *err) {
    if (!mat || rows <= 0 || cols <= 0)
    {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    double **trp = zero_mat_raw(cols, rows, err);
    for (int i=0; i<rows; i++){
        for (int j=0; j<cols; j++){
            trp[j][i]=mat[i][j];
        }
    }
    return trp;
}

// ============ DETERMINANT ============

double det_mat_raw(double **mat, int rows, int *err)
{
    if (!mat || rows <= 0) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return 0;
    }

    int n = rows;
    
    double **temp = cpy_mat(mat, n, n, err);
    if (!temp) {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return 0;
    }

    double det = 1.0;
    int sign = 1;

    for (int j = 0; j < n; j++) {
        int pivot = j;
        for (int i = j + 1; i < n; i++) {
            if (fabs(temp[i][j]) > fabs(temp[pivot][j])) {
                pivot = i;
            } 
        }

        if (fabs(temp[pivot][j]) < 1e-12)
        {
            det = 0;
            break;
        }
        
        if (pivot != j)
        {
            double* tempRow = temp[pivot];
            temp[pivot] = temp[j];
            temp[j] = tempRow;
            sign *= -1;
        }

        for (int row = j + 1; row < n; row++)
        {
            double scale = temp[row][j]/temp[j][j];
            for (int k = 0; k < n; k++)
            {
                temp[row][k] -= scale*temp[j][k];
            }
        }
    }

    for (int i = 0; i < n; i++){
        det *= temp[i][i];
    }

    det *= sign;
    free_mat(temp, n);
    return det;
}

// ============ INVERSE ============

double **inv_mat_raw(double **mat, int rows, int *err)
{
    if (!mat || rows <= 0) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return NULL;
    }

    int n = rows;
    
    double **temp = cpy_mat(mat, n, n, err);
    if (!temp) {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    double **aug = alloc_mat(n, 2*n);
    if(!aug){
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return NULL;
    }

    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++)
        {
            aug[i][j] = mat[i][j];
        }
        for (int j = 0; j < n; j++) {
            aug[i][j+n] = (i == j) ? 1.0 : 0.0;
        }
    }
    
    for (int col = 0; col < n; col++)
    {
        int pivot = col;
        for (int row = col + 1; row < n; row++)
        {
            if (fabs(aug[row][col]) > fabs(aug[pivot][col]))
            {
                pivot = row;
            }
        }
        
        if (fabs(aug[pivot][col]) < 1e-12)
        {
            fprintf(stderr, "Matrix Error: matrix is singular (no inverse)\n");
            free_mat(aug, n);
            return NULL;
        }

        if (pivot != col)
        {
            double *tempRow = aug[pivot];
            aug[pivot] = aug[col];
            aug[col] = tempRow;
        }

        double div = aug[col][col];
        for (int i = 0; i < n*2; i++)
        {
            aug[col][i] /= div;
        }
        
        for (int row = 0; row < n; row++)
        {
            if (row == col) continue;
            double scale = aug[row][col];
            for (int i = 0; i < 2*n; i++)
            {
                aug[row][i] -= scale * aug[col][i];
            }
        }
    }

    double **result = alloc_mat(n, n);
    if (!result) {
        fprintf(stderr, "Memory Error: allocation failed\n");
        *err = 1;
        return 0;
    }

    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++)
        {
            result[i][j] = aug[i][j+n];
        }
    }
    free_mat(aug, n);
    return result;
}

// ============ EIGENVALUES AND EIGENVECTORS (2x2) ============

void print_eigen_mat_raw_2x2(double **mat, int mode, int *err){
    if (!mat||mode<1||mode>2)
    {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return;
    }

    double a = mat[0][0];
    double b = mat[0][1];
    double c = mat[1][0];
    double d = mat[1][1];

    double trace = a+d;
    double det = (a*d)-(b*c);
    double discriminant = (trace*trace)-(4*det);

    double l1, l2, real, imag;
    int is_complex = 0;

    if (discriminant >= 0) {
        l1 = (trace + sqrt(discriminant))/2;
        l2 = (trace - sqrt(discriminant))/2;
    } else {
        is_complex = 1;
        real = trace/2;
        imag = sqrt(-discriminant)/2;
    }

    if (mode == 1){
        if (is_complex == 0) {
            printf("Eigenvalue 1 = %.4f\n", l1);
            printf("Eigenvalue 2 = %.4f\n", l2); 
        } else {
            printf("Eigenvalue 1 = %.4f + %.4fi\n", real, imag);
            printf("Eigenvalue 2 = %.4f - %.4fi\n", real, imag);
        }
    } else if (mode == 2) {
        if (is_complex == 0) {
            if (b != 0) {
                double v1_x = l1-d;
                double v1_y = c;
                double v2_x = l2-d;
                double v2_y = c;
                printf("For Eigenvalue 1 = %.4f: Eigenvector 1 = [%.4f, 1.0000]\n", l1, v1_x/v1_y);
                printf("For Eigenvalue 2 = %.4f: Eigenvector 2 = [%.4f, 1.0000]\n", l2, v2_x/v2_y);
            } else if (c != 0) {
                if (fabs(l1 - d) < 1e-5) {
                    printf("For Eigenvalue 1 = %.4f: Eigenvector 1 = [0.0000, 1.0000]\n", l1);
                    printf("For Eigenvalue 2 = %.4f: Eigenvector 2 = [1.0000, %.4f]\n", l2, c/(l2-d));
                } else {
                    printf("For Eigenvalue 1 = %.4f: Eigenvector 1 = [1.0000, %.4f]\n", l1, c/(l1-d));
                    printf("For Eigenvalue 2 = %.4f: Eigenvector 2 = [0.0000, 1.0000]\n", l2);
                }
            } else {
                printf("For Eigenvalue 1 = %.4f: Eigenvector 1 = [1.0000, 0.0000]\n", l1);
                printf("For Eigenvalue 2 = %.4f: Eigenvector 2 = [0.0000, 1.0000]\n", l2);
            }
        } else {
            printf("Eigenvalue 1 = %.4f + %.4fi\n", real, imag);
            printf("Eigenvalue 2 = %.4f - %.4fi\n", real, imag);
            printf("Eigenvector with Complex Number Currently is not Supported.\n"); 
        }
    }
}

// ============ EIGENVALUES FOR ANY SIZE (3x3 and larger) ============

void print_eigen_mat_raw(double **mat, int n, int mode, int *err) {
    if (!mat || n <= 0 || mode < 1 || mode > 2) {
        fprintf(stderr, "Matrix Error: invalid input\n");
        *err = 1;
        return;
    }
    
    // For 2x2 matrices, use the existing function
    if (n == 2) {
        print_eigen_mat_raw_2x2(mat, mode, err);
        return;
    }
    
    // For 3x3 matrices
    if (n == 3) {
        if (mode == 1) {
            double a = mat[0][0], b = mat[0][1], c = mat[0][2];
            double d = mat[1][0], e = mat[1][1], f = mat[1][2];
            double g = mat[2][0], h = mat[2][1], i_val = mat[2][2];
            
            double trace = a + e + i_val;
            double det = a*(e*i_val - f*h) - b*(d*i_val - f*g) + c*(d*h - e*g);
            double m1 = a*e - b*d;
            double m2 = a*i_val - c*g;
            double m3 = e*i_val - f*h;
            double sum_minors = m1 + m2 + m3;
            
            printf("Eigenvalues of 3x3 matrix:\n");
            printf("Trace = %.4f, Determinant = %.4f\n", trace, det);
            printf("Sum of principal minors = %.4f\n", sum_minors);
            printf("Characteristic equation: (lambda^3) - %.4f(lambda^2) + %.4f(lambda) - %.4f = 0\n", trace, sum_minors, det);
            printf("(Solving cubic equation for exact eigenvalues - currently in development)\n");
            printf("Current version supports direct calculation for 2x2 matrices only.\n");
        } else if (mode == 2) {
            fprintf(stderr, "Error: Eigenvectors for 3x3 matrices are not supported in this version.\n");
            fprintf(stderr, "Current version supports eigenvector calculation for 2x2 matrices only.\n");
            *err = 1;
        }
        return;
    }
    
    // For matrices larger than 3x3
    printf("Eigenvalues/Eigenvectors for %dx%d matrix:\n", n, n);
    printf("Implementation for matrices larger than 3x3 is in development.\n");
    printf("Current version supports direct calculation for 2x2 matrices only.\n");
}