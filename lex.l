%{
#include "y.tab.h"
#include "string.h"
#include <ctype.h>

#define IDENTIFIER_SIZE_LIMIT 128

/**
TODO:
1. Add support for multi-line comments: 
- Suppose we are in the CLASS state, and we encounter a multiline
comment, this is currently not supported. 
**/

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

void skipWhiteSpace(char **p){
    while (**p && (isspace((unsigned char)**p) || **p == '\t')) (*p)++;
}

char *getDataType(char **p){
    skipWhiteSpace(p);
    char firstword[10] = "";
    char type[10] = "";
    int i = 0;
    while (**p && !isspace((unsigned char)**p) && i < (int)sizeof(firstword)-1) {
        firstword[i++] = **p;
        (*p)++;
    }
    firstword[i] = '\0';

    strcpy(type, firstword);
    return strdup(type);
}

char *getIdentifier(char **p, char delimiter){
    skipWhiteSpace(p);
    char name[IDENTIFIER_SIZE_LIMIT] = "";
    char temp[IDENTIFIER_SIZE_LIMIT] = "";
    int i = 0;
    while (**p && !isspace((unsigned char)**p) && **p != delimiter  && i < (int)sizeof(name)-1) {
        name[i++] = **p;
        (*p)++;
    }
    name[i] = '\0';
    strcpy(temp, name);
    return strdup(temp);
}

char *getVarName(char **p, char delimiter){
    return getIdentifier(p, delimiter);
}

char *getFuncName(char **p){
    return getIdentifier(p, '(');
}

char *getClassName(char **p){
    return getIdentifier(p, '{');
}

%}

%x COMMENT
%x CLASS
%x FORMAL_PARAMETERS
%x FUNCTION_BODY
%x IF
%x CONDITION
%x ELSE
DIGIT [0-9]
WHITE_SPACE " "
LEAD_CHARACTER [a-zA-Z_$]
SINGLE_LETTER [a-zA-Z0-9_$]
IDENTIFIER [a-zA-Z_$][a-zA-Z0-9_$]*

%%
(public|private|protected){WHITE_SPACE}+"class"{WHITE_SPACE}+{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*"{" {
    BEGIN(CLASS);
    char *p = strdup(yytext);
    char access[32] = "";
    char classname[128] = "";

    char *accessType = getDataType(&p);
    char *classKeyword = getDataType(&p);

    // Get Class Name
    char *className = getClassName(&p);
    // printf("Access: %s\nClass: %s\nName: %s\n", accessType, classKeyword, className);

    yylval.class_declaration.name = malloc(sizeof(char) * (strlen(className)+1));
    // yylval.class_declaration.access_modifier = malloc(sizeof(char) * (strlen(strdup(access))+1));

    strcpy(yylval.class_declaration.name, className);
    // strcpy(yylval.class_declaration.access_modifier, strdup(access));
    yylval.class_declaration.line_number = current_line_number;

    free(accessType);
    free(classKeyword);
    free(className);
    return CLASS_DECL;
}
<CLASS>"}" {BEGIN(INITIAL);}
<CLASS>(int|float|bool){WHITE_SPACE}+{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*";" {
    // Global Variable defination
    // int foo;
    char *p = strdup(yytext);
    char type[10] = "";
    char varname[128] = "";

    char *Type = getDataType(&p);
    char *Name = getVarName(&p, ';');

    yylval.variable_declaration.name = malloc(sizeof(char) * (strlen(Name)+1));
    yylval.variable_declaration.type = malloc(sizeof(char) * (strlen(Type)+1));

    strcpy(yylval.variable_declaration.name, Name);
    strcpy(yylval.variable_declaration.type, Type);
    yylval.variable_declaration.value = NULL;
    yylval.variable_declaration.line_number = current_line_number;

    free(Type);
    free(Name);
    return GLOBAL_VAR_DECL;
}
<CLASS>(int|float|bool){WHITE_SPACE}+{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*"="{WHITE_SPACE}*(true|false|[0-9]+|([0-9]+"."[0-9]+)){WHITE_SPACE}*";" {
    // Global Variable initilization
    // int foo = 10;
    char *p = strdup(yytext);
    char type[10] = "";
    char varname[128] = "";
    char value[128] = "";

    char *Type = getDataType(&p);
    char *Name = getVarName(&p, '=');
    // Skip `=` sign
    while (*p && (isspace((unsigned char)*p) || *p == '=')) p++;
    printf("Value-before: `%s`\n", p);
    char *Value = getVarName(&p, ';');
    printf("Type: %s\nName: %s\nValue: `%s`", Type, Name, Value);

    yylval.variable_declaration.name = malloc(sizeof(char) * (strlen(Name)+1));
    yylval.variable_declaration.type = malloc(sizeof(char) * (strlen(Type)+1));
    yylval.variable_declaration.value = malloc(sizeof(char) * (strlen(Value)+1));

    strcpy(yylval.variable_declaration.name, Name);
    strcpy(yylval.variable_declaration.type, Type);
    strcpy(yylval.variable_declaration.value, Value);
    yylval.variable_declaration.line_number = current_line_number;

    free(Type);
    free(Name);
    free(Value);
    return GLOBAL_VAR_DECL;
}
<CLASS>{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*"="{WHITE_SPACE}*(true|false|[0-9]+|([0-9]+"."[0-9]+)){WHITE_SPACE}*";" {
    // Global Variable assign
    // foo = 10;
    char *p = strdup(yytext);
    char varname[128] = "";
    char value[128] = "";

    char *Name = getVarName(&p, '=');
    // Skip `=` sign
    while (*p && (isspace((unsigned char)*p) || *p == '=')) p++;
    char *Value = getVarName(&p, ';');

    yylval.variable_declaration.name = malloc(sizeof(char) * (strlen(Name)+1));
    yylval.variable_declaration.value = malloc(sizeof(char) * (strlen(Value)+1));

    strcpy(yylval.variable_declaration.name, Name);
    strcpy(yylval.variable_declaration.value, Value);
    yylval.variable_declaration.type = NULL;
    yylval.variable_declaration.line_number = current_line_number;

    free(Name);
    free(Value);
    return GLOBAL_VAR_DECL;
}
<CLASS>(int|float|void|bool){WHITE_SPACE}+{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*"(" {
    // Function Declaration
    // int foo(){}
    BEGIN(FORMAL_PARAMETERS);
    char *p = strdup(yytext);

    // Get Return Type
    char *returnType = getDataType(&p);

    // Get Function Name
    char *funcName = getFuncName(&p);

    yylval.function_declaration.name = malloc(sizeof(char) * (strlen(strdup(funcName))+1));
    yylval.function_declaration.type = malloc(sizeof(char) * (strlen(strdup(returnType))+1));

    strcpy(yylval.function_declaration.name, strdup(funcName));
    strcpy(yylval.function_declaration.type, strdup(returnType));
    yylval.function_declaration.line_number = current_line_number;

    free(returnType);
    free(funcName);
    return FUNCTION_DECL;
}
<FORMAL_PARAMETERS>")"{WHITE_SPACE}*"{" {BEGIN(FUNCTION_BODY);}
<FORMAL_PARAMETERS>","{WHITE_SPACE}*"{" {}
<FORMAL_PARAMETERS>(int|float|bool){WHITE_SPACE}+{LEAD_CHARACTER}{SINGLE_LETTER}* {
    char *p = strdup(yytext);

    // Get Type
    char *Type = getDataType(&p);

    // Get Parameter Name
    char *Name = getFuncName(&p);

    yylval.variable_declaration.name = malloc(sizeof(char) * (strlen(Name)+1));
    yylval.variable_declaration.type = malloc(sizeof(char) * (strlen(Type)+1));

    strcpy(yylval.variable_declaration.name, Name);
    strcpy(yylval.variable_declaration.type, Type);
    yylval.variable_declaration.value = NULL;
    yylval.variable_declaration.line_number = current_line_number;

    free(Name);
    free(Type);
    return FORMAL_PARAMETER;
}

<FUNCTION_BODY>"}" {BEGIN(CLASS);}
<FUNCTION_BODY>{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*"="{WHITE_SPACE}*(true|false|[0-9]+|([0-9]+"."[0-9]+)){WHITE_SPACE}*";" {
    // Variable assign
    // foo = 10;
    char *p = strdup(yytext);
    char varname[128] = "";
    char value[128] = "";

    char *Name = getVarName(&p, '=');
    // Skip `=` sign
    while (*p && (isspace((unsigned char)*p) || *p == '=')) p++;
    char *Value = getVarName(&p, ';');

    yylval.variable_declaration.name = malloc(sizeof(char) * (strlen(Name)+1));
    yylval.variable_declaration.value = malloc(sizeof(char) * (strlen(Value)+1));

    strcpy(yylval.variable_declaration.name, Name);
    strcpy(yylval.variable_declaration.value, Value);
    yylval.variable_declaration.type = NULL;
    yylval.variable_declaration.line_number = current_line_number;

    free(Name);
    free(Value);
    return VAR_ASSIGN;
}
<FUNCTION_BODY>(int|float|bool){WHITE_SPACE}+{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*";" {
    // Variable defination
    // int foo;
    char *p = strdup(yytext);
    char type[10] = "";
    char varname[128] = "";

    char *Type = getDataType(&p);
    char *Name = getVarName(&p, ';');

    yylval.variable_declaration.name = malloc(sizeof(char) * (strlen(Name)+1));
    yylval.variable_declaration.type = malloc(sizeof(char) * (strlen(Type)+1));

    strcpy(yylval.variable_declaration.name, Name);
    strcpy(yylval.variable_declaration.type, Type);
    yylval.variable_declaration.value = NULL;
    yylval.variable_declaration.line_number = current_line_number;

    free(Type);
    free(Name);
    return VAR_DECL;
}
<FUNCTION_BODY>(int|float|bool){WHITE_SPACE}+{LEAD_CHARACTER}{SINGLE_LETTER}*{WHITE_SPACE}*"="{WHITE_SPACE}*(true|false|[0-9]+|([0-9]+"."[0-9]+)){WHITE_SPACE}*";" {
    // Variable initilization
    // int foo = 10;
    char *p = strdup(yytext);
    char type[10] = "";
    char varname[128] = "";
    char value[128] = "";

    char *Type = getDataType(&p);
    char *Name = getVarName(&p, '=');
    // Skip `=` sign
    while (*p && (isspace((unsigned char)*p) || *p == '=')) p++;
    char *Value = getVarName(&p, ';');

    yylval.variable_declaration.name = malloc(sizeof(char) * (strlen(Name)+1));
    yylval.variable_declaration.type = malloc(sizeof(char) * (strlen(Type)+1));
    yylval.variable_declaration.value = malloc(sizeof(char) * (strlen(Value)+1));

    strcpy(yylval.variable_declaration.name, Name);
    strcpy(yylval.variable_declaration.type, Type);
    strcpy(yylval.variable_declaration.value, Value);
    yylval.variable_declaration.line_number = current_line_number;

    free(Type);
    free(Name);
    free(Value);
    return VAR_INITIALIZATION;
}
<FUNCTION_BODY>true             {yylval.line_number = current_line_number; return TRUE;}
<FUNCTION_BODY>false             {yylval.line_number = current_line_number; return FALSE;}
<FUNCTION_BODY>return             {yylval.line_number = current_line_number; return RETURN;}
<FUNCTION_BODY>if{WHITE_SPACE}*"("             {
    BEGIN(CONDITION);
    printf("\nBegin IF: `%s`", yytext);
    yylval.line_number = current_line_number; 
    return IF;
}
<FUNCTION_BODY>else             {yylval.line_number = current_line_number; BEGIN(ELSE); return ELSE;}
<FUNCTION_BODY>"{"                 {yylval.line_number = current_line_number; return OPEN_BRACES;}
<FUNCTION_BODY>"}"                 {yylval.line_number = current_line_number; return CLOSE_BRACES;}
<FUNCTION_BODY>"("                 {yylval.line_number = current_line_number; return OPEN_PARAENTHESES;}
<FUNCTION_BODY>")"                 {yylval.line_number = current_line_number; return CLOSE_PARAENTHESES;}
<FUNCTION_BODY>";"                 {yylval.line_number = current_line_number; return SEMICOLON;}
<FUNCTION_BODY>[a-zA-Z][a-zA-Z0-9_]*   {yylval.string_value.value = malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number;
                     return IDENTIFIER;}
<FUNCTION_BODY>{DIGIT}+            {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return INTEGER_LITERAL;}
<FUNCTION_BODY>{DIGIT}+"."{DIGIT}+ {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return FLOAT_LITERAL;}
<CONDITION>")"{WHITE_SPACE}*"{" {yylval.line_number = current_line_number; BEGIN(IF); printf("\nCondition: `%s`", yytext); return OPEN_BRACES;}
<CONDITION>">" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return GREATER_THAN;}
<CONDITION>"<" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return LESSER_THAN;}
<CONDITION>">=" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return GREATER_EQUALS;}
<CONDITION>"<=" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return LESSER_EQUALS;}
<CONDITION>"==" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return EQUALS;}
<CONDITION>"!=" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return NOT_EQUALS;}
<CONDITION>"+" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return PLUS;}
<CONDITION>"-" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return MINUS;}
<CONDITION>"*" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return MUL;}
<CONDITION>"/" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return DIV;}
<CONDITION>"(" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return OPEN_PARAENTHESES;}
<CONDITION>")" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return CLOSE_PARAENTHESES;}
<CONDITION>"true"  {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return TRUE;}
<CONDITION>"false" {yylval.line_number = current_line_number; printf("\nCondition: `%s`", yytext); return FALSE;}
<CONDITION>[a-zA-Z][a-zA-Z0-9_]*   {yylval.string_value.value = malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number;
                     printf("\nCondition: `%s`", yytext); return IDENTIFIER;}
<CONDITION>{DIGIT}+            {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     printf("\nCondition: `%s`", yytext); return INTEGER_LITERAL;}
<CONDITION>{DIGIT}+"."{DIGIT}+ {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     printf("\nCondition: `%s`", yytext); return FLOAT_LITERAL;}
<IF>">" {yylval.line_number = current_line_number; return GREATER_THAN;}
<IF>"<" {yylval.line_number = current_line_number; return LESSER_THAN;}
<IF>">=" {yylval.line_number = current_line_number; return GREATER_EQUALS;}
<IF>"<=" {yylval.line_number = current_line_number; return LESSER_EQUALS;}
<IF>"==" {yylval.line_number = current_line_number; return EQUALS;}
<IF>"!=" {yylval.line_number = current_line_number; return NOT_EQUALS;}
<IF>"+" {yylval.line_number = current_line_number; return PLUS;}
<IF>"-" {yylval.line_number = current_line_number; return MINUS;}
<IF>"*" {yylval.line_number = current_line_number; return MUL;}
<IF>"/" {yylval.line_number = current_line_number; return DIV;}
<IF>"(" {yylval.line_number = current_line_number; return OPEN_PARAENTHESES;}
<IF>")" {yylval.line_number = current_line_number; return CLOSE_PARAENTHESES;}
<IF>"true"  {yylval.line_number = current_line_number; return TRUE;}
<IF>"false" {yylval.line_number = current_line_number; return FALSE;}
<IF>[a-zA-Z][a-zA-Z0-9_]*   {yylval.string_value.value = malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number;
                     return IDENTIFIER;}
<IF>{DIGIT}+            {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return INTEGER_LITERAL;}
<IF>{DIGIT}+"."{DIGIT}+ {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return FLOAT_LITERAL;}
<IF>"}" {BEGIN(FUNCTION_BODY); return CLOSE_BRACES;}
<ELSE>")"{WHITE_SPACE}*"{" {yylval.line_number = current_line_number; BEGIN(ELSE); return OPEN_BRACES;}
<ELSE>">" {yylval.line_number = current_line_number; return GREATER_THAN;}
<ELSE>"<" {yylval.line_number = current_line_number; return LESSER_THAN;}
<ELSE>">=" {yylval.line_number = current_line_number; return GREATER_EQUALS;}
<ELSE>"<=" {yylval.line_number = current_line_number; return LESSER_EQUALS;}
<ELSE>"==" {yylval.line_number = current_line_number; return EQUALS;}
<ELSE>"!=" {yylval.line_number = current_line_number; return NOT_EQUALS;}
<ELSE>"+" {yylval.line_number = current_line_number; return PLUS;}
<ELSE>"-" {yylval.line_number = current_line_number; return MINUS;}
<ELSE>"*" {yylval.line_number = current_line_number; return MUL;}
<ELSE>"/" {yylval.line_number = current_line_number; return DIV;}
<ELSE>"(" {yylval.line_number = current_line_number; return OPEN_PARAENTHESES;}
<ELSE>")" {yylval.line_number = current_line_number; return CLOSE_PARAENTHESES;}
<ELSE>"true"  {yylval.line_number = current_line_number; return TRUE;}
<ELSE>"false" {yylval.line_number = current_line_number; return FALSE;}
<ELSE>[a-zA-Z][a-zA-Z0-9_]*   {yylval.string_value.value = malloc(sizeof(char) * (strlen(yytext)+1));
                     strcpy(yylval.string_value.value,yytext);
                     yylval.string_value.line_number = current_line_number;
                     return IDENTIFIER;}
<ELSE>{DIGIT}+            {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return INTEGER_LITERAL;}
<ELSE>{DIGIT}+"."{DIGIT}+ {yylval.integer_value.value = atoi(yytext);
                     yylval.integer_value.line_number = current_line_number;
                     return FLOAT_LITERAL;}
<ELSE>"{" {yylval.line_number = current_line_number; return OPEN_BRACES;}
<ELSE>"}" {yylval.line_number = current_line_number; return CLOSE_BRACES;}




<CLASS>" "                 {}
<CLASS>\n                  {newLine();}
<CLASS>\t                  {}
<FUNCTION_BODY>" "                 {}
<FUNCTION_BODY>\n                  {newLine();}
<FUNCTION_BODY>\t                  {}
"/*"                {BEGIN(COMMENT);}
<COMMENT>"*/"       {BEGIN(INITIAL);}
<COMMENT>.          {}
<COMMENT>\n         {newLine();}
<IF>\n         {newLine();}
<ELSE>\n         {newLine();}
<CLASS>\n         {newLine();}
<FORMAL_PARAMETERS>\n         {newLine();}
<FUNCTION_BODY>\n         {newLine();}
<CONDITION>\n         {newLine();}
"//"[^\n]*\n        {newLine();}
%%

int yywrap(){return 1;}


/**

*/
// int main(){
//     yylex();
//     return 0;
// }