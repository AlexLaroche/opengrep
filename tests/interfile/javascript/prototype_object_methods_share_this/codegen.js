export function CodeGen(srcFile) {
  this.srcFile = srcFile;
  this.source = [];
}

CodeGen.prototype = {
  push: function (line) {
    this.source.push(line);
  },
  merge: function () {
    return this.source.join("");
  },
  file: function () {
    return this.srcFile;
  },
};
