local M = {}

function M.generate(pretty, doctype)
  -- ruleid: call-of-or-calls-each-operand
  sink(pretty)
  -- ok: call-of-or-calls-each-operand
  sink(doctype)
end

return M
