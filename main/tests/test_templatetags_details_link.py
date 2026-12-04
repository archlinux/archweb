from types import SimpleNamespace

from main.templatetags.details_link import details_link


def make_pkg(pkgname: str, url: str) -> SimpleNamespace:
    return SimpleNamespace(pkgname=pkgname, get_absolute_url=lambda: url)


def test_details_link() -> None:
    pkg = make_pkg('linux', '/packages/core/x86_64/linux/')
    output = details_link(pkg)
    assert output == ('<a href="/packages/core/x86_64/linux/" '
                      'title="View package details for linux">linux</a>')


def test_details_link_escapes() -> None:
    pkg = make_pkg('a<b>&"c', '/packages/core/x86_64/a<b>/')
    output = details_link(pkg)
    assert '<b>' not in output
    assert 'a&lt;b&gt;&amp;&quot;c' in output
