/**
 * @name fopen to alloca taint tracking
 * @description Track taint from fopen to alloca.
 * @kind path-problem
 * @problem.severity warning
 * @id cpp/ctf/unsafe-alloca
 */

import cpp
import semmle.code.cpp.rangeanalysis.SimpleRangeAnalysis
import semmle.code.cpp.dataflow.new.TaintTracking
import semmle.code.cpp.models.interfaces.DataFlow
import semmle.code.cpp.controlflow.Guards

// Track taint through `__strnlen`.
class StrlenFunction extends DataFlowFunction {
  StrlenFunction() { this.getName().matches("%str%len%") }

  override predicate hasDataFlow(FunctionInput i, FunctionOutput o) {
    i.isParameter(0) and o.isReturnValue()
  }
}

// Track taint through `__getdelim`.
class GetDelimFunction extends DataFlowFunction {
  GetDelimFunction() { this.getName().matches("%get%delim%") }

  override predicate hasDataFlow(FunctionInput i, FunctionOutput o) {
    i.isParameter(3) and o.isReturnValue()
  }
}

// Helper predicate to check if alloca is guarded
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

module Config implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    // Source: calls to fopen (or its expansion)
    exists(FunctionCall call |
      call.getTarget().getName().matches("%fopen%") and
      source.asExpr() = call
    )
  }

  predicate isSink(DataFlow::Node sink) {
    // Sink: the size argument of an unsafe alloca call
    exists(FunctionCall allocaCall, Expr sizeArg |
      allocaCall.getTarget().getName() = "__builtin_alloca" and
      sizeArg = allocaCall.getArgument(0) and
      sink.asExpr() = sizeArg and
      // Not provably small
      not upperBound(sizeArg) < 65536 and
      // Not negative
      lowerBound(sizeArg) >= 0 and
      // Not guarded by __libc_use_alloca
      not isGuardedByLibcUseAlloca(allocaCall)
    )
  }
}

module Flow = TaintTracking::Global<Config>;
import Flow::PathGraph

from Flow::PathNode source, Flow::PathNode sink
where Flow::flowPath(source, sink)
select sink, source, sink, "fopen flows to alloca"