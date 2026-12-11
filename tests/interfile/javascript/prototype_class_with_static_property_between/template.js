function Template(text, opts) {
  var options = {};
  options.name = opts.name;
  options.label = "template";
  this.opts = options;
}

Template.modes = {
  EVAL: "eval",
  RAW: "raw",
};

Template.prototype = {
  compile: function () {
    var opts = this.opts;
    // ruleid: prototype-class-with-static-property-between
    sink(opts.name);
    // ok: prototype-class-with-static-property-between
    sink(opts.label);
    return Template.modes.RAW;
  },
};

export function compile(opts) {
  var templ = new Template("text", opts);
  return templ.compile();
}
