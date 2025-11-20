// Find alloca calls that are BOTH potentially large AND not guarded.

import cpp
import semmle.code.cpp.rangeanalysis.SimpleRangeAnalysis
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
    (
      guard.controls(allocaCall.getBasicBlock(), true) or
      guard.controls(allocaCall.getBasicBlock(), false)
    )
  )
}

from FunctionCall call, Expr sizeArg
where 
  call.getTarget().getName() = "__builtin_alloca" and
  sizeArg = call.getArgument(0) and
  not upperBound(sizeArg) < 65536 and
  lowerBound(sizeArg) >= 0 and
  not isGuardedByLibcUseAlloca(call)
select call, "Potentially unsafe alloca: size may be large and is not guarded"