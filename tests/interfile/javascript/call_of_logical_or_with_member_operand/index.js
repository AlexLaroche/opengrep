import * as util from "./util";

export function viaModule(alt) {
  (alt || util.emit)(source());
}
