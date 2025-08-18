%{
// ----------------------------------
// bison -y -d parser.y -Wcounterexamples 
// ----------------------------------
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
extern int current_line_number;
extern FILE *yyin;
#define yywrap() 1
int yyerror(char *s);
int yylex();
int yyparse(void);


%}

%union{
    struct{
        int value; 
        int line_number;
    } integer_value;
    struct{
        float value; 
        int line_number;
    } float_value;
    struct{
        uint8_t value; 
        int line_number;
    } bool_value;
    struct{
        char *value;
        int line_number;
    } string_value;
    struct{
        char *name;
        // char *access_modifier;
        int line_number;
    } class_declaration;
    struct{
        char *name;
        char *type;
        int line_number;
    } function_declaration;
    struct{
        char *name;
        char *type;
        char *value;
        int line_number;
    } variable_declaration;
    int line_number;
} 

%token <class_declaration> CLASS_DECL
%token <function_declaration> FUNCTION_DECL
%token <variable_declaration> GLOBAL_VAR_DECL FORMAL_PARAMETER VAR_DECL VAR_INITIALIZATION VAR_ASSIGN
%token <line_number> RETURN SEMICOLON IF OPEN_BRACES CLOSE_BRACES GREATER_EQUALS GREATER_THAN LESSER_EQUALS LESSER_THAN EQUALS NOT_EQUALS ELSE PLUS MINUS MUL DIV OPEN_PARAENTHESES CLOSE_PARAENTHESES TRUE FALSE
%token <integer_value> INTEGER_LITERAL
%token <float_value> FLOAT_LITERAL
%token <string_value> IDENTIFIER


%%
start : s 
s : CLASS_DECL class_body {printf("\n");}
| ;

class_body : global_variable function

global_variable : GLOBAL_VAR_DECL global_variable
| ;

function : function_block function
| ;

function_block : FUNCTION_DECL formal_parameters function_body

formal_parameters : FORMAL_PARAMETER formal_parameters
| ;

function_body : block
| ;

block : statement block
| statement;

statement : return_statement
| variable_statement
| if_statement

return_statement : RETURN exp SEMICOLON

variable_statement : VAR_INITIALIZATION
| VAR_DECL
| VAR_ASSIGN

if_statement : IF exp OPEN_BRACES block CLOSE_BRACES
| IF exp OPEN_BRACES block CLOSE_BRACES else

else : ELSE OPEN_BRACES block CLOSE_BRACES

exp : exp GREATER_THAN c
| exp LESSER_THAN c
| exp GREATER_EQUALS c
| exp LESSER_EQUALS c
| exp EQUALS c
| exp NOT_EQUALS c
| c
c : c PLUS x
| c MINUS x
| x
x : x MUL f
| x DIV f
| f
f : id
| OPEN_PARAENTHESES exp CLOSE_PARAENTHESES

id : IDENTIFIER
| INTEGER_LITERAL
| FLOAT_LITERAL
| bool_val

bool_val : TRUE
| FALSE



%%

int main(int argc, char **argv){
    if (argc < 2) {
        fprintf(stderr, "Usage: %s <input_file>\n", argv[0]);
        return 1;
    }

    // Try to open the file
    FILE *file = fopen(argv[1], "r");
    if(!file) {
        printf("Error opening file: ");
        perror(argv[1]);
        return 1;
    }

    // Set Flec input stream to the opened file
    yyin = file;

    // Start parsing
    int result = yyparse();

    //Clean up
    fclose(file);

    if (result == 0) {
        printf("Parse successful\n");
    }
    return result;
}
int yyerror(char *s){
    fprintf(stderr, "%s:%d : %s\n", __FILE__,current_line_number, s);
    return 0;
}