#include "sema.h"
////
//// compile via: clang y.tab.c lex.yy.c AST.c sema.c types.c environment.c -o a.out


type getType(char *key, environment typeEnv) {
    if(strcmp(key, "int") == 0) return IntegerType();
    else if(strcmp(key, "boolean") == 0) return BooleanType();
    else if(strcmp(key, "void") == 0) return VoidType();
    else {
        // environment temp = typeEnv;
        // while (strcmp(temp->key, key) != 0) {
        //     temp = temp->next;
        // }
        // if(temp == NULL) {
        //     /// ERROR:
            printf("Unknown type(%s) for instance variable %s", key, key);
            exit(123);
        // }
        
    }
}

void analyze(ASTprogram program, environment typeEnv, environment functionEnv, environment varEnv) {
    ASTclassList classes = program->classes;
    while (classes != NULL){
        ASTclass class = classes->first;

        environment classenv = Environment();
        ASTinstanceVarDecList list = class->instancevars;
        while(list != NULL) {
            ASTinstanceVarDec dec = list->first;
            envEntry entry = (envEntry) malloc(sizeof(struct envEntry_));
            entry->kind = Var_Entry;
            entry->key = strdup(dec->name);
            environment temp = typeEnv;
            type tempty = NULL;
            // printf("Thing to look for: %s\n", dec->type);
            // if(temp == NULL) printf("Why is this null?\n");
            while(temp != NULL) {
                // printf("Things found: %s\n", temp->node->key);
                if(strcmp(temp->node->key, dec->type) == 0) {
                    tempty = temp->node->u.typeEntry.typ;
                    break;
                }
                temp = temp->next;
            }
            if(temp == NULL) {
                printf("Unkown type(%s) for instance var: %s\n", dec->type, dec->name);
                exit(123);
            }
            entry->u.varEntry.typ = tempty;
            addKey(&classenv, dec->name, entry);
            list = list->rest;
        }

        type classty = ClassType(classenv);
        // classty->kind = class_type;
        // classty->u.class.instancevars = classenv;
        envEntry env2 = (envEntry) malloc(sizeof(struct envEntry_));
        env2->key = strdup(class->name);
        env2->kind = Type_Entry;
        env2->u.typeEntry.typ = classty;
        addKey(&typeEnv, class->name, env2);

    //     printf("checking to see if type is added: \n");
    //     environment tempppp = typeEnv;
    // while(tempppp != NULL) {
    //     printf("%s\n", tempppp->node->key);
    //     tempppp = tempppp->next;
    // }

        classes = classes->rest;
    }
}

void analyzeProgram(ASTprogram program){
    environment typeEnv;
    environment functionEnv;
    environment varEnv;

    typeEnv = Environment();
    // if(typeEnv == NULL)printf("just declared, it is null here and should be null\n");
    functionEnv = Environment();
    varEnv = Environment();

    AddBuiltinTypes(&typeEnv);
    // printf("added builtin types\n");
    // if(typeEnv == NULL)printf("it is null here and it should not be null here\n");
    // printf("PRINTING ALL THE TYPES in the main call site:\n");

    // environment tempppp = typeEnv;
    // while(tempppp != NULL) {
    //     printf("%s\n", tempppp->node->key);
    //     tempppp = tempppp->next;
    // }
    AddBuiltinFunctions(&functionEnv);

    analyze(program, typeEnv, functionEnv, varEnv);
}