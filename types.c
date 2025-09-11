#include"environment1.h"
#include "types.h"
#include "environment2.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

type integerType_ = NULL;
type booleanType_ = NULL;
type voidType_ = NULL;

type IntegerType() { 
    if(integerType_ == NULL) {
        integerType_ = (type) malloc(sizeof(type));
        integerType_->kind = integer_type;
    }
    return integerType_;
}

type BooleanType() { 
    if(booleanType_ == NULL) {
        booleanType_ = (type) malloc(sizeof(type));
        booleanType_->kind = boolean_type;
    }
    return booleanType_;
}

type VoidType() { 
    if(voidType_ == NULL) {
        voidType_ = (type) malloc(sizeof(type));
        voidType_->kind = void_type;
    }
    return voidType_;
}

type ClassType(environment env) {
    type classty = (type) malloc(sizeof(struct type_));
    classty->kind = class_type;
    classty->u.class.instancevars = env;    
    return classty;
}

void AddBuiltinTypes(environment *env_arg) {
    // current builtin types: int, boolean, void

    environment env = *env_arg;
    // printf("adding builtin types\n");
    // add int type
    envEntry intentry = (envEntry) malloc(sizeof(struct envEntry_));
    intentry->kind = Type_Entry;
    intentry->key = strdup("int");
    intentry->u.typeEntry.typ = IntegerType();
    environment inttemp = (environment) malloc(sizeof(struct environment_));
    inttemp->node = intentry;
    inttemp->next = env;
    env = inttemp;
    // printf("added int type:\n");
    
    // add boolean type
    envEntry boolentry = (envEntry) malloc(sizeof(struct envEntry_));
    boolentry->kind = Type_Entry;
    boolentry->key = strdup("boolean");
    boolentry->u.typeEntry.typ = BooleanType();
    environment booltemp = (environment) malloc(sizeof(struct environment_));
    booltemp->node = boolentry;
    booltemp->next = env;
    env = booltemp;
    // printf("added bool type:\n");
    
    // add void type
    envEntry voidentry = (envEntry) malloc(sizeof(struct envEntry_));
    voidentry->kind = Type_Entry;
    voidentry->key = strdup("void");
    voidentry->u.typeEntry.typ = VoidType();
    environment voidtemp = (environment) malloc(sizeof(struct environment_));
    voidtemp->node = voidentry;
    voidtemp->next = env;
    env = voidtemp;
    // printf("added void type:\n");
    // printf("PRINTING ALL THE TYPES:\n");

    // environment tempppp = env;
    // while(tempppp != NULL) {
    //     // printf("%s\n", tempppp->node->key);
    //     tempppp = tempppp->next;
    // }
    *env_arg = env;
}

void AddBuiltinFunctions(environment *env_arg) {
    // builtin functions: read(), print(), println()

    environment env = *env_arg;
    envEntry read = (envEntry) malloc(sizeof(struct envEntry_));
    read->kind = Function_Entry;
    read->key = strdup("read");
    read->u.functionEntry.returntyp = VoidType();
    read->u.functionEntry.formals = NULL;
    environment readenv = (environment) malloc(sizeof(struct environment_));
    readenv->node = read;
    readenv->next = env;
    env = readenv;

    envEntry print = (envEntry) malloc(sizeof(struct envEntry_));
    print->kind = Function_Entry;
    print->key = strdup("print");
    print->u.functionEntry.returntyp = VoidType();
    typeList params = (typeList) malloc(sizeof(struct typeList_));
    params->first = IntegerType();
    params->rest = NULL;
    print->u.functionEntry.formals = params;
    environment printenv = (environment) malloc(sizeof(struct environment_));
    printenv->node = print;
    printenv->next = env;
    env = printenv;

    envEntry println = (envEntry) malloc(sizeof(struct envEntry_));
    println->kind = Function_Entry;
    println->key = strdup("println");
    println->u.functionEntry.returntyp = VoidType();
    println->u.functionEntry.formals = NULL;
    environment printlnenv = (environment) malloc(sizeof(struct environment_));
    printlnenv->node = println;
    printlnenv->next = env;
    env = printlnenv;

    *env_arg = env;
}
// type IntegerType();
// type BooleanType();
// type VoidType();
// type ClassType(environment instancevars);
// type ArrayType(type basevar);
