import json
import runpy
import shutil
import tempfile
import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from unittest.mock import patch

class CheckReleaseTest(unittest.TestCase):
    def test_executable_alias_does_not_count_as_a_dependency(self):
        version = "0.3.0"

        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "version.txt").write_text(f"{version}\n")
            (root / ".release-please-manifest.json").write_text(
                json.dumps({".": version}),
            )
            script = root / ".github" / "scripts" / "check-release.py"
            script.parent.mkdir(parents=True)
            shutil.copyfile(Path(__file__).with_name(script.name), script)
            packages = []

            for name in ("sandboxed", "sandboxed_cli"):
                location = root / "packages" / name
                location.mkdir(parents=True)
                (location / "pubspec.yaml").write_text(f"name: {name}\n")
                packages.append(
                    {
                        "name": name,
                        "version": version,
                        "private": False,
                        "location": str(location),
                    },
                )

            cli_pubspec = root / "packages" / "sandboxed_cli" / "pubspec.yaml"
            cli_metadata = (
                "name: sandboxed_cli\n"
                "executables:\n"
                "  sandboxed: sandboxed_cli\n"
            )
            cli_pubspec.write_text(cli_metadata)

            with (
                patch("subprocess.check_output", return_value=json.dumps(packages)),
                patch.dict("os.environ", {"GITHUB_REF_TYPE": "branch"}),
                redirect_stdout(StringIO()),
            ):
                runpy.run_path(str(script))

                for section in ("dependencies", "dev_dependencies"):
                    with self.subTest(section=section):
                        cli_pubspec.write_text(
                            f"{cli_metadata}{section}:\n  sandboxed: ^0.2.1\n",
                        )

                        with self.assertRaisesRegex(
                            SystemExit,
                            r"sandboxed_cli: sandboxed must use \^0\.3\.0",
                        ):
                            runpy.run_path(str(script))

if __name__ == "__main__":
    unittest.main()
