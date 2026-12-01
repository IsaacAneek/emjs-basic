%{
    #include "parser.tab.h"
    #include <stdlib.h>
%}

%option noyywrap

%%

"let"   { return LET; }
"const"     { return CONST; }
"=="   { return EQUAL; }
"++"   { return INC; }
"print" { return PRINT; }
"function" { return FUNCTION; }
"if" { return IF; }
"while" { return WHILE; }

[a-z]   { yylval = yytext[0] - 'a'; return ID; }
[0-9]+  { yylval = atoi(yytext); return NUM; }

[ \t\r\n]+   {}
[=+\-*/;()<>{},]     { return yytext[0]; }

.           { printf("Unknown character %s\n", yytext); }

%%