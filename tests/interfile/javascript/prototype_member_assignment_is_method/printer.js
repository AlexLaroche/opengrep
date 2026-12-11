export function Printer() {
  this.out = [];
}

Printer.prototype.emit = function (line) {
  this.out.push(this.pad(line));
};

Printer.prototype.pad = function (line) {
  return "  " + line;
};

Printer.prototype.text = function () {
  return this.out.join("\n");
};
