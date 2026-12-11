class Base {
  w: string = "";
}

export class Holder extends Base {
  y: string = "constant";

  constructor(private x: string, y: string, readonly z: string, override w: string) {
    super();
  }

  emitX() {
    // ruleid: parameter-property-is-field
    sink(this.x);
  }

  emitY() {
    // ok: parameter-property-is-field
    sink(this.y);
  }

  emitZ() {
    // ruleid: parameter-property-is-field
    sink(this.z);
  }

  emitW() {
    // ruleid: parameter-property-is-field
    sink(this.w);
  }
}
