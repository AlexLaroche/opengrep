import { other } from "./other";

function Template(opts) {
  this.opts = opts;
}

Template.prototype.lost = function (value) {
  // ok: prototype-reassigned-between-members-stays-function
  sink(value);
};

Template.prototype = other;

Template.prototype.kept = function (value) {
  return value;
};

export function compile(value) {
  return new Template(value).lost(source());
}
