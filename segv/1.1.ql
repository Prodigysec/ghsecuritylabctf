// Filter out small safe allocations

import cpp
import semmle.code.cpp.rangeanalysis.SimpleRangeAnalysis

from FunctionCall call, Expr sizeArg
where 
  call.getTarget().getName() = "__builtin_alloca" and
  sizeArg = call.getArgument(0) and
  // Size is not provably small (< 65536)
  not upperBound(sizeArg) < 65536 and       // Size might be ≥ 65536 (dangerous)
  // Size is not negative (negative sizes are very dangerous!)
  not lowerBound(sizeArg) < 0             // Size might be negative (very dangerous - becomes huge positive number!)
select call, "Potentially unsafe alloca with size: " + sizeArg.toString()