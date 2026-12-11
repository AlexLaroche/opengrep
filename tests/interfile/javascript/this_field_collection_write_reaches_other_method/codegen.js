export class CodeGen {
  constructor() {
    this.source = [];
    this.other = [];
  }
  push(chunk) {
    this.source.push(chunk);
  }
  merge() {
    return this.source.join("");
  }
  mergeOther() {
    return this.other.join("");
  }
}
