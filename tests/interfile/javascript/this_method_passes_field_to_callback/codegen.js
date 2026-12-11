export class CodeGen {
  each(iter) {
    for (let i = 0; i < this.source.length; i++) {
      iter(this.source[i]);
    }
  }
  merge() {
    const out = [];
    this.each(function (line) {
      out.push(line);
    });
    return out.join("");
  }
}
