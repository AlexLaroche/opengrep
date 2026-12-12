#include "handlers.h"

void run(const char *x) {
    // ruleid: comma-callee-calls-last-operand
    sink(x);
}

void hidden(const char *x) {
    // ok: comma-callee-calls-last-operand
    sink(x);
}
