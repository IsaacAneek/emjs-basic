%{
    #include <stdio.h>
    #include <stdlib.h>

    int symval[26] = {0};
    int symdec[26] = {0};

    int expr_err = 0;
    int exec_if_block = 1;
    int in_func_block = 0;
    int in_while_block = 0;

    extern FILE *yyin;

    int yylex(void);
    void yyerror(const char *s);

%}

%token LET CONST EQUAL INC ID NUM PRINT IF FUNCTION WHILE

%left '<' '>'
%left '+' '-'
%left '*' '/'

%%

program:
    stmt_list
    ;

stmt_list:
    stmt_list stmt
    |
    ;


stmt:
    decl_stmt
    | assign_stmt
    | print_stmt
    | increment_stmt
    | if_stmt
    | func_decl
    | func_call
    | while_stmt
    ;

while_stmt:
    WHILE '(' expr ')' '{' { in_while_block = 1; } stmt_list '}' {
        in_while_block = 0;
        if (exec_if_block && !in_func_block) {
            printf("Detected while loop.\n");
        }
    }
    ;

func_call:
    ID '(' param_list ')' ';' {
        printf("Function Called : %c\n", $1 + 'a');
    }
    ;

func_decl:
    FUNCTION ID '(' param_list ')' '{' { in_func_block = 1; } stmt '}' {
        in_func_block = 0;
        printf("Function Declaration : %c\n", $2 + 'a');
    }

param_list:
    ID
    | param_list ',' ID
    ;

if_stmt:
    IF '(' expr ')' { exec_if_block = ($3 != 0); } '{' stmt '}' {
        exec_if_block = 1;
    }

increment_stmt:
    INC ID ';' {
        if(exec_if_block && !in_func_block) {
            
            if (!symdec[$2]) {
            printf("Variable not declared %c\n", $2 + 'a');
            } else {
            symval[$2]++;
            printf("Incremented %c = %d\n", $2 + 'a', symval[$2]);
            }

        }
    }
    | ID INC ';' {
        if(exec_if_block && !in_func_block) {

            if (!symdec[$1]) {
            printf("Variable not declared %c\n", $1 + 'a');
            } else {
            symval[$1]++;
            printf("Incremented %c = %d\n", $1 + 'a', symval[$1]);
            }

        }
    }
    ;

print_stmt:
    PRINT '(' ID ')' ';' {
        if(exec_if_block && !in_func_block) {

            if(symdec[$3]) {
                printf("Printed : %c = %d\n", $3 + 'a', symval[$3]);
            } else {
                printf("Variable not declared : %c\n", $3 + 'a');
            }

        }
    }

decl_stmt:
    LET ID '=' expr ';' {
        if(expr_err) {
            expr_err = 0;
        } else if(exec_if_block && !in_func_block) {

            if(symdec[$2]) {
                printf("Variable already declared : %c = %d\n", $2 + 'a', $4);
            }
            else {
                symdec[$2] = 1;
                symval[$2] = $4;
                printf("Declared : %c = %d\n", $2 + 'a', $4);
            }

        }
    }
    ;

assign_stmt:
    ID '=' expr ';' {
        if(expr_err) {
            expr_err = 0;
        } else if(exec_if_block && !in_func_block) {

            if(!symdec[$1]) {
            printf("Variable not declared : %c\n", $1 + 'a');
            } else {
            symval[$1] = $3;
            printf("Assigned : %c = %d\n", $1 + 'a', $3);
            }
            
        }
    }
    ;

expr:
    NUM { $$ = $1; }
    | ID {
        if(!symdec[$1]) {
            printf("Variable not declared : %c\n", $1 + 'a');
            $$ = 0;
        } else {
            $$ = symval[$1];
        }
    }
    | expr '+' expr { $$ = $1 + $3; }
    | expr '-' expr { $$ = $1 - $3; }
    | expr '*' expr { $$ = $1 * $3; }
    | expr '/' expr {
        if($3 == 0) {
            printf("Division by zero error\n");
            $$ = 0;
            expr_err = 1;
        } else {
            $$ = $1 / $3;
        }
    }
    | expr '>' expr { $$ = $1 > $3; }
    | expr '<' expr { $$ = $1 < $3; }
    ;

%%

void yyerror(const char *s) {
    printf("Syntax error: %s\n", s);
}

int main(void) {
    yyin = fopen("input.txt", "r");
    if (!yyin) {
        fprintf(stderr, "Error: could not open input.txt\n");
        return 1;
    }

    if (!freopen("output.txt", "w", stdout)) {
        fprintf(stderr, "Error: could not open output.txt\n");
        fclose(yyin);
        return 1;
    }

    yyparse();

    fclose(yyin);
    return 0;
}