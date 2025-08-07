%{
// ----------------------------------
// bison -y -d parser.y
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
    int line_number;
} 

%token <string_value> IDENTIFIER
%token <integer_value> INTEGER_LITERAL
%token <float_value> FLOAT_LITERAL
%token <bool_value> TRUE FALSE
%token <line_number> CLASS
%token <line_number> OPEN_BRACES CLOSE_BRACES
%token <line_number> PUBLIC PRIVATE PROTECTED
%token <line_number> FLOATING_TYPE INTEGER_TYPE BOOLEAN_TYPE SEMICOLON ASSIGNMENT

%%
start : s 
s : access_modifier CLASS classname OPEN_BRACES class_body CLOSE_BRACES

access_modifier : PUBLIC
| PRIVATE
| PROTECTED
| ;

classname : IDENTIFIER

class_body : var_init class_body
| var_decl class_body
| var_assign class_body
| ;

var_decl : type IDENTIFIER SEMICOLON
var_init : type IDENTIFIER ASSIGNMENT var_val SEMICOLON
var_assign : IDENTIFIER ASSIGNMENT var_val SEMICOLON

var_val : TRUE
| FALSE
| INTEGER_LITERAL
| FLOAT_LITERAL

type : INTEGER_TYPE
| FLOATING_TYPE
| BOOLEAN_TYPE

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