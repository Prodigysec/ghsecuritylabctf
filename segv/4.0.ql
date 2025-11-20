// Find calls to fopen function

import cpp

from FunctionCall call
where call.getTarget().getName() = "fopen"
select call