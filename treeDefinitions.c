#include <stdio.h>
#include "treeDefinitions.h"

expressionTree operatorExpression(optype op, expressionTree left, expressionTree right) {
    expressionTree retval = (expressionTree) malloc(sizeof(struct expression));
    retval->kind = operatorExp;
    retval->u.oper.op = op;
    retval->u.oper.left = left;
    retval->u.oper.right = right;
    return retval;
}
expressionTree IdentifierExpression(char *variable) {
    expressionTree retval = (expressionTree) malloc(sizeof(struct expression));
    retval->kind = variableExp;
    retval->u.variable = variable;
    return retval;
}
expressionTree ConstantExpression(int constantval) {
    expressionTree retval = (expressionTree) malloc(sizeof(struct expression));
    retval->kind = constExp;
    retval->u.constantval = constantval;
    return retval;
}