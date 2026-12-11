export function CodeGen(this: any, name: string) {
  this.name = name;
  this.source = [];
}

CodeGen.prototype = {
  push: function (line: string) {
    this.source.push(this.indent(line));
  },
  indent: function (line: string): string {
    return "  " + line;
  },
  label: function (): string {
    return this.name;
  },
  merge: function (): string {
    return this.source.join("");
  },
};
