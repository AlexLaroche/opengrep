export default function CodeGen(name) {
  this.name = name;
  this.source = [];
}

CodeGen.prototype = {
  push: function (line) {
    this.source.push(this.indent(line));
  },
  indent: function (line) {
    return "  " + line;
  },
  label: function () {
    return this.name;
  },
  merge: function () {
    return this.source.join("");
  },
};
