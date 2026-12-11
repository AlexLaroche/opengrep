import { Holder } from "./holder";

export function declared() {
  const h = new Holder(source(), source(), source(), source());
  h.emitX();
  h.emitY();
  h.emitZ();
  h.emitW();
}
