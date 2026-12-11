from lib import Store


def tainted(alt):
    s = Store()
    (alt or s.put)(source())
    # ruleid: call-of-or-with-method-operand-binds-receiver
    sink(s.data)


def constant(alt):
    s = Store()
    (alt or s.put)("constant")
    # ok: call-of-or-with-method-operand-binds-receiver
    sink(s.data)
