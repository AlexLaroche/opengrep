from generate import generate


def compile(alt, other):
    (alt or other or generate)(source(), "html")
