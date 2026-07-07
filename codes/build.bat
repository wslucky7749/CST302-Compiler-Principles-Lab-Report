@echo off
echo Step 1: Running Bison (Yacc)
bison -d yacc.y

echo Step 2: Running Flex (Lex)
flex lex.l

echo Step 3: Compiling with Modern C99 Standard
gcc lex.yy.c yacc.tab.c mat_raw.c -std=c99 -o matrix_app.exe

if %ERRORLEVEL% EQU 0 (
    echo.
    echo BUILD SUCCESSFUL! Run .\matrix_app.exe to Start.
) else (
    echo.
    echo BUILD FAILED! Check the Errors Above Please.
)

pause
