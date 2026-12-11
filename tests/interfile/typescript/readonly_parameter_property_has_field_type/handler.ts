import { Service } from "./service";

export class Handler {
  constructor(readonly svc: Service) {}

  handle() {
    this.svc.run(source());
  }
}
