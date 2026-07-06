@echo off
echo Step 1: Running Bison (Yacc)
bison -d yacc.y

echo Step 2: Running Flex (Lex)
flex lex.l

echo Step 3: Compiling with modern C99 standard
gcc lex.yy.c yacc.tab.c mat_raw.c -std=c99 -o matrix_app.exe

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ===================================================
    echo BUILD SUCCESSFUL! Run .\matrix_app.exe to start.
    echo ===================================================
) else (
    echo.
    echo Build failed. Please check the errors above.
)
