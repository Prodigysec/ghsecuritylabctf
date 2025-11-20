// Find calls to fopen macro

import cpp

from Macro m
where m.getName() = "fopen" 
select m.getBody()