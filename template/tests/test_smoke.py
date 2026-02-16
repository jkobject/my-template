from __PACKAGE_NAME__ import __version__
from __PACKAGE_NAME__.cli import main


def test_version() -> None:
    assert __version__ == "0.1.0"


def test_cli_info() -> None:
    assert main(["info"]) == 0
