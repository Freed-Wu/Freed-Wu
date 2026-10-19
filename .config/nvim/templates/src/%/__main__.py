r"""This module can be called by
`python -m <https://docs.python.org/3/library/__main__.html>`_.
"""

from argparse import ArgumentParser

from . import __version__

try:
    import shtab
except ImportError:
    from . import _shtab as shtab


def get_parser() -> ArgumentParser:
    r"""Get a parser for unit test."""
    parser = ArgumentParser()
    parser.add_argument("--version", version=__version__, action="version")
    shtab.add_argument_to(parser)
    return parser


def main() -> None:
    r"""Parse arguments and provide shell completions."""
    parser = get_parser()
    args = parser.parse_args()

    {% here %}


if __name__ == "__main__":
    main()
