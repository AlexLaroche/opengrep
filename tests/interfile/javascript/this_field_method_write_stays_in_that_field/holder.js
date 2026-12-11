import { Worker } from "./worker";
export class Holder {
  constructor() {
    this.worker = new Worker();
    this.other = new Worker();
  }
  run(x) {
    this.worker.set(x);
    // ruleid: this-field-method-write-stays-in-that-field
    sink(this.worker.get());
    // ok: this-field-method-write-stays-in-that-field
    sink(this.other.get());
  }
}
