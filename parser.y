%{
// ----------------------------------
// bison -y -d parser.y
// ----------------------------------
#include "AST.h"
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
    char *name;
    struct ASTexpression_ *ASTexpression;
    struct ASTprogram_ *ASTprogram;
    struct ASTclass_ *ASTclass;
    struct ASTinstanceVarDecList_ *ASTinstanceVarDecList;
    struct ASTinstanceVarDec_ *ASTinstanceVarDec;
    struct ASTclassList_ *ASTclassList;
    struct ASTfunctionDecList_ *ASTfunctionDecList;
    struct ASTfunctionDec_ *ASTfunctionDec;
    struct ASTformalList_ *ASTformalList;
    struct ASTformal_ *ASTformal;
    struct ASTstatementList_* ASTstatementList;
    struct ASTstatement_ *ASTstatement;
    struct ASTvariable_ *ASTvariable;
} 

%token <string_value> IDENTIFIER
%token <integer_value> INTEGER_LITERAL
%token <float_value> FLOAT_LITERAL
%token <bool_value> TRUE FALSE
%token <line_number> CLASS
%token <line_number> OPEN_BRACES CLOSE_BRACES OPEN_PARAENTHESES CLOSE_PARAENTHESES IF ELSE RETURN OPEN_BRACKET CLOSE_BRACKET
%token <line_number> PUBLIC PRIVATE PROTECTED COMMA
%token <line_number> SEMICOLON ASSIGNMENT
%token <string_value> FLOATING_TYPE INTEGER_TYPE BOOLEAN_TYPE VOID
%token <line_number> GREATER_EQUALS GREATER_THAN LESSER_EQUALS LESSER_THAN EQUALS NOT_EQUALS PLUS MINUS MUL DIV

%type <ASTprogram> start
%type <ASTclass> s
%type <ASTexpression> id exp c x f decl_rest
%type <line_number> access_modifier
%type <ASTinstanceVarDec> var
%type <string_value> type return_type
%type <ASTinstanceVarDecList> instance_vars
%type <ASTclassList> class_list
%type <ASTfunctionDecList> functions_list
%type <ASTfunctionDec> function
%type <ASTformalList> formals
%type <ASTformal> formal_param
%type <ASTstatementList> body else
%type <ASTstatement> statement
%type <ASTvariable> variable

%%
start : class_list {printf("DONEEEE\n"); $$ = ASTProgram(/*line number = */ 1, $1);}
class_list : class_list s { $$ = ASTClassList(/*line number=*/ 1, $2, $1);}
| { $$ = NULL;}
s : access_modifier CLASS IDENTIFIER OPEN_BRACES instance_vars functions_list CLOSE_BRACES { $$ = ASTClass($1, $3.value, $5, $6);}

instance_vars : instance_vars var { $$ = ASTInstanceVarDecList(/*line number =*/ 1, $2, $1);}
| { $$ = NULL;}

var : type IDENTIFIER SEMICOLON { $$ = ASTInstanceVarDec($2.line_number, $1.value, $2.value, 0);}
| type IDENTIFIER OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET SEMICOLON { $$ = ASTInstanceVarDec($2.line_number, $1.value, $2.value, 1);}
| type IDENTIFIER OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET SEMICOLON { $$ = ASTInstanceVarDec($2.line_number, $1.value, $2.value, 2);}
decl_rest : SEMICOLON { $$ = NULL;}
| ASSIGNMENT exp SEMICOLON {$$ = $2;}

access_modifier : PUBLIC
| PRIVATE
| PROTECTED

functions_list : functions_list function { $$ = ASTFunctionDecList(/*line number =*/1, $2, $1);}
| { $$ = NULL;}

function : return_type IDENTIFIER OPEN_PARAENTHESES formals CLOSE_PARAENTHESES SEMICOLON { $$ = ASTPrototype(/*line number = */1, $1.value, $2.value, $4);}
| return_type IDENTIFIER OPEN_PARAENTHESES formals CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES { 
    $$ = ASTFunctionDef(/*line number = */1, $1.value, $2.value, $4, $7);}

formals : formals formal_param { $$ = ASTFormalList(1, $2, $1);}
| formals COMMA { $$ = $1;}
| { $$ = NULL;}

formal_param : type IDENTIFIER { $$ = ASTFormal(1, $1.value, $2.value, 0);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET { $$ = ASTFormal(1, $1.value, $2.value, 1);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET OPEN_BRACKET CLOSE_BRACKET { $$ = ASTFormal(1, $1.value, $2.value, 2);}

return_type : INTEGER_TYPE { $$ = $1;}
| FLOATING_TYPE { $$ = $1;}
| BOOLEAN_TYPE { $$ = $1;}
| VOID { $$ = $1;}

body : body statement { $$ = ASTStatementList(1, $2, $1);}
| { $$ = NULL;}

statement : variable ASSIGNMENT exp SEMICOLON { $$ = ASTAssignStm(1, $1, $3);}
| IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES { $$ = ASTIfStm(1, $3, $6, NULL);}
| IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES else { $$ = ASTIfStm(1, $3, $6, $8);}
| type IDENTIFIER ASSIGNMENT exp SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, 0, $4);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET ASSIGNMENT exp SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, 1, $6);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET OPEN_BRACKET CLOSE_BRACKET ASSIGNMENT exp SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, 2, $8);}
| RETURN exp { $$ = ASTReturnStm(1, $2);}

else : ELSE OPEN_BRACES body CLOSE_BRACES { $$ = $3;}

variable : IDENTIFIER { $$ = ASTBaseVar(1, $1.value);}

decleration : type IDENTIFIER decleration_rest

decleration_rest : SEMICOLON
| ASSIGNMENT variable SEMICOLON
| OPEN_PARAENTHESES  CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES

type : INTEGER_TYPE { $$ = $1;}
| FLOATING_TYPE { $$ = $1;}
| BOOLEAN_TYPE { $$ = $1;}

exp : exp GREATER_THAN c { $$ = ASTOpExp($2, AST_GT, $1, $3);}
| exp LESSER_THAN c { $$ = ASTOpExp($2, AST_LT, $1, $3);}
| exp GREATER_EQUALS c { $$ = ASTOpExp($2, AST_GEQ, $1, $3);}
| exp LESSER_EQUALS c { $$ = ASTOpExp($2, AST_LEQ, $1, $3);}
| exp EQUALS c { $$ = ASTOpExp($2, AST_EQ, $1, $3);}
| exp NOT_EQUALS c { $$ = ASTOpExp($2, AST_NEQ, $1, $3);}
| c { $$ = $1;}
c : c PLUS x { $$ = ASTOpExp($2, AST_PLUS, $1, $3);}
| c MINUS x { $$ = ASTOpExp($2, AST_MINUS, $1, $3);}
| x { $$ = $1;}
x : x MUL f { $$ = ASTOpExp($2, AST_MULTIPLY, $1, $3);}
| x DIV f { $$ = ASTOpExp($2, AST_DIVIDE, $1, $3);}
| f { $$ = $1;}
f : id { $$ = $1;}
| OPEN_PARAENTHESES exp CLOSE_PARAENTHESES { $$ = $2;}
id : IDENTIFIER { $$ = ASTVarExp($1.line_number, ASTBaseVar($1.line_number, $1.value));}
| INTEGER_LITERAL { $$ = ASTIntLiteralExp($1.line_number, $1.value);}
| TRUE { $$ = ASTBoolLiteralExp($1.line_number, 1);}
| FALSE { $$ = ASTBoolLiteralExp($1.line_number, 0);}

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