import { persist } from "./store";

export function go() {
  persist(source(), {});
}
