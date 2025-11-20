// Find the calls to alloca

import cpp

from FunctionCall call
where call.getTarget().getName() = "__builtin_alloca"
select call