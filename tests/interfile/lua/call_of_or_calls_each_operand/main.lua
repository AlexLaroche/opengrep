local gen = require("generate")

function compile(alt)
  (alt or gen.generate)(source(), "html")
end
