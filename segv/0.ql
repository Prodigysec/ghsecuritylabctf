// Find the definition of alloca macro

import cpp

from Macro m                    // preprocessor substitution
where m.getName() = "alloca"    // expands to the compiler builtin "__builtin_alloca"
select m, m.getBody()