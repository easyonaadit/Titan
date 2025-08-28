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
// TODO: add support for unary operators: i++, i--
// TODO: for `if` and `else` statements, braces are required, even if there is only one statement in the body. Modify this to work without braces if there is only one statement in the body.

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
    struct ASTexpressionList_ * ASTexpressionList;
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
%token <line_number> CLASS READ_LINE PRINT PRINTLN NEW WHILE DO FOR AND OR
%token <line_number> OPEN_BRACES CLOSE_BRACES OPEN_PARAENTHESES CLOSE_PARAENTHESES IF ELSE RETURN OPEN_BRACKET CLOSE_BRACKET
%token <line_number> PUBLIC PRIVATE PROTECTED COMMA DOT
%token <line_number> SEMICOLON ASSIGNMENT
%token <string_value> FLOATING_TYPE INTEGER_TYPE BOOLEAN_TYPE VOID
%token <line_number> GREATER_EQUALS GREATER_THAN LESSER_EQUALS LESSER_THAN EQUALS NOT_EQUALS PLUS MINUS MUL DIV

%type <ASTprogram> start
%type <ASTclass> s
%type <ASTinstanceVarDecList> instance_var_decls
%type <ASTexpression> id exp c x f for_exp h
%type <line_number> access_modifier array_brackets
%type <string_value> type second_part type_identifier void_type type_function
%type <ASTclassList> class_list
%type <ASTfunctionDecList> function_list
%type <ASTfunctionDec> function
%type <ASTformalList> formals
%type <ASTformal> formal_param
%type <ASTstatementList> body else
%type <ASTstatement> statement for_init for_increment
%type <ASTexpressionList> actuals
%type <ASTvariable> variable array something class_access
%type <ASTinstanceVarDec> instance_var
%type <funcvardecl> decl_rest func_var_decl
%type <func_var_decl_list> decls
%start start

%%
start : class_list function_list { $$ = ASTProgram(/*line number = */ 1, $1, $2); printf("CLAss is null2222\n");}
class_list : class_list s { $$ = ASTClassList(/*line number=*/ 1, $2, $1);}
| { $$ = NULL;printf("CLAss is null\n");}
s : CLASS IDENTIFIER OPEN_BRACES instance_var_decls CLOSE_BRACES { $$ = ASTClass(1, $2.value, $4);}

instance_var_decls : instance_var_decls instance_var { $$ = ASTInstanceVarDecList(1, $2, $1);}
| { $$ = NULL;}

instance_var : type_identifier IDENTIFIER array_brackets SEMICOLON { $$ = ASTInstanceVarDec(1, $1.value, $2.value, $3);}

array_brackets : array_brackets OPEN_BRACKET CLOSE_BRACKET { $$ = 1 + $1;}
| { $$ = 0;}

type_identifier : INTEGER_TYPE { $$ = $1;}
| BOOLEAN_TYPE { $$ = $1;}
| IDENTIFIER { $$ = $1;}

void_type : VOID { $$ = $1;}

type_function : type_identifier { $$ = $1;}
| void_type { $$ = $1;}

function_list : function_list function { $$ = ASTFunctionDecList(1, $2, $1);}
| { $$ = NULL;printf("function is null\n");}

function : type_function IDENTIFIER OPEN_PARAENTHESES formals CLOSE_PARAENTHESES SEMICOLON { $$ = ASTPrototype(/*line number = */1, $1.value, $2.value, $4);}
| type_function IDENTIFIER OPEN_PARAENTHESES formals CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES { 
    $$ = ASTFunctionDef(/*line number = */1, $1.value, $2.value, $4, $7);}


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
    $$.kind = Function_decl;}

access_modifier : PUBLIC
| PRIVATE
| PROTECTED

block : OPEN_BRACES body CLOSE_BRACES

formals : formals formal_param { $$ = ASTFormalList(1, $2, $1);}
| formals COMMA { $$ = $1;}
| { $$ = NULL;}

formal_param : type_identifier IDENTIFIER array_brackets { $$ = ASTFormal(1, $1.value, $2.value, $3);}

body : body statement { $$ = ASTStatementList(1, $2, $1);}
| { $$ = NULL;}

variable : IDENTIFIER { $$ = ASTBaseVar(1, $1.value);printf("MAKing th e VARIABLEEEEE!\n");}
| class_access { $$ = $1;printf("MAKing th e VARIABLEEEEE!323432\n");}
| array { $$ = $1;printf("MAKing th e dfskajdbkjbE!\n");}

class_access : something DOT something { $$ = ASTClassVar(1, $1, $3);}

second_part : IDENTIFIER { $$.value = $1.value;}
| IDENTIFIER OPEN_BRACKET INTEGER_LITERAL CLOSE_BRACKET { $$.value = $1.value; $$.line_number = $3.value;}

something : IDENTIFIER { $$ = ASTBaseVar(1, $1.value);}
| array { $$ = $1;}
| class_access { $$ = $1;}

array : IDENTIFIER OPEN_BRACKET exp CLOSE_BRACKET { $$ = ASTArrayVar(1, ASTBaseVar(1, $1.value), $3);}

statement : variable ASSIGNMENT exp SEMICOLON { $$ = ASTAssignStm(1, $1, $3);}
| variable ASSIGNMENT READ_LINE SEMICOLON { $$ = ASTAssignStm(1, $1, NULL);}
| PRINT OPEN_PARAENTHESES actuals CLOSE_PARAENTHESES SEMICOLON { $$ = ASTCallStm(1, "print", $3);}
| PRINTLN OPEN_PARAENTHESES CLOSE_PARAENTHESES SEMICOLON { $$ = ASTCallStm(1, "println", NULL);}
| variable ASSIGNMENT IDENTIFIER OPEN_PARAENTHESES actuals CLOSE_PARAENTHESES SEMICOLON { printf("inside the clal\n");$$ = ASTAssignStm(1, $1, ASTCallExp(1, $3.value, $5));printf("outside3 the clal\n");}
| variable ASSIGNMENT NEW type OPEN_PARAENTHESES CLOSE_PARAENTHESES SEMICOLON { $$ = ASTAssignStm(1, $1, ASTNewExp(1, $4.value));}
| variable ASSIGNMENT NEW type OPEN_BRACKET exp CLOSE_BRACKET array_brackets SEMICOLON {printf("new array\n"); $$ = ASTAssignStm(1, $1, ASTNewArrayExp(1, $4.value, $6, $8+1));}
| IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES { $$ = ASTIfStm(1, $3, $6, NULL);}
| IF OPEN_PARAENTHESES exp CLOSE_PARAENTHESES OPEN_BRACES body CLOSE_BRACES else { $$ = ASTIfStm(1, $3, $6, $8);}
| WHILE OPEN_PARAENTHESES exp CLOSE_PARAENTHESES statement { $$ = ASTWhileStm(1, $3, $5);}
| DO statement WHILE OPEN_PARAENTHESES exp CLOSE_PARAENTHESES { $$ = ASTDoWhileStm(1, $5, $2);}
| FOR OPEN_PARAENTHESES for_init SEMICOLON for_exp SEMICOLON for_increment CLOSE_PARAENTHESES statement { $$ = ASTForStm(1, $3, $5, $7, $9);}
| FOR OPEN_PARAENTHESES for_init SEMICOLON for_exp SEMICOLON for_increment CLOSE_PARAENTHESES SEMICOLON { $$ = ASTForStm(1, $3, $5, $7, NULL);}
| IDENTIFIER OPEN_PARAENTHESES actuals CLOSE_PARAENTHESES SEMICOLON { printf("inside the call statement \n");$$ = ASTCallStm(1, $1.value, $3);printf("outside the call statement\n");}
| OPEN_BRACES body CLOSE_BRACES { $$ = ASTBlockStm(1, $2);}
| type IDENTIFIER array_brackets ASSIGNMENT exp SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, $3, $5);}
| type IDENTIFIER array_brackets SEMICOLON { $$ = ASTVarDecStm(1, $1.value, $2.value, $3, NULL);}
| RETURN exp SEMICOLON{ $$ = ASTReturnStm(1, $2);}

for_init : variable ASSIGNMENT exp { $$ = ASTAssignStm(1, $1, $3);}
| type IDENTIFIER array_brackets ASSIGNMENT exp { $$ = ASTVarDecStm(1, $1.value, $2.value, $3, $5);}
| { $$ = ASTEmptyStm(1);}

for_exp : exp { $$ = $1;}
| { $$ = NULL;}

for_increment : variable ASSIGNMENT exp { $$ = ASTAssignStm(1, $1, $3);}
| { $$ = ASTEmptyStm(1);}

else : ELSE OPEN_BRACES body CLOSE_BRACES { $$ = $3;}

actuals : actuals exp { printf("inside the actuals\n");$$ = ASTExpressionList(1, $2, $1);printf("outside3 the acutal\n");}
| actuals COMMA { $$ = $1;}
| { $$ = NULL;printf("null actuals\n");}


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
x : x MUL h { $$ = ASTOpExp($2, AST_MULTIPLY, $1, $3);}
| x DIV h { $$ = ASTOpExp($2, AST_DIVIDE, $1, $3);}
| h { $$ = $1;}
h : h AND f { $$ = ASTOpExp($2, AST_AND, $1, $3);}
| h OR f { $$ = ASTOpExp($2, AST_OR, $1, $3);}
| f { $$ = $1;}
f : id { $$ = $1;}
| OPEN_PARAENTHESES exp CLOSE_PARAENTHESES { $$ = $2;}
id : variable { $$ = ASTVarExp(1, $1);}
| IDENTIFIER OPEN_PARAENTHESES actuals CLOSE_PARAENTHESES { $$ = ASTCallExp(1, $1.value, $3);}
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