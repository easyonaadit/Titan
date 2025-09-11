#ifndef AST_H
#define AST_H

#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct expression *expressionTree;

typedef struct ASTprogram_ *ASTprogram;
typedef struct ASTclass_ *ASTclass;
typedef struct ASTclassList_ *ASTclassList;
typedef struct ASTinstanceVarDec_ *ASTinstanceVarDec;
typedef struct ASTinstanceVarDecList_ *ASTinstanceVarDecList;
typedef struct ASTfunctionDec_ *ASTfunctionDec;
typedef struct ASTfunctionDecList_ *ASTfunctionDecList;
typedef struct ASTformal_ *ASTformal;
typedef struct ASTformalList_ *ASTformalList;
typedef struct ASTstatement_ *ASTstatement;
typedef struct ASTstatementList_ *ASTstatementList;
typedef struct ASTexpression_ *ASTexpression;
typedef struct ASTvariable_ *ASTvariable;
typedef struct ASTexpressionList_ *ASTexpressionList;

typedef enum {AST_EQ, AST_NEQ, AST_LT, AST_GT, AST_LEQ, AST_GEQ,
AST_AND, AST_OR, AST_NOT, AST_PLUS, AST_MINUS,
AST_MULTIPLY, AST_DIVIDE} ASToperator;

struct ASTprogram_ {
    int line;
    ASTclassList classes;
    ASTfunctionDecList functiondecs;
};

struct ASTclass_ {
    int line;
    char *name;
    ASTinstanceVarDecList instancevars;
    // ASTfunctionDecList functiondecs;
};

struct ASTclassList_ {
    int line;
    ASTclass first;
    ASTclassList rest;
};

struct ASTinstanceVarDec_ {
    int line;
    char *type;
    char *name;
    int arraydimension;
};

struct ASTinstanceVarDecList_ {
    int line;
    ASTinstanceVarDec first;
    ASTinstanceVarDecList rest;
};

struct ASTfunctionDec_ {
    int line;
    char *returntype;
    char *name;
    ASTformalList formals;
    ASTstatementList body;
};

struct ASTfunctionDecList_ {
    int line;
    ASTfunctionDec first;
    ASTfunctionDecList rest;
};

struct ASTformal_ {
    int line;
    char *type;
    char *name;
    int arraydimension;
};

struct ASTformalList_ {
    int line;
    ASTformal first;
    ASTformalList next;
};

struct ASTstatement_ {
    int line;
    union {
        struct {
            ASTvariable lhs;
            ASTexpression rhs;
        } assignstm;
        struct {
            ASTexpression test;
            ASTstatementList thenstm;
            ASTstatementList elsestm;
        } ifstm;
        struct {
            ASTstatement initialize;
            ASTexpression test;
            ASTstatement increment;
            ASTstatement body;
        } forstm;
        struct {
            ASTexpression test;
            ASTstatement body;
        } whilestm;
        struct {
            ASTexpression test;
            ASTstatement body;
        } dowhilestm;
        struct {
            char *type;
            char *name;
            int arraydimension;
            ASTexpression init;
        } vardecstm;
        struct {
            char *name;
            ASTexpressionList actuals;
        } callstm;
        struct {
            char *name;
            ASTstatementList statements;
        } blockstm;
        struct {
            char *name;
            ASTexpression returnval;
        } returnstm;
    } u;
};

struct ASTstatementList_ {
    int line;
    ASTstatement first;
    ASTstatementList rest;
};

struct ASTexpression_ {
    int line;
    union {
        struct {
            int value;
        } valexp;
        struct {
            ASToperator operator;
            ASTexpression left;
            ASTexpression right;
        } opexp;
        struct {
            ASTvariable var;
        } varexp;
        struct {
            char *name;
            ASTexpressionList actuals;
        } callexp;
        struct {
            char *name;
        } newexp;
        struct {
            char *name;
            ASTexpression size;
            int arraydimension;
        } arrayexp;
    } u;
};

struct ASTexpressionList_ {
    int line;
    ASTexpression first;
    ASTexpressionList rest;
};

struct ASTvariable_ {
    int line;
    union {
        struct {
            char *name;
        } basevar;
        struct {
            ASTvariable base;
            ASTvariable instance;
        } classvar;
        struct {
            ASTvariable base;
            ASTexpression index;
        } arrayvar;
    } u;
};

ASTprogram ASTProgram(int line, ASTclassList classes, ASTfunctionDecList functiondecs);
ASTclass ASTClass(int line, char *name, ASTinstanceVarDecList instancevars);
ASTclassList ASTClassList(int line, ASTclass first, ASTclassList rest);
ASTinstanceVarDec ASTInstanceVarDec(int line, char *type, char *name, int arraydimension);
ASTinstanceVarDecList ASTInstanceVarDecList(int line, ASTinstanceVarDec first, ASTinstanceVarDecList rest);
ASTfunctionDec ASTFunctionDef(int line, char *returntype, char *name, ASTformalList formals, ASTstatementList body);
ASTfunctionDec ASTPrototype(int line, char *returntype, char *name, ASTformalList formals);
ASTfunctionDecList ASTFunctionDecList(int line, ASTfunctionDec first, ASTfunctionDecList rest);
ASTformal ASTFormal(int line, char *type, char *name, int arraydimension);
ASTformalList ASTFormalList(int line, ASTformal first, ASTformalList rest);
ASTstatement ASTAssignStm(int line, ASTvariable lhs, ASTexpression rhs);
ASTstatement ASTIfStm(int line, ASTexpression test, ASTstatementList thenstm, ASTstatementList elsestm);
ASTstatement ASTForStm(int line, ASTstatement initialize, ASTexpression test, ASTstatement increment, ASTstatement body);
ASTstatement ASTWhileStm(int line, ASTexpression test, ASTstatement body);
ASTstatement ASTDoWhileStm(int line, ASTexpression test, ASTstatement body);
ASTstatement ASTVarDecStm(int line, char *type, char *name, int arraydimension, ASTexpression init);
ASTstatement ASTCallStm(int line, char *name, ASTexpressionList actuals);
ASTstatement ASTBlockStm(int line, ASTstatementList statements);
ASTstatement ASTReturnStm(int line, ASTexpression returnval);
ASTstatement ASTEmptyStm(int line);
ASTstatementList ASTStatementList(int line, ASTstatement first, ASTstatementList rest);
ASTexpression ASTIntLiteralExp(int line, int value);
ASTexpression ASTBoolLiteralExp(int line, int value);
ASTexpression ASTOpExp(int line, ASToperator operator, ASTexpression left, ASTexpression right);
ASTexpression ASTVarExp(int line, ASTvariable var);
ASTexpression ASTCallExp(int line, char *name, ASTexpressionList actuals);
ASTexpression ASTNewExp(int line, char *name);
ASTexpression ASTNewArrayExp(int line, char *name, ASTexpression size, int arraydimension);
ASTexpressionList ASTExpressionList(int line, ASTexpression first, ASTexpressionList rest);
ASTvariable ASTBaseVar(int line, char *name);
ASTvariable ASTClassVar(int line, ASTvariable base, ASTvariable instance);
ASTvariable ASTArrayVar(int line, ASTvariable base, ASTexpression index);

void printAST(ASTprogram program);

#endif