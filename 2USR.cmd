@Echo Off
SetLocal EnableExtensions

python --version >NUL 2>&1
If ErrorLevel 1 (
    Echo Python is required to install SnapGit through pipx. 1>&2
    Exit /B 1
)

python -m pipx --version >NUL 2>&1
If ErrorLevel 1 (
    python -m pip install --user --index-url https://pypi.org/simple/ pipx
    If ErrorLevel 1 Exit /B 1
)

Set "SnapGitVenvs="
For /F "usebackq delims=" %%D in (`python -m pipx environment --value PIPX_LOCAL_VENVS`) Do Set "SnapGitVenvs=%%D"
If Not Defined SnapGitVenvs (
    Echo Cannot determine the pipx environment directory. 1>&2
    Exit /B 1
)

Rem A pipx environment stops working when its base Python is uninstalled.
If Exist "%SnapGitVenvs%\snapgit" (
    "%SnapGitVenvs%\snapgit\Scripts\python.exe" --version >NUL 2>&1
    If ErrorLevel 1 (
        Echo Recreating the SnapGit environment with the current Python...
        python -m pipx reinstall --python python snapgit
        If ErrorLevel 1 Exit /B 1
    )
)

python -m pipx upgrade --install --index-url https://pypi.org/simple/ snapgit
If ErrorLevel 1 Exit /B 1

python -m pipx ensurepath --prepend
If ErrorLevel 1 Exit /B 1

Rem Use the pipx app directly even when this terminal has an older PATH.
Set "SnapGitBin="
For /F "usebackq delims=" %%D in (`python -m pipx environment --value PIPX_BIN_DIR`) Do Set "SnapGitBin=%%D"
If Not Defined SnapGitBin (
    Echo Cannot determine the pipx application directory. 1>&2
    Exit /B 1
)
If Not Exist "%SnapGitBin%\snapgit.exe" (
    Echo SnapGit executable was not installed in "%SnapGitBin%". 1>&2
    Exit /B 1
)
"%SnapGitBin%\snapgit.exe" --version
If ErrorLevel 1 Exit /B 1

Echo Open a new terminal if this was the first pipx installation.
Exit /B 0
