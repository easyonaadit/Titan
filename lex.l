%{
#include "y.tab.h"
#include "string.h"
#include "tokens.h"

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
"&&"                {yylval.line_number = current_line_number; return AND;}
"||"                {yylval.line_number = current_line_number; return OR;}
"!"                 {yylval.line_number = current_line_number; return NOT;}
and                 {yylval.line_number = current_line_number; return AND_LITERAL;}
class               {yylval.line_number = current_line_number; return CLASS;}
do                  {yylval.line_number = current_line_number; return DO;}
while               {yylval.line_number = current_line_number; return WHILE;}
false               {yylval.line_number = current_line_number; return FALSE;}
true                {yylval.line_number = current_line_number; return TRUE;}
for                 {yylval.line_number = current_line_number; return FOR;}
if                  {yylval.line_number = current_line_number; return IF;}
else                {yylval.line_number = current_line_number; return ELSE;}
int                 {yylval.line_number = current_line_number; return INTEGER_TYPE;}
float               {yylval.line_number = current_line_number; return FLOATING_TYPE;}
boolean             {yylval.line_number = current_line_number; return BOOLEAN_TYPE;}
void                {yylval.line_number = current_line_number; return VOID_TYPE;}
return              {yylval.line_number = current_line_number; return RETURN;}
new                 {yylval.line_number = current_line_number; return NEW;}
"+"                 {yylval.line_number = current_line_number; return ADD;}
"-"                 {yylval.line_number = current_line_number; return SUB;}
"*"                 {yylval.line_number = current_line_number; return MUL;}
"/"                 {yylval.line_number = current_line_number; return DIV;}
"("                 {yylval.line_number = current_line_number; return OPEN_PARAENTHESES;}
")"                 {yylval.line_number = current_line_number; return CLOSE_PARAENTHESES;}
"["                 {yylval.line_number = current_line_number; return OPEN_BRACKET;}
"]"                 {yylval.line_number = current_line_number; return CLOSE_BRACKET;}
"{"                 {yylval.line_number = current_line_number; return OPEN_BRACES;}
"}"                 {yylval.line_number = current_line_number; return CLOSE_BRACES;}
"."                 {yylval.line_number = current_line_number; return DOT;}
","                 {yylval.line_number = current_line_number; return COMMA;}
"=="                {yylval.line_number = current_line_number; return EQUALS;}
"!="                {yylval.line_number = current_line_number; return NOT_EQUALS;}
"<>"                {yylval.line_number = current_line_number; return GREATER_LESSER;}
">="                {yylval.line_number = current_line_number; return GREATER_EQUALS;}
"<="                {yylval.line_number = current_line_number; return LESSER_EQUALS;}
">"                 {yylval.line_number = current_line_number; return GREATER_THAN;}
"<"                 {yylval.line_number = current_line_number; return LESSER_THAN;}
"="                 {yylval.line_number = current_line_number; return ASSIGNMENT;}
";"                 {yylval.line_number = current_line_number; return SEMICOLON;}
{DIGIT}+            {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return INTEGER_LITERAL;}
{DIGIT}+"."{DIGIT}+ {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return FLOAT_LITERAL;}
[a-zA-Z][a-zA-Z0-9_]*   {yylval.string_value.value = malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number;
                     return IDENTIFIER;}
" "                 {}
\n                  {newLine();}
\t                  {}
"/*"                {BEGIN(COMMENT);}
<COMMENT>"*/"       {BEGIN(INITIAL);}
<COMMENT>.          {}
<COMMENT>\n         {}
"//"[^\n]*\n        {}
%%

int yywrap(){return 0;}

// int main(){
//     yylex();
//     return 0;
// }