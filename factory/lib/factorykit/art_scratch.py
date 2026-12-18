"""Private, disposable art workspaces on the job volume."""
import errno
import os
import shutil
import tempfile
from pathlib import Path


def preflight(parent: Path, size: int) -> None:
    """Check the job volume and, where supported, the actual user's allocation."""
    if parent.resolve() != parent or not parent.is_dir():
        raise ValueError("unsafe art scratch directory")
    if shutil.disk_usage(parent).free < size:
        raise OSError(errno.ENOSPC, f"need {size // 1024**2} MiB in {parent}")
    if not hasattr(os, "posix_fallocate"):
        return
    # Free space can include bytes the factory account cannot use. Release
    # the probe before staging. Concurrent jobs may still exhaust the volume.
    with tempfile.TemporaryFile(dir=parent) as probe:
        try:
            os.posix_fallocate(probe.fileno(), 0, size)
        except OSError as exc:
            if exc.errno not in (errno.ENOSYS, errno.EOPNOTSUPP, errno.EINVAL):
                raise


def failure(exc: Exception) -> str:
    if isinstance(exc, OSError) and exc.errno in (errno.ENOSPC, errno.EDQUOT):
        return f"art storage exhausted, check job volume free space and user quota ({exc})"
    return str(exc)
