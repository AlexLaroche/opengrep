export function Buffer(name) {
  this.name = name;
  this.parts = [];
}

Buffer.prototype = {
  constructor: Buffer,
  add: function (part) {
    this.parts.push(this.indent(part));
  },
  indent: function (part) {
    return "  " + part;
  },
  label: function () {
    return this.name;
  },
  text: function () {
    return this.parts.join("");
  },
};
