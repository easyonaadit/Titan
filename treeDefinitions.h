#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>

typedef struct expression *expressionTree;

typedef enum {PlusOp, MinusOp, TimesOp, DivideOp} optype;
typedef enum {operatorExp, constExp, variableExp} Kind;

struct expression {
    Kind kind;
    union {
        struct {
            optype op;
            expressionTree left;
            expressionTree right;
        } oper;
        int constantval;
        char *variable;
    } u;
};

expressionTree operatorExpression(optype op, expressionTree left, expressionTree right);
expressionTree IdentifierExpression(char *variable);
expressionTree ConstantExpression(int constantval);