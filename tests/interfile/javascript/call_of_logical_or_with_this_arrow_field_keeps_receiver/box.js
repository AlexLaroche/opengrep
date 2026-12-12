export class Box {
  put = (v) => {
    this.data = v;
  };

  viaValue() {
    (null || this.put)(source());
    // ruleid: call-of-logical-or-with-this-arrow-field-keeps-receiver
    sink(this.data);
  }

  viaValueOfConstant() {
    (null || this.put)("safe");
    // ok: call-of-logical-or-with-this-arrow-field-keeps-receiver
    sink(this.data);
  }
}
