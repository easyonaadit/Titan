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

ASTprogram program;


// TODO: enforce the rule that all global variables must be declared before function decleration in the parser.
// TODO: support array types
// TODO: the AST parse tree for class_list is built in reverse order. pretty printing it is more diffcult this way.
// TODO: figure out function vs variable types. right now variables can also be assigned a void type.
// TODO: add test cases and build a rudimentary testing library.
// TODO: support multi-dimentional arrays
/** TODO: nested array variables can only support compile time constants right now.
eg:
foo.bar[10].c  -> allowed
foo.bar[n].c  -> not allowed
*/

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
    struct {
        enum { Function_decl, Var_decl} kind;
        union {
        struct ASTfunctionDec_ *func;
        struct ASTinstanceVarDec_ *var;
        } u;
    } funcvardecl;
    struct {
        struct ASTfunctionDecList_ *func_list;
        struct ASTinstanceVarDecList_ *var_list;
    } func_var_decl_list;
}

%token <string_value> IDENTIFIER
%token <integer_value> INTEGER_LITERAL
%token <float_value> FLOAT_LITERAL
%token <bool_value> TRUE FALSE
%token <line_number> CLASS
%token <line_number> OPEN_BRACES CLOSE_BRACES OPEN_PARAENTHESES CLOSE_PARAENTHESES IF ELSE RETURN OPEN_BRACKET CLOSE_BRACKET
%token <line_number> PUBLIC PRIVATE PROTECTED COMMA DOT
%token <line_number> SEMICOLON ASSIGNMENT
%token <string_value> FLOATING_TYPE INTEGER_TYPE BOOLEAN_TYPE VOID
%token <line_number> GREATER_EQUALS GREATER_THAN LESSER_EQUALS LESSER_THAN EQUALS NOT_EQUALS PLUS MINUS MUL DIV

%type <ASTprogram> start
%type <ASTclass> s
%type <ASTinstanceVarDecList> instance_var_decls
%type <ASTexpression> id exp c x f
%type <line_number> access_modifier
%type <string_value> type second_part type_identifier
%type <ASTclassList> class_list
%type <ASTformalList> formals
%type <ASTformal> formal_param
%type <ASTstatementList> body else
%type <ASTstatement> statement
%type <ASTvariable> variable array something class_access
%type <funcvardecl> decl_rest func_var_decl
%type <func_var_decl_list> decls
%start start

%%
start : class_list function_list { $$ = ASTProgram(/*line number = */ 1, $1, $2); printAST($$);}
class_list : class_list s { $$ = ASTClassList(/*line number=*/ 1, $2, $1);}
| { $$ = NULL;}
s : CLASS IDENTIFIER OPEN_BRACES instance_var_decls CLOSE_BRACES { $$ = ASTClass($1, $3.value, $5.var_list, $5.func_list);}

instance_var_decls : instance_var_decls instance_var
| ;

instance_var : type_identifier IDENTIFIER array_brackets SEMICOLON

array_brackets : OPEN_BRACKET CLOSE_BRACKET array_brackets
| ;

type_identifier : INTEGER_TYPE { $$ = $1;}
| BOOLEAN_TYPE { $$ = $1;}
| IDENTIFIER { $$ = $1;}

void_type : VOID { $$ = $1;}

type_function : type_identifier
| void_type

function_list : function_list function
| ;

function : type_function IDENTIFIER OPEN_PARAENTHESES formals CLOSE_PARAENTHESES SEMICOLON { $$.kind = Function_decl; $$.u.func = ASTPrototype(/*line number = */$1, "NULL", "NULL", $2);}
| OPEN_PARAENTHESES formals CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES { 
    $$.kind = Function_decl;
    $$.u.func = ASTFunctionDef(/*line number = */$1, "NULL", "NULL", $2, $5);}


decls : decls func_var_decl {
    if ($2.kind == Var_decl){
        $$.var_list = ASTInstanceVarDecList(/*line number =*/ 1, $2.u.var, $1.var_list);
    }
    else {
        $$.func_list = ASTFunctionDecList(/*line number =*/ 1, $2.u.func, $1.func_list);
    }
}
| { $$.var_list = NULL; $$.func_list = NULL;}

func_var_decl : type IDENTIFIER decl_rest {
    if ($3.kind == Var_decl){
        $3.u.var->type = strdup($1.value);
        $3.u.var->name = strdup($2.value);
        $$ = $3;
    } else {
        $3.u.func->returntype = strdup($1.value);
        $3.u.func->name = strdup($2.value);
        $$ = $3;
    }
}
decl_rest : SEMICOLON { $$.kind = Var_decl; $$.u.var = ASTInstanceVarDec($1, "NULL", "NULL", 0);}
| OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET SEMICOLON { $$.kind = Var_decl; $$.u.var = ASTInstanceVarDec($1, "NULL", "NULL", 1);}
| OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET SEMICOLON { $$.kind = Var_decl; $$.u.var = ASTInstanceVarDec($1, "NULL", "NULL", 2);}
| OPEN_PARAENTHESES formals CLOSE_PARAENTHESES SEMICOLON { $$.kind = Function_decl; $$.u.func = ASTPrototype(/*line number = */$1, "NULL", "NULL", $2);}
| OPEN_PARAENTHESES formals CLOSE_PARAENTHESES block { 
    $$.kind = Function_decl;
    $$.u.func = ASTFunctionDef(/*line number = */$1, "NULL", "NULL", $2, $5);}

access_modifier : PUBLIC
| PRIVATE
| PROTECTED

block : OPEN_BRACES body CLOSE_BRACES

formals : formals formal_param { $$ = ASTFormalList(1, $2, $1);}
| formals COMMA { $$ = $1;}
| { $$ = NULL;}

formal_param : type IDENTIFIER { $$ = ASTFormal(1, $1.value, $2.value, 0);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET { $$ = ASTFormal(1, $1.value, $2.value, 1);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET OPEN_BRACKET CLOSE_BRACKET { $$ = ASTFormal(1, $1.value, $2.value, 2);}

body : body statement { $$ = ASTStatementList(1, $2, $1);}
| { $$ = NULL;}

statement : variable ASSIGNMENT exp SEMICOLON { $$ = ASTAssignStm(1, $1, $3);}
| variable ASSIGNMENT READ_LINE SEMICOLON
| PRINT OPEN_PARAENTHESES exp CLOSE_PARAENTHESES SEMICOLON
| PRINTLN OPEN_PARAENTHESES CLOSE_PARAENTHESES SEMICOLON
| variable ASSIGNMENT IDENTIFIER OPEN_PARAENTHESES actuals CLOSE_PARAENTHESES SEMICOLON { $$ = ASTAssignStm(1, );}
| variable ASSIGNMENT NEW IDENTIFIER OPEN_PARAENTHESES CLOSE_PARAENTHESES SEMICOLON
| variable ASSIGNMENT NEW IDENTIFIER OPEN_BRACKET exp CLOSE_BRACKET array_brackets SEMICOLON
| IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES { $$ = ASTIfStm(1, $3, $6, NULL);}
| IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES else { $$ = ASTIfStm(1, $3, $6, $8);}
| WHILE OPEN_PARAENTHESES exp CLOSE_PARAENTHESES statement
| DO statement WHILE OPEN_PARAENTHESES exp CLOSE_PARAENTHESES
| FOR OPEN_PARAENTHESES for_init SEMICOLON for_exp SEMICOLON for_increment CLOSE_PARAENTHESES statement
| IDENTIFIER OPEN_PARAENTHESES actuals CLOSE_PARAENTHESES SEMICOLON
| variable PLUS PLUS
| variable MINUS MINUS
| OPEN_BRACES body CLOSE_BRACES
| type IDENTIFIER ASSIGNMENT exp SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, 0, $4);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET ASSIGNMENT exp SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, 1, $6);}
| type IDENTIFIER OPEN_BRACKET CLOSE_BRACKET OPEN_BRACKET CLOSE_BRACKET ASSIGNMENT exp SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, 2, $8);}
| RETURN exp SEMICOLON{ $$ = ASTReturnStm(1, $2);}

else : ELSE OPEN_BRACES body CLOSE_BRACES { $$ = $3;}

actuals : actuals variable
| ;

variable : IDENTIFIER { $$ = ASTBaseVar(1, $1.value);}
| class_access { $$ = $1;}
| array { $$ = $1;}

class_access : something DOT second_part { $$ = ASTClassVar(1, $1, $3.value);}

second_part : IDENTIFIER { $$.value = $1.value;}
| IDENTIFIER OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET { $$.value = $1.value; $$.line_number = $3.value;}

something : IDENTIFIER { $$ = ASTBaseVar(1, $1.value);}
| array { $$ = $1;}
| class_access { $$ = $1;}

array : IDENTIFIER OPEN_BRACKET exp CLOSE_BRACKET { $$ = ASTArrayVar(1, ASTBaseVar(1, $1.value), $3);}

type : INTEGER_TYPE { $$ = $1;}
| FLOATING_TYPE { $$ = $1;}
| BOOLEAN_TYPE { $$ = $1;}
| VOID { $$ = $1;}
| IDENTIFIER { $$ = $1;}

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
id : variable { $$ = ASTVarExp($1.line_number, $1);}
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