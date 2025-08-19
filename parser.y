%{
// ----------------------------------
// bison -y -d parser.y
// ----------------------------------
#include "treeDefinitions.h"
extern int current_line_number;
extern FILE *yyin;
#define yywrap() 1
int yyerror(char *s);
int yylex();
int yyparse(void);

expressionTree root;


// TODO: enforce the rule that all global variables must be declared before function decleration in the parser.
// TODO: support array types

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
        int8_t value; 
        int line_number;
    } bool_value;
    struct{
        char *value;
        int line_number;
    } string_value;
    int line_number;
    struct expression *expression_Tree;
} 

%token <string_value> IDENTIFIER
%token <integer_value> INTEGER_LITERAL
%token <float_value> FLOAT_LITERAL
%token <bool_value> TRUE FALSE
%token <line_number> CLASS
%token <line_number> OPEN_BRACES CLOSE_BRACES OPEN_PARAENTHESES CLOSE_PARAENTHESES IF ELSE RETURN
%token <line_number> PUBLIC PRIVATE PROTECTED VOID
%token <line_number> FLOATING_TYPE INTEGER_TYPE BOOLEAN_TYPE SEMICOLON ASSIGNMENT
%token <line_number> GREATER_EQUALS GREATER_THAN LESSER_EQUALS LESSER_THAN EQUALS NOT_EQUALS PLUS MINUS MUL DIV

%type <expression_Tree> id

%%
start : s
s : access_modifier CLASS classname OPEN_BRACES class_body CLOSE_BRACES

access_modifier : PUBLIC
| PRIVATE
| PROTECTED
| ;

classname : IDENTIFIER

class_body : class_body decleration
| ;

decleration : type IDENTIFIER decleration_rest

decleration_rest : SEMICOLON
| ASSIGNMENT var_val SEMICOLON
| OPEN_PARAENTHESES formal_parameters CLOSE_PARAENTHESES block

formal_parameters : formal_parameters formal_param
| ;
formal_param : type IDENTIFIER

block : OPEN_BRACES body CLOSE_BRACES
body : body statement
| ;

statement : if_statement
| var_statement
| return_statement

return_statement : RETURN exp SEMICOLON
if_statement : IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES block
| IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES block else


else : ELSE block

var_statement : type IDENTIFIER SEMICOLON
| type IDENTIFIER ASSIGNMENT var_val SEMICOLON
| IDENTIFIER ASSIGNMENT var_val SEMICOLON

var_val : TRUE
| FALSE
| INTEGER_LITERAL
| FLOAT_LITERAL

type : INTEGER_TYPE
| FLOATING_TYPE
| BOOLEAN_TYPE
| VOID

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
| INTEGER_LITERAL { $$ = ConstantExpression($1.value);}
| FLOAT_LITERAL
| TRUE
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