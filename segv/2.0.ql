// Find all calls to  __libc_use_alloca (safety check)

import cpp

from FunctionCall call
where call.getTarget().getName() = "__libc_use_alloca"
select call