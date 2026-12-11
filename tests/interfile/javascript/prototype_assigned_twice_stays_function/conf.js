export function Conf() {}

Conf.prototype = {
  extra: function (key) {
    // ok: prototype-assigned-twice-stays-function
    sink(key);
  },
};

Conf.prototype = {
  read: function (key) {
    return key;
  },
};
