#ifndef ENVIRONMENT1_H
#define ENVIRONMENT1_H

#include <string.h>

typedef struct environment_ *environment;
typedef struct envEntry_ *envEntry;

environment Environment();

void AddBuiltinTypes(environment *env_arg);
void AddBuiltinFunctions(environment *env_arg);

void beginScope(environment env);
void endScope(environment env);

void addKey(environment *env, char *key, envEntry entry);
envEntry findKey(environment env, char *key);

#endif