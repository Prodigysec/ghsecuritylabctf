// Handle variable assignments(local dataflow) of the call to __libc_use_alloca

import cpp
import semmle.code.cpp.controlflow.Guards
import semmle.code.cpp.dataflow.new.DataFlow

from GuardCondition guard, FunctionCall call, DataFlow::Node source, DataFlow::Node sink
where 
  call.getTarget().getName() = "__libc_use_alloca" and
  source.asExpr() = call and
  sink.asExpr() = guard and
  DataFlow::localFlow(source, sink)
select guard