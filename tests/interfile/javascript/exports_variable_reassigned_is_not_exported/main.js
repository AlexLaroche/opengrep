const lib = require("./a");
function go() {
  lib.run(source());
  lib.start(source());
}
module.exports = { go };
