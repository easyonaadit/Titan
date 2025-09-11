#ifndef ENVIRONMENT2_H
#define ENVIRONMENT2_H

envEntry VarEntry(type typ);
envEntry FunctionEntry(type retyrntyp, typeList formals);
envEntry TypeEntry(type typ);

struct envEntry_ {
    enum {Var_Entry, Function_Entry, Type_Entry} kind;
    char *key;
    union {
        struct {
            type typ;
        } varEntry;
        struct {
            type returntyp;
            typeList formals;
        } functionEntry;
        struct {
            type typ;
        } typeEntry;
    } u;
};

struct environment_ {
    envEntry node;
    environment next;
    // char *key;
};

#endif