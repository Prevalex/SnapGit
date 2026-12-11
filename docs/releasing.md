# Publishing SnapGit

PyPI is the primary distribution channel. GitHub installation remains available
for specific tags, commits and development builds; see the [README](../README.md).

## One-time setup

The repository must have GitHub Actions enabled. Under
[Settings → Environments](https://github.com/Prevalex/SnapGit/settings/environments),
configure:

- `pypi`: allow deployment only from tags matching `v*`. Publishing the GitHub
  Release authorizes an upload after checks pass.
- `testpypi`: allow deployment from the `main` branch. Manual trial runs use the
  workflow from `main` and build the tag supplied as an input.

Create accounts on PyPI and TestPyPI, verify email addresses and enable two-factor
authentication. The two services have separate accounts and publisher settings.
Register a pending GitHub Actions publisher on each service:

| Field | PyPI | TestPyPI |
| --- | --- | --- |
| Setup page | [PyPI publishing](https://pypi.org/manage/account/publishing/) | [TestPyPI publishing](https://test.pypi.org/manage/account/publishing/) |
| PyPI project name | `snapgit` | `snapgit` |
| Owner | `Prevalex` | `Prevalex` |
| Repository | `SnapGit` | `SnapGit` |
| Workflow filename | `publish.yml` | `publish.yml` |
| Environment | `pypi` | `testpypi` |

The workflow filename is `publish.yml`, without `.github/workflows/`.
If the project already exists under your account, add a publisher in that
project's Publishing settings instead. Pending publishers create the project on
first use; they do not reserve its name. See
[PyPI's Trusted Publishing guide](https://docs.pypi.org/trusted-publishers/creating-a-project-through-oidc/).

No PyPI password or API token belongs in GitHub secrets. The publish jobs obtain
short-lived credentials using OIDC; only those jobs have `id-token: write`.

## Prepare and test a release

1. Set `SnapGit.__version__` and update `CHANGELOG.md`, replacing the Unreleased
   heading with the version and release date. Use a new version for
   every release; previously published files cannot be replaced. The commands
   below illustrate the completed `0.1.1` release; substitute a new, unpublished
   version for future releases. Existing release tags stay unchanged.
2. Run the commands under [development](../README.md#development-and-local-distribution-builds).
   Commit the version, release notes and workflows to `main`, push, and wait for
   the **CI** workflow to pass. For the first release, this also makes the
   **Publish** workflow available for manual runs.
3. Create and push a tag matching the version exactly, for example:

   ```console
   git tag -a v0.1.1 -m "SnapGit 0.1.1"
   git push origin v0.1.1
   ```

4. In [Actions → Publish](https://github.com/Prevalex/SnapGit/actions/workflows/publish.yml),
   choose **Run workflow**, select branch `main`, and enter `v0.1.1` as `tag`.
   This runs all checks and uploads to **TestPyPI only**.
5. In a fresh virtual environment, install from TestPyPI and check the CLI:

   ```console
   python -m pip install --index-url https://test.pypi.org/simple/ --no-deps snapgit==0.1.1
   snapgit --version
   snapgit --help
   ```

   SnapGit has no third-party Python runtime dependencies, so this trial does not
   need an additional package index. Also try backup, verify and restore on a
   disposable Git project using the [quick start](../README.md#quick-start).

## Publish to PyPI

Create and publish a [GitHub Release](https://github.com/Prevalex/SnapGit/releases/new)
for the tested tag. Use the corresponding changelog entry as release notes.
Publishing the release starts **Publish**; pushing the tag or saving a draft
release alone does not upload to PyPI. The tag must contain both workflow files.

The workflow builds an sdist and a wheel from that sdist, validates metadata with
`twine check --strict`, and requires the tag to equal `v` plus the built package
version. It then installs the wheel and runs the integration suite and CLI checks
outside the checkout on Windows and Linux, with Python 3.9 and the latest stable
Python. Only after all checks pass does the `pypi` job upload the checked wheel
and sdist through Trusted Publishing.
The publishing job downloads the checked artifacts and does not rebuild them.
Linux tests use Ubuntu 24.04 because `setup-python` has no Python 3.9 binaries
for Ubuntu 26.04, the current `ubuntu-latest` image.

The `published` event covers both regular GitHub releases and pre-releases.
For a Python pre-release, use a PEP 440 version such as `0.2.0rc1` and the tag
`v0.2.0rc1`; the GitHub pre-release checkbox alone does not change pip's version
selection. TestPyPI trials and PyPI releases run separate builds of the same tag.

After a successful upload, check the [PyPI project](https://pypi.org/project/snapgit/)
and install the exact version in a fresh environment:

```console
python -m pip install snapgit==0.1.1
snapgit --version
```

## Failures and retries

- If tests or the tag/version check fail, nothing is uploaded. Fix the source,
  update the version if needed, and create a new tag; do not move a released tag.
- For OIDC failures, check the owner, repository, workflow filename and environment
  against the publisher registration on the target service.
- A failed upload can be retried with **Re-run failed jobs** if the target has no
  files from that version. If an upload partially succeeded, inspect the project
  first; this workflow deliberately does not skip existing files. A new patch or
  pre-release version is the simplest recovery from an incomplete publication.
- Check that the `pypi` environment permits the release tag. If additional
  environment review rules have been enabled, approve the pending deployment.
