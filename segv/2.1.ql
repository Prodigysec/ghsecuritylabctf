// Find all guard conditions where the condition is a call to __libc_use_alloca

import cpp
import semmle.code.cpp.controlflow.Guards

from GuardCondition guard, FunctionCall call        // GuardCondition - An expression used in an if/while/for condition
where 
  call.getTarget().getName() = "__libc_use_alloca" and    // find places __libc_use_alloca is used directly as a condition
  guard = call
select guard