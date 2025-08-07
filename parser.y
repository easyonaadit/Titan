%{
// ----------------------------------
// bison -y -d parser.y
// ----------------------------------
#include <stdio.h>
#include <stdint.h>
extern int current_line_number;
#define yywrap() 1

int yylex();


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
%token <bool_value> TRUE FALSE
%token <integer_value> INTEGER_LITERAL
%token <float_value_value> FLOAT_LITERAL
%token <line_number> CLASS INTEGER_TYPE FLOATING_TYPE BOOLEAN_TYPE VOID_TYPE RETURN IF ELSE NEW
%token <line_number> OPEN_BRACES CLOSE_BRACES OPEN_PARAENTHESES CLOSE_PARAENTHESES OPEN_BRACKET CLOSE_BRACKET
%token <line_number> PLUS MINUS MUL DIV
%token <line_number> PUBLIC PRIVATE PROTECTED
%token <line_number> INTEGER FLOATING_POINT BOOLEAN
%token <line_number> ASSIGNMENT SEMICOLON COMMA GREATER_EQUALS GREATER_THAN LESSER_EQUALS LESSER_THAN EQUALS NOT_EQUALS

%%
start : s 
s : access_modifier CLASS classname OPEN_BRACES class_body CLOSE_BRACES

access_modifier : PUBLIC
| PRIVATE
| PROTECTED
| ;

classname : IDENTIFIER

class_body : b
b : var_init b
| var_decl b
| var_assign b
| t
| ;

var_decl : type IDENTIFIER SEMICOLON
var_init : type IDENTIFIER ASSIGNMENT var_val SEMICOLON
var_assign : IDENTIFIER ASSIGNMENT var_val SEMICOLON
var_val : TRUE
| FALSE
| INTEGER_LITERAL
| FLOAT_LITERAL
| call_statement
type : INTEGER_TYPE
| FLOATING_TYPE
| BOOLEAN_TYPE

t : function t
| ;

function : return_type IDENTIFIER OPEN_PARAENTHESES formal_parameters CLOSE_PARAENTHESES OPEN_BRACES function_body CLOSE_BRACES

return_type : VOID_TYPE
| INTEGER_TYPE
| FLOATING_TYPE
| BOOLEAN_TYPE

formal_parameters : formal_param next_formal_param
| ;
formal_param : type IDENTIFIER
next_formal_param : COMMA formal_param next_formal_param
| ;

function_body : block
block : statement block
| ;
statement : if_statement
| variable_statement
| call_statement
| return_statement

return_statement : RETURN IDENTIFIER SEMICOLON
variable_statement : var_init
| var_decl
| var_assign
call_statement : IDENTIFIER OPEN_PARAENTHESES actual_parameters CLOSE_PARAENTHESES SEMICOLON
actual_parameters : IDENTIFIER next_actual_param
| ;
next_actual_param : COMMA IDENTIFIER next_actual_param
| ;

if_statement : IF OPEN_PARAENTHESES condition CLOSE_PARAENTHESES statement SEMICOLON
| IF OPEN_PARAENTHESES condition CLOSE_PARAENTHESES OPEN_BRACES block CLOSE_BRACES
| IF OPEN_PARAENTHESES condition CLOSE_PARAENTHESES statement SEMICOLON else
| IF OPEN_PARAENTHESES condition CLOSE_PARAENTHESES OPEN_BRACES block CLOSE_BRACES else

else : ELSE statement
| else OPEN_BRACES block CLOSE_BRACES

condition : p GREATER_THAN q
| p LESSER_THAN q
| p GREATER_EQUALS q
| p LESSER_EQUALS q
| p EQUALS q
| p NOT_EQUALS q

p : exp
q : exp
exp : exp PLUS x
| exp MINUS x
| x
x : x MUL f
| x DIV f
f : IDENTIFIER
| INTEGER_LITERAL
| FLOAT_LITERAL
| BOOLEAN
| array
| variable
| constant
| bool_val
| OPEN_PARAENTHESES exp CLOSE_PARAENTHESES

array : IDENTIFIER OPEN_BRACKET array_index CLOSE_BRACKET multi_dimentional_array
variable : IDENTIFIER
constant : INTEGER_LITERAL
| FLOAT_LITERAL
bool_val : TRUE
| FALSE

array_variable : array_decl
| array_init
| array_assign

array_index : IDENTIFIER
| INTEGER_LITERAL
array_decl : type IDENTIFIER OPEN_BRACKET array_index CLOSE_BRACKET multi_dimentional_array SEMICOLON
multi_dimentional_array : OPEN_BRACKET array_index CLOSE_BRACKET multi_dimentional_array
| ;
array_init : type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET multi_dimentional_array_init ASSIGNMENT NEW type OPEN_BRACKET array_index CLOSE_BRACKET multi_dimentional_array SEMICOLON
multi_dimentional_array_init : OPEN_BRACKET CLOSE_BRACKET multi_dimentional_array_init
| ;
array_assign : IDENTIFIER OPEN_BRACKET array_index CLOSE_BRACKET multi_dimentional_array_assign ASSIGNMENT array_vals SEMICOLON
multi_dimentional_array_assign : OPEN_BRACKET array_index CLOSE_BRACKET multi_dimentional_array_assign
| ;
array_vals : IDENTIFIER
| INTEGER_LITERAL
| FLOAT_LITERAL
| BOOLEAN
| condition
| exp


%%

int main(){
    yyparse();
    return 0;
}
int yyerror(char *s){
    fprintf(stderr, "%s:%d : %s: %s\n", __FILE__,current_line_number, s, yylval);
    return 0;
}