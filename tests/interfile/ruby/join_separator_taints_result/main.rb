require_relative "indent"

def render
  # ruleid: join-separator-taints-result
  sink(indent(["a", "b"], source()))
  # ok: join-separator-taints-result
  sink(indent(["a", "b"], "  "))
end
