from holder import Holder


def go():
    tainted = Holder()
    tainted.x = source()
    tainted.run()


def clean():
    h = Holder()
    h.x = "constant"
    h.run()
