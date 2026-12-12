export class Box {
  put = (v) => {
    this.data = v;
  };

  viaValue() {
    (0, this.put)(source());
    // ruleid: comma-callee-this-arrow-field-keeps-receiver
    sink(this.data);
  }

  viaValueOfConstant() {
    (0, this.put)("safe");
    // ok: comma-callee-this-arrow-field-keeps-receiver
    sink(this.data);
  }
}
