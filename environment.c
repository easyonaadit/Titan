#include "environment1.h"
#include "types.h"
#include "environment2.h"
#include <stdlib.h>
#include <stdio.h>
#define TABLE_SIZE 1000

typedef struct stackNode_ *stackNode;
typedef struct hashNode_ *hashNode;

// struct stackNode_ {
//     char *key;
//     stackNode next;
// };

// struct hashNode_ {
//     envEntry key;
//     char *name;
//     // type ty;
//     hashNode next;
// };


environment Environment() {
    environment env = (environment) malloc(sizeof(struct environment_));
    env = NULL;
    // env->node = NULL;
    
    return env;
}

void addKey(environment *env_arg, char *key, envEntry entry) {
    environment env = *env_arg;
    environment temp = (environment) malloc(sizeof(struct environment_));
    temp->node = entry;
    // temp->key = strdup(key);
    temp->next = env;
    env = temp;
    *env_arg = env;
}

envEntry findKey(environment env, char *key) {
    environment temp = env;
    while(temp != NULL) {
        // if(strcmp(key, temp->key) == 0) return temp->node;
        temp = temp->next;
    }
    return NULL;
}

void beginScope(environment env) {
    environment temp = (environment) malloc(sizeof(struct environment_));
    // temp->key = strdup("@");
    temp->node = NULL;
    temp->next = env;
    env = temp;
}

void endScope(environment env) {
    environment temp = env;
    // while(strcmp(temp->key, "@") != 0) temp = temp->next;
    env = temp->next;
}

// int getInsertPosition(char *key) {
//     long h = 0;
//     long g;
//     int k=0;
//     for(; *key; k++) {
//         h = (h << 4) + *key;
//         g = h & 0xF0000000;
//         if (g) h ^= g >> 24;
//         h &= g;
//     }
//     return h%TABLE_SIZE;
// }

// void addKey(environment env, char *key, envEntry entry) {
//     int position = getInsertPosition(key);
//     /// TODO: handle conflict. Right now using chaining.
//     hashNode temp = (hashNode) malloc(sizeof(struct hashNode_));
//     temp->key = entry;
//     temp->name = strdup(key);
//     temp->next = env->table[position] != NULL ? env->table[position] : NULL;
//     env->table[position] = temp;
//     stackNode temp2 = (stackNode) malloc(sizeof(struct stackNode_));
//     temp2->key = strdup(key);
//     temp2->next = env->stack;
//     env->stack = temp2;
// }

// envEntry findKey(environment env, char *key) {
//     int postition = getInsertPosition(key);
//     // if(env->table[postition] == NULL) return NULL;
//     hashNode temp = env->table[postition];
//     while(temp) {
//         if( strcmp(key, temp->name) == 0) return temp;
//         temp = temp->next;
//     }
//     return NULL;
// }

// void beginScope(environment env) {
//     stackNode temp = (stackNode) malloc(sizeof(struct stackNode_));
//     temp->key = strdup("@");
//     temp->next = env->stack;
//     env->stack = temp;
// }

// void deleteKey(environment env, char *key) {
//     int position = getInsertPosition(key);
//     env->table[position] = env->table[position]->next;
// }

// void endScope(environment env) {
//     stackNode temp = env->stack;
//     while ( strcmp(temp->key, "@") != 0) {
//         deleteKey(env, temp->key);
//         temp = temp->next;
//     }
//     temp = temp->next;
// }

