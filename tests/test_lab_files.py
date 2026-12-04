"""Structure checks for the lab tree: every lab has a README
with a Check-your-work list, every script has a shebang and
passes bash -n, every unit file parses, and the tree is clean
of placeholders and attribution."""
import configparser
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LABS = sorted((ROOT / "labs").iterdir())
FORBIDDEN = ["TODO", "FIXME", "XXX", "lorem ipsum"]
# Assembled from parts so this file itself does not contain the
# literal strings it is checking for.
ATTRIBUTION = ["Built by " + "Muse", "Co-authored-by", "Muse"]


def test_every_lab_has_a_readme_with_check_your_work():
    for lab in LABS:
        readme = lab / "README.md"
        assert readme.is_file(), f"{lab.name} has no README.md"
        assert "Check your work" in readme.read_text(), (
            f"{lab.name}/README.md has no 'Check your work' section"
        )


def test_shell_scripts_have_shebangs_and_parse():
    scripts = [p for p in ROOT.rglob("*.sh") if ".git" not in p.parts]
    assert scripts, "no shell scripts found"
    for script in scripts:
        first = script.read_text().splitlines()[0]
        assert first.startswith("#!"), f"{script} has no shebang"
        result = subprocess.run(
            ["bash", "-n", str(script)], capture_output=True, text=True
        )
        assert result.returncode == 0, (
            f"bash -n failed for {script}: {result.stderr}"
        )


def test_python_compiles():
    files = [
        p
        for p in ROOT.rglob("*.py")
        if ".git" not in p.parts and "tests" not in p.parts
    ]
    assert files, "no Python files found"
    for path in files:
        result = subprocess.run(
            ["python3", "-m", "py_compile", str(path)],
            capture_output=True,
            text=True,
        )
        assert result.returncode == 0, (
            f"py_compile failed for {path}: {result.stderr}"
        )


def test_unit_files_parse():
    units = list((ROOT / "labs" / "04-services").glob("*.service*"))
    assert units, "no unit files found"
    for unit in units:
        parser = configparser.ConfigParser()
        parser.read(unit)
        assert "Unit" in parser and "Service" in parser, (
            f"{unit} is not a valid unit file"
        )
        assert parser["Service"].get("ExecStart"), (
            f"{unit} has no ExecStart"
        )


def test_no_placeholders_or_attribution():
    bad = []
    for path in ROOT.rglob("*"):
        if not path.is_file() or ".git" in path.parts:
            continue
        if path.suffix in {".pyc"} or "tests" in path.parts:
            continue
        try:
            text = path.read_text()
        except UnicodeDecodeError:
            continue
        for needle in FORBIDDEN + ATTRIBUTION:
            if needle in text:
                bad.append(f"{path}: {needle}")
    assert not bad, f"forbidden strings found: {bad}"
