export class Holder {
  reset() {
    this.x = "constant";
    return this.read();
  }
  read() {
    return this.x;
  }
}
