// Find guarded alloca calls

import cpp
import semmle.code.cpp.controlflow.Guards
import semmle.code.cpp.dataflow.new.DataFlow

predicate isLibcUseAllocaCall(Expr e) {
  exists(FunctionCall call |
    call = e and
    call.getTarget().getName() = "__libc_use_alloca"
  )
  or
  exists(FunctionCall expect |
    expect = e and
    expect.getTarget().getName() = "__builtin_expect" and
    isLibcUseAllocaCall(expect.getArgument(0))
  )
}

predicate isGuardedByLibcUseAlloca(FunctionCall allocaCall) {
  exists(GuardCondition guard, DataFlow::Node source, DataFlow::Node sink |
    isLibcUseAllocaCall(source.asExpr()) and
    sink.asExpr() = guard and
    DataFlow::localFlow(source, sink) and
    guard.controls(allocaCall.getBasicBlock(), true)
  )
}

from FunctionCall allocaCall
where 
  allocaCall.getTarget().getName() = "__builtin_alloca" and
  isGuardedByLibcUseAlloca(allocaCall)
select allocaCall, "This alloca is guarded"