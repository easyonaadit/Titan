#include <stdio.h>
#include "AST.h"

ASTprogram ASTProgram(int line, ASTclassList classes, ASTfunctionDecList functiondecs) {
    ASTprogram retval = (ASTprogram) malloc(sizeof(struct ASTprogram_));
    retval->line = line;
    retval->classes = classes;
    retval->functiondecs = functiondecs;
    return retval;
}

ASTclass ASTClass(int line, char *name, ASTinstanceVarDecList instancevars) {
    ASTclass retval = (ASTclass) malloc(sizeof(struct ASTclass_));
    retval->line = line;
    retval->name = strdup(name);
    retval->instancevars = instancevars;
    // retval->functiondecs = functiondecs;
    return retval;
}

ASTclassList ASTClassList(int line, ASTclass first, ASTclassList rest) {
    if(!rest) {
        ASTclassList retval = (ASTclassList) malloc(sizeof(struct ASTclassList_));
        retval->line = line;
        retval->first = first;
        retval->rest = NULL;
        return retval;
    }
    ASTclassList temp = rest;
    while(temp->rest != NULL) temp = temp->rest;
    ASTclassList retval = (ASTclassList) malloc(sizeof(struct ASTclassList_));
    retval->line = line;
    retval->first = first;
    retval->rest = NULL;
    temp->rest = retval;
    return rest;
}

ASTinstanceVarDec ASTInstanceVarDec(int line, char *type, char *name, int arraydimension) {
    ASTinstanceVarDec retval = (ASTinstanceVarDec) malloc(sizeof(struct ASTinstanceVarDec_));
    retval->line = line;
    retval->type = strdup(type);
    retval->name = strdup(name);
    retval->arraydimension = arraydimension;
    return retval;
}

ASTinstanceVarDecList ASTInstanceVarDecList(int line, ASTinstanceVarDec first, ASTinstanceVarDecList rest) {
    ASTinstanceVarDecList retval = (ASTinstanceVarDecList) malloc(sizeof(struct ASTinstanceVarDecList_));
    retval->line = line;
    retval->first = first;
    retval->rest = rest;
    return retval;
}

ASTfunctionDec ASTFunctionDef(int line, char *returntype, char *name, ASTformalList formals, ASTstatementList body) {
    ASTfunctionDec retval = (ASTfunctionDec) malloc(sizeof(struct ASTfunctionDec_));
    retval->line = line;
    retval->returntype = strdup(returntype);
    retval->name = strdup(name);
    retval->formals = formals;
    retval->body = body;
    return retval;
}

ASTfunctionDec ASTPrototype(int line, char *returntype, char *name, ASTformalList formals) {
    ASTfunctionDec retval = (ASTfunctionDec) malloc(sizeof(struct ASTfunctionDec_));
    retval->line = line;
    retval->returntype = strdup(returntype);
    retval->name = strdup(name);
    retval->formals = formals;
    retval->body = NULL;
    return retval;
}

ASTfunctionDecList ASTFunctionDecList(int line, ASTfunctionDec first, ASTfunctionDecList rest) {
    if(!rest) {
        ASTfunctionDecList retval = (ASTfunctionDecList) malloc(sizeof(struct ASTfunctionDecList_));
        retval->line = line;
        retval->first = first;
        retval->rest = NULL;
        return retval;
    }
    ASTfunctionDecList temp = rest;
    while(temp->rest != NULL) temp = temp->rest;
    ASTfunctionDecList retval = (ASTfunctionDecList) malloc(sizeof(struct ASTfunctionDecList_));
    retval->line = line;
    retval->first = first;
    retval->rest = NULL;
    temp->rest = retval;
    return rest;
}

ASTformal ASTFormal(int line, char *type, char *name, int arraydimension) {
    ASTformal retval = (ASTformal) malloc(sizeof(struct ASTformal_));
    retval->line = line;
    retval->type = strdup(type);
    retval->name = strdup(name);
    retval->arraydimension = arraydimension;
    return retval;
}

ASTformalList ASTFormalList(int line, ASTformal first, ASTformalList rest) {
    ASTformalList retval = (ASTformalList) malloc(sizeof(struct ASTformalList_));
    retval->line = line;
    retval->first = first;
    retval->next = rest;
    return retval;
}

ASTstatement ASTAssignStm(int line, ASTvariable lhs, ASTexpression rhs) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.assignstm.lhs = lhs;
    retval->u.assignstm.rhs = rhs;
    return retval;
}

ASTstatement ASTIfStm(int line, ASTexpression test, ASTstatementList thenstm, ASTstatementList elsestm) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.ifstm.test = test;
    retval->u.ifstm.thenstm = thenstm;
    retval->u.ifstm.elsestm = elsestm;
    return retval;
}

ASTstatement ASTForStm(int line, ASTstatement initialize, ASTexpression test, ASTstatement increment, ASTstatement body) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.forstm.initialize = initialize;
    retval->u.forstm.test = test;
    retval->u.forstm.increment = increment;
    retval->u.forstm.body = body;
    return retval;
}

ASTstatement ASTWhileStm(int line, ASTexpression test, ASTstatement body) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.whilestm.test = test;
    retval->u.whilestm.body = body;
    return retval;
}

ASTstatement ASTDoWhileStm(int line, ASTexpression test, ASTstatement body) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.dowhilestm.test = test;
    retval->u.dowhilestm.body = body;
    return retval;
}

ASTstatement ASTVarDecStm(int line, char *type, char *name, int arraydimension, ASTexpression init) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.vardecstm.type = strdup(type);
    retval->u.vardecstm.name = strdup(name);
    retval->u.vardecstm.arraydimension = arraydimension;
    retval->u.vardecstm.init = init;
    return retval;
}

ASTstatement ASTCallStm(int line, char *name, ASTexpressionList actuals) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.callstm.name = strdup(name);
    retval->u.callstm.actuals = actuals;
    return retval;
}

ASTstatement ASTBlockStm(int line, ASTstatementList statements) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.blockstm.name = NULL;
    retval->u.blockstm.statements = statements;
    return retval;
}

ASTstatement ASTReturnStm(int line, ASTexpression returnval) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    retval->u.returnstm.name = NULL;
    retval->u.returnstm.returnval = returnval;
    return retval;
}

ASTstatement ASTEmptyStm(int line) {
    ASTstatement retval = (ASTstatement) malloc(sizeof(struct ASTstatement_));
    retval->line = line;
    return retval;
}

ASTstatementList ASTStatementList(int line, ASTstatement first, ASTstatementList rest) {
    ASTstatementList retval = (ASTstatementList) malloc(sizeof(struct ASTstatementList_));
    retval->line = line;
    retval->first = first;
    retval->rest = rest;
    return retval;
}

ASTexpression ASTIntLiteralExp(int line, int value) {
    ASTexpression retval = (ASTexpression) malloc(sizeof(struct ASTexpression_));
    retval->line = line;
    retval->u.valexp.value = value;
    return retval;
}

ASTexpression ASTBoolLiteralExp(int line, int value) {
    ASTexpression retval = (ASTexpression) malloc(sizeof(struct ASTexpression_));
    retval->line = line;
    retval->u.valexp.value = value;
    return retval;
}

ASTexpression ASTOpExp(int line, ASToperator operator, ASTexpression left, ASTexpression right) {
    ASTexpression retval = (ASTexpression) malloc(sizeof(struct ASTexpression_));
    retval->line = line;
    retval->u.opexp.operator = operator;
    retval->u.opexp.left = left;
    retval->u.opexp.right = right;
    return retval;
}

ASTexpression ASTVarExp(int line, ASTvariable var) {
    ASTexpression retval = (ASTexpression) malloc(sizeof(struct ASTexpression_));
    retval->line = line;
    retval->u.varexp.var = var;
    return retval;
}

ASTexpression ASTCallExp(int line, char *name, ASTexpressionList actuals) {
    ASTexpression retval = (ASTexpression) malloc(sizeof(struct ASTexpression_));
    retval->line = line;
    retval->u.callexp.name = strdup(name);
    retval->u.callexp.actuals = actuals;
    return retval;
}

ASTexpression ASTNewExp(int line, char *name) {
    ASTexpression retval = (ASTexpression) malloc(sizeof(struct ASTexpression_));
    retval->line = line;
    retval->u.newexp.name = strdup(name);
    return retval;
}

ASTexpression ASTNewArrayExp(int line, char *name, ASTexpression size, int arraydimension) {
    ASTexpression retval = (ASTexpression) malloc(sizeof(struct ASTexpression_));
    retval->line = line;
    retval->u.arrayexp.name = strdup(name);
    retval->u.arrayexp.size = size;
    retval->u.arrayexp.arraydimension = arraydimension;
    return retval;
}

ASTexpressionList ASTExpressionList(int line, ASTexpression first, ASTexpressionList rest) {
    ASTexpressionList retval = (ASTexpressionList) malloc(sizeof(struct ASTexpressionList_));
    retval->line = line;
    retval->first = first;
    retval->rest = rest;
    return retval;
}

ASTvariable ASTBaseVar(int line, char *name) {
    ASTvariable retval = (ASTvariable) malloc(sizeof(struct ASTvariable_));
    retval->line = line;
    retval->u.basevar.name = strdup(name);
    return retval;
}

ASTvariable ASTClassVar(int line, ASTvariable base, ASTvariable instance) {
    ASTvariable retval = (ASTvariable) malloc(sizeof(struct ASTvariable_));
    retval->line = line;
    retval->u.classvar.base = base;
    retval->u.classvar.instance = instance;
    return retval;
}

ASTvariable ASTArrayVar(int line, ASTvariable base, ASTexpression index) {
    ASTvariable retval = (ASTvariable) malloc(sizeof(struct ASTvariable_));
    retval->line = line;
    retval->u.arrayvar.base = base;
    retval->u.arrayvar.index = index;
    return retval;
}

void printASTStatement(ASTstatement statement) {
    
}

void printASTBlock(ASTstatementList body) {
    while (body != NULL)
    {
        printASTStatement(body->first);
        body = body->rest;
    }

}

void printASTInstanceVar(ASTinstanceVarDec instancevar) {
    printf("\t %d: (%s)%s\n", instancevar->line, instancevar->type, instancevar->name);
}

void printASTFunctionDecls(ASTfunctionDec function) {
    if(function->body == NULL) return;
    printf("\t %d: %s %s(", function->line, function->returntype, function->name);
    ASTformalList formals = function->formals;
    while (formals != NULL) {
        printf("%s %s", formals->first->type, formals->first->name);
        if(formals->next == NULL) {
            break;
        }
        else {
            printf(", ");
        }
        formals = formals->next;
    }
    printf(")\n");
    printASTBlock(function->body);
}

void printASTClassDef(ASTclass class) {
    printf("%d: Class %s\n", class->line, class->name);
    printf("\tInstance variables:\n");
    ASTinstanceVarDecList instancevars = class->instancevars;
    while (instancevars != NULL){
        printASTInstanceVar(instancevars->first);
        instancevars = instancevars->rest;
    }
    
    // printf("\tFunctions:\n");
    // // ASTfunctionDecList functiondecs = class->functiondecs;
    // while (functiondecs != NULL){
    //     printASTFunctionDecls(functiondecs->first);
    //     functiondecs = functiondecs->rest;
    // }
}

// void printASTFunctionDecs()

void printAST(ASTprogram program) {
    printf("AST Classes:\n");
    ASTclassList classes = program->classes;
    while (classes != NULL){
        printASTClassDef(classes->first);
        classes = classes->rest;
    }
    printf("AST Functions:\n");
    ASTfunctionDecList functiondecs = program->functiondecs;
    while (functiondecs != NULL){
        printASTFunctionDecls(functiondecs->first);
        functiondecs = functiondecs->rest;
    }
}
