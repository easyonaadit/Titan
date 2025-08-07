%{
#include "y.tab.h"
#include "string.h"

int current_line_number = 1;

// union {
//     struct{
//         int value;
//         int line_number;
//     } integer_value;
//     struct{
//         char *value;
//         int line_number;
//     } string_value;
//     int line_number;
// } yylval;

void newLine(){
    current_line_number++;
}

%}

%x COMMENT
DIGIT [0-9]

%%
class               {yylval.line_number = current_line_number; return CLASS;}
public               {yylval.line_number = current_line_number; return PUBLIC;}
private               {yylval.line_number = current_line_number; return PRIVATE;}
protected               {yylval.line_number = current_line_number; return PROTECTED;}
int                 {yylval.line_number = current_line_number; return INTEGER_TYPE;}
float               {yylval.line_number = current_line_number; return FLOATING_TYPE;}
boolean             {yylval.line_number = current_line_number; return BOOLEAN_TYPE;}
true             {yylval.line_number = current_line_number; return TRUE;}
false             {yylval.line_number = current_line_number; return FALSE;}
"{"                 {yylval.line_number = current_line_number; return OPEN_BRACES;}
"}"                 {yylval.line_number = current_line_number; return CLOSE_BRACES;}
"="                 {yylval.line_number = current_line_number; return ASSIGNMENT;}
";"                 {yylval.line_number = current_line_number; return SEMICOLON;}
[a-zA-Z][a-zA-Z0-9_]*   {yylval.string_value.value = malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number;
                     return IDENTIFIER;}
{DIGIT}+            {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return INTEGER_LITERAL;}
{DIGIT}+"."{DIGIT}+ {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return FLOAT_LITERAL;}
" "                 {}
\n                  {newLine();}
\t                  {}
"/*"                {BEGIN(COMMENT);}
<COMMENT>"*/"       {BEGIN(INITIAL);}
<COMMENT>.          {}
<COMMENT>\n         {}
"//"[^\n]*\n        {}
%%

int yywrap(){return 1;}

// int main(){
//     yylex();
//     return 0;
// }