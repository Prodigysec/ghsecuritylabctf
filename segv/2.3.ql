// Handle __builtin_expect . Sometimes the call to __libc_use_alloca is wrapped in a call to __builtin_expect. Find this guard condition.

import cpp
import semmle.code.cpp.controlflow.Guards
import semmle.code.cpp.dataflow.new.DataFlow

predicate isLibcUseAllocaCall(Expr e) {
    // Identify expressions that are a direct call to __libc_use_alloca
    // Base case: 'e' is a direct call to the target function 
  exists(FunctionCall call |
    call = e and
    call.getTarget().getName() = "__libc_use_alloca"
  )
  or
    // identify expressions that are a call to __builtin_expect that wraps a call to __libc_use_alloca
    // Recursive case: 'e' is a call to __builtin_expect
  exists(FunctionCall expect |
    expect = e and
    expect.getTarget().getName() = "__builtin_expect" and
    // this design allows the predicate to handle multiple, nested __builtin_expect calls (e.g., __builtin_expect(__builtin_expect(__libc_use_alloca(size), 1), 1)) until the base case (the actual __libc_use_alloca call) is reached.
    isLibcUseAllocaCall(expect.getArgument(0))      // recursively calls the predicate itself on the first argument of __builtin_expect to see if it is a call to __libc_use_alloca
  )
}

from GuardCondition guard, DataFlow::Node source, DataFlow::Node sink
where 
  isLibcUseAllocaCall(source.asExpr()) and
  sink.asExpr() = guard and
  DataFlow::localFlow(source, sink)
select guard