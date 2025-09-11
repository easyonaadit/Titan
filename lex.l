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
IDENTIFIER [a-zA-Z$_][a-zA-Z$_0-9]*

%%
class               {yylval.line_number = current_line_number; return CLASS;}
new               {yylval.line_number = current_line_number; return NEW;}
public               {yylval.line_number = current_line_number; return PUBLIC;}
private               {yylval.line_number = current_line_number; return PRIVATE;}
protected               {yylval.line_number = current_line_number; return PROTECTED;}
"read()"               {yylval.line_number = current_line_number; return READ_LINE;}
"print"               {yylval.line_number = current_line_number; return PRINT;}
"println"               {yylval.line_number = current_line_number; return PRINTLN;}
"do"               {yylval.line_number = current_line_number; return DO;}
"while"               {yylval.line_number = current_line_number; return WHILE;}
"for"               {yylval.line_number = current_line_number; return FOR;}
return               {yylval.line_number = current_line_number; return RETURN;}
if               {yylval.line_number = current_line_number; return IF;}
else               {yylval.line_number = current_line_number; return ELSE;}
int                 {yylval.string_value.value = (char *)malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number; 
                     return INTEGER_TYPE;}
float               {yylval.string_value.value = (char *)malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number; return FLOATING_TYPE;}
boolean             {yylval.string_value.value = (char *)malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number; return BOOLEAN_TYPE;}
void             {yylval.string_value.value = (char *)malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number; return VOID;}
true             {yylval.line_number = current_line_number; return TRUE;}
false             {yylval.line_number = current_line_number; return FALSE;}
"{"                 {yylval.line_number = current_line_number; return OPEN_BRACES;}
"}"                 {yylval.line_number = current_line_number; return CLOSE_BRACES;}
"("                 {yylval.line_number = current_line_number; return OPEN_PARAENTHESES;}
")"                 {yylval.line_number = current_line_number; return CLOSE_PARAENTHESES;}
"["                 {yylval.line_number = current_line_number; return OPEN_BRACKET;}
"]"                 {yylval.line_number = current_line_number; return CLOSE_BRACKET;}
","                 {yylval.line_number = current_line_number; return COMMA;}
"."                 {yylval.line_number = current_line_number; return DOT;}
"="                 {yylval.line_number = current_line_number; return ASSIGNMENT;}
";"                 {yylval.line_number = current_line_number; return SEMICOLON;}
"+"                 {yylval.line_number = current_line_number; return PLUS;}
"-"                 {yylval.line_number = current_line_number; return MINUS;}
"*"                 {yylval.line_number = current_line_number; return MUL;}
"/"                 {yylval.line_number = current_line_number; return DIV;}
"<="                 {yylval.line_number = current_line_number; return LESSER_EQUALS;}
">="                 {yylval.line_number = current_line_number; return GREATER_EQUALS;}
"<"                 {yylval.line_number = current_line_number; return LESSER_THAN;}
">"                 {yylval.line_number = current_line_number; return GREATER_THAN;}
"=="                 {yylval.line_number = current_line_number; return EQUALS;}
"!="                 {yylval.line_number = current_line_number; return NOT_EQUALS;}
"&&"                 {yylval.line_number = current_line_number; return AND;}
"||"                 {yylval.line_number = current_line_number; return OR;}
{IDENTIFIER}   {yylval.string_value.value = (char *)malloc(sizeof(char) * (strlen(yytext)+1));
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
<COMMENT>\n         {newLine();}
"//"[^\n]*\n        {newLine();}
%%

int yywrap(){return 1;}

// int main(){
//     yylex();
//     return 0;
// }